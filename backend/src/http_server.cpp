#include "http_server.hpp"
#include <cstring>
#include <iostream>
#include <sstream>
#include <thread>

namespace pledora {

#ifdef _WIN32
static void closeSocket(SocketHandle fd) { closesocket(fd); }
#else
static void closeSocket(SocketHandle fd) { ::close(fd); }
#endif

bool HttpServer::start() {
#ifdef _WIN32
  WSADATA wsa;
  if (WSAStartup(MAKEWORD(2, 2), &wsa) != 0) return false;
#endif
  listenFd_ = socket(AF_INET, SOCK_STREAM, 0);
#ifdef _WIN32
  if (listenFd_ == INVALID_SOCKET) return false;
#else
  if (listenFd_ < 0) return false;
#endif
  int opt = 1;
  setsockopt(listenFd_, SOL_SOCKET, SO_REUSEADDR, (const char*)&opt, sizeof(opt));
  sockaddr_in addr{};
  addr.sin_family = AF_INET;
  addr.sin_addr.s_addr = INADDR_ANY;
  addr.sin_port = htons((unsigned short)port_);
  if (bind(listenFd_, (sockaddr*)&addr, sizeof(addr)) != 0) {
    std::cerr << "bind failed on port " << port_ << "\n";
    return false;
  }
  if (listen(listenFd_, 32) != 0) return false;
  std::cout << "PLEDORA backend listening on port " << port_ << "\n";
  return true;
}

std::string HttpServer::readRequest(SocketHandle client) {
  char buf[8192];
  std::string raw;
  while (true) {
    int n = recv(client, buf, sizeof(buf), 0);
    if (n <= 0) break;
    raw.append(buf, n);
    auto headerEnd = raw.find("\r\n\r\n");
    if (headerEnd == std::string::npos) continue;
    size_t contentLength = 0;
    std::istringstream iss(raw.substr(0, headerEnd));
    std::string line;
    while (std::getline(iss, line)) {
      std::string lower = line;
      for (auto& c : lower) c = (char)tolower(c);
      if (lower.rfind("content-length:", 0) == 0) {
        contentLength = (size_t)atoi(line.substr(15).c_str());
      }
    }
    if (raw.size() - (headerEnd + 4) >= contentLength) break;
  }
  return raw;
}

void HttpServer::respond(SocketHandle client, const HttpResponse& res) {
  std::ostringstream os;
  const char* reason = res.status == 200 ? "OK" : (res.status == 201 ? "Created" :
      (res.status == 404 ? "Not Found" : (res.status == 400 ? "Bad Request" : "Internal Server Error")));
  os << "HTTP/1.1 " << res.status << " " << reason << "\r\n"
     << "Content-Type: " << res.contentType << "\r\n"
     << "Content-Length: " << res.body.size() << "\r\n"
     << "Access-Control-Allow-Origin: *\r\n"
     << "Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS\r\n"
     << "Access-Control-Allow-Headers: Content-Type\r\n"
     << "Connection: close\r\n\r\n"
     << res.body;
  std::string out = os.str();
  send(client, out.data(), (int)out.size(), 0);
}

void HttpServer::serveLoop() {
  while (running_) {
    sockaddr_in clientAddr{};
#ifdef _WIN32
    int len = sizeof(clientAddr);
#else
    socklen_t len = sizeof(clientAddr);
#endif
    SocketHandle client = accept(listenFd_, (sockaddr*)&clientAddr, &len);
#ifdef _WIN32
    if (client == INVALID_SOCKET) continue;
#else
    if (client < 0) continue;
#endif
    std::string raw = readRequest(client);
    std::istringstream firstLine(raw.substr(0, raw.find("\r\n")));
    HttpRequest req;
    firstLine >> req.method >> req.path;
    auto sep = raw.find("\r\n\r\n");
    if (sep != std::string::npos) {
      std::istringstream headers(raw.substr(0, sep));
      std::string line;
      size_t contentLength = 0;
      while (std::getline(headers, line)) {
        std::string lower = line;
        for (auto& c : lower) c = (char)tolower(c);
        if (lower.rfind("content-length:", 0) == 0) contentLength = (size_t)atoi(line.substr(15).c_str());
      }
      req.body = raw.substr(sep + 4, contentLength);
    }
    HttpResponse res = handleRequest(req);
    respond(client, res);
    closeSocket(client);
  }
}

}  // namespace pledora

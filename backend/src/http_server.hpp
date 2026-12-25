#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <winsock2.h>
#include <ws2tcpip.h>
#pragma comment(lib, "ws2_32.lib")
using SocketHandle = SOCKET;
#else
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <unistd.h>
using SocketHandle = int;
#endif
#include <string>

namespace pledora {

struct HttpRequest {
  std::string method;
  std::string path;
  std::string body;
};

struct HttpResponse {
  int status = 200;
  std::string body;
  std::string contentType = "application/json; charset=utf-8";
};

class HttpServer {
 public:
  explicit HttpServer(int port) : port_(port) {}
  bool start();
  void serveLoop();
  void stop() { running_ = false; }
 private:
  int port_;
  bool running_ = true;
  SocketHandle listenFd_ = 0;
  std::string readRequest(SocketHandle client);
  void respond(SocketHandle client, const HttpResponse& res);
};

HttpResponse handleRequest(const HttpRequest& req);

}  // namespace pledora

#include <cstdlib>
#include <iostream>
#include "http_server.hpp"

int main(int argc, char** argv) {
  int port = 8080;
  if (argc > 1) port = atoi(argv[1]);
  else if (const char* envPort = std::getenv("PORT")) port = atoi(envPort);

  pledora::HttpServer server(port);
  if (!server.start()) return 1;
  server.serveLoop();
  return 0;
}

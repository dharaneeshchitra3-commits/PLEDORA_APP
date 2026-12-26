FROM debian:bookworm-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends g++ ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY . .
RUN g++ -std=c++17 -O2 -I src -I third_party -o pledora_backend \
    src/main.cpp src/http_server.cpp src/db.cpp src/handlers.cpp third_party/sqlite3.c -lpthread

FROM debian:bookworm-slim
WORKDIR /app
COPY --from=build /app/pledora_backend /app/pledora_backend
ENV PORT=10000
EXPOSE 10000
CMD ["sh", "-c", "./pledora_backend ${PORT}"]

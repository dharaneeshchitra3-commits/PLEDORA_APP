cmake_minimum_required(VERSION 3.16)
project(pledora_backend LANGUAGES CXX C)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(SQLite3 REQUIRED)

add_executable(pledora_backend
    src/main.cpp
    src/http_server.cpp
    src/db.cpp
    src/handlers.cpp
    src/json.cpp
)
target_link_libraries(pledora_backend PRIVATE SQLite::SQLite3)

if (WIN32)
    target_link_libraries(pledora_backend PRIVATE ws2_32)
endif()

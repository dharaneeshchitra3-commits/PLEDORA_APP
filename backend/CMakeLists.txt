cmake_minimum_required(VERSION 3.16)
project(pledora_backend LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_executable(pledora_backend
    third_party/sqlite3.c
    src/main.cpp
    src/http_server.cpp
    src/db.cpp
    src/handlers.cpp
)
target_include_directories(pledora_backend PRIVATE src third_party)
target_compile_definitions(pledora_backend PRIVATE SQLITE_THREADSAFE=0)

if (WIN32)
    target_link_libraries(pledora_backend PRIVATE ws2_32)
else()
    find_package(Threads REQUIRED)
    target_link_libraries(pledora_backend PRIVATE Threads::Threads)
endif()

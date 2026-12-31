cmake_minimum_required(VERSION 3.16)

project(fundora_backend VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(SQLite3 QUIET)

add_library(fundora_core STATIC
    src/fundora_server.cpp
)

target_include_directories(fundora_core
    PUBLIC
        ${CMAKE_CURRENT_SOURCE_DIR}/include
)

if(SQLite3_FOUND)
    if(TARGET SQLite3::SQLite3)
        target_link_libraries(fundora_core PUBLIC SQLite3::SQLite3)
    else()
        target_link_libraries(fundora_core PUBLIC SQLite::SQLite3)
    endif()
    target_compile_definitions(fundora_core PUBLIC FUNDORA_HAS_SQLITE3=1)
    message(STATUS "Fundora backend: SQLite3 found (${SQLite3_VERSION})")
else()
    target_compile_definitions(fundora_core PUBLIC FUNDORA_HAS_SQLITE3=0)
    message(STATUS "Fundora backend: SQLite3 dev package not found, building without direct SQLite3 link")
endif()

if(MSVC)
    target_compile_options(fundora_core PRIVATE /W4)
else()
    target_compile_options(fundora_core PRIVATE -Wall -Wextra -Wpedantic)
endif()

add_executable(fundora_server
    src/main.cpp
)

target_link_libraries(fundora_server PRIVATE fundora_core)

add_executable(fundora_backend_tests
    tests/test_server.cpp
)

target_link_libraries(fundora_backend_tests PRIVATE fundora_core)

add_test(NAME fundora_backend_tests COMMAND fundora_backend_tests)

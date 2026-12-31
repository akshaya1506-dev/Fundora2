cmake_minimum_required(VERSION 3.16)

project(Fundora
    VERSION 1.0.0
    DESCRIPTION "Fundora personal finance backend and cross-platform project"
    LANGUAGES CXX
)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

enable_testing()

add_subdirectory(backend)

cmake_minimum_required(VERSION 3.10)
project(cmdtrail LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release)
endif()

add_executable(cmdtrail src/cmdtrail.cpp)
target_compile_options(cmdtrail PRIVATE -Wall -Wextra)

install(TARGETS cmdtrail RUNTIME DESTINATION bin)

#
# Copyright 2015-2018 Yubico AB
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
# http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

cmake_minimum_required(VERSION 3.15)
project(yubihsm-shell VERSION 2.8.0 LANGUAGES C)

list(APPEND CMAKE_MODULE_PATH "${PROJECT_SOURCE_DIR}/cmake")
option(BUILD_ONLY_LIB "Build only libyubihsm and its connectors" OFF)
option(BUILD_TESTING "Build and register tests" ON)
option(ENABLE_STATIC "Also build the static library and shell" OFF)
option(ENABLE_CERT_COMPRESS "Support certificate compression" ON)
option(WITHOUT_MANPAGES "Skip manual pages" OFF)
option(WITHOUT_WIN32_BCRYPT "Use OpenSSL instead of BCrypt for libyubihsm" OFF)
option(SUPRESS_MSVC_WARNINGS "Suppress selected MSVC warnings" ON)
option(DISABLE_LTO "Disable link-time optimization" OFF)
option(VERBOSE_CMAKE "Print additional build details" OFF)
set(DEFAULT_CONNECTOR_URL "http://localhost:12345" CACHE STRING "Default YubiHSM connector")

set(CMAKE_C_STANDARD 11)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  if(RELEASE_BUILD)
    set(CMAKE_BUILD_TYPE Release)
  else()
    set(CMAKE_BUILD_TYPE Debug)
  endif()
endif()

include(Fuzzing)
include(SecurityFlags)
if(NOT FUZZING)
  include(Optimization)
endif()
find_package(codecov)
include(Dependencies)
include(YubiHSMTargets)

add_compile_definitions(OPENSSL_API_COMPAT=0x10000000L
                        DEFAULT_CONNECTOR_URL="${DEFAULT_CONNECTOR_URL}")
if(ENABLE_CERT_COMPRESS)
  add_compile_definitions(ENABLE_CERT_COMPRESS)
endif()
if(WIN32)
  add_compile_definitions(WIN32_LEAN_AND_MEAN=1 __WIN32=1)
endif()
if(MSVC)
  add_compile_definitions(_MSVC=1)
else()
  include(CheckFunctionExists)
  check_function_exists(memset_s HAVE_MEMSET_S)
  check_function_exists(explicit_bzero HAVE_EXPLICIT_BZERO)
  if(HAVE_MEMSET_S)
    add_compile_definitions(HAVE_MEMSET_S)
  endif()
  if(HAVE_EXPLICIT_BZERO)
    add_compile_definitions(HAVE_EXPLICIT_BZERO)
  endif()
endif()

if(BUILD_TESTING)
  enable_testing()
endif()
add_subdirectory(lib)

if(NOT BUILD_ONLY_LIB)
  add_subdirectory(ykhsmauth)
  add_subdirectory(pkcs11)
  add_subdirectory(yubihsm-auth)
  add_subdirectory(src)
  add_subdirectory(yhwrap)
  add_subdirectory(examples)
endif()
coverage_evaluate()

add_custom_target(cppcheck
  COMMAND cppcheck --enable=warning,style,unusedFunction,missingInclude
          "--template=[{severity}][{id}] {message} {callstack} (On {file}:{line})"
          -i src/cmdline.c -i pkcs11/cmdline.c --quiet lib src pkcs11
  WORKING_DIRECTORY "${PROJECT_SOURCE_DIR}" VERBATIM)

set(archive "${PROJECT_NAME}-${PROJECT_VERSION}")
add_custom_target(dist
  COMMAND git archive --prefix=${archive}/ --output=${PROJECT_BINARY_DIR}/${archive}.tar.gz HEAD
  WORKING_DIRECTORY "${PROJECT_SOURCE_DIR}" VERBATIM)

include(BuildSummary)

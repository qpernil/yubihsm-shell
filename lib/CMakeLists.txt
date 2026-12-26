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

set(core_sources
  ../aes_cmac/aes.c ../aes_cmac/aes_cmac.c
  ../common/hash.c ../common/pkcs5.c ../common/rand.c ../common/ecdh.c
  error.c lib_util.c yubihsm.c)
if(WIN32_BCRYPT)
  add_compile_definitions(_WIN32_BCRYPT=1)
  set(crypto bcrypt)
else()
  list(APPEND core_sources ../common/openssl-compat.c)
  set(crypto OpenSSL::Crypto)
endif()
if(ENABLE_CERT_COMPRESS)
  list(APPEND core_sources data_compress.c)
  list(APPEND core_libs ZLIB::ZLIB)
endif()

if(WIN32)
  list(APPEND core_sources ../common/time_win.c)
  list(APPEND core_libs ws2_32)
  set(http_source yubihsm_winhttp.c)
  set(usb_source yubihsm_winusb.c)
  set(http_libs winhttp ws2_32)
  set(usb_libs winusb ws2_32 setupapi)
  set(connector_time ../common/time_win.c)
else()
  list(APPEND core_libs ${CMAKE_DL_LIBS})
  set(http_source yubihsm_curl.c)
  set(usb_source yubihsm_libusb.c)
  set(http_libs PkgConfig::LIBCURL)
  set(usb_libs PkgConfig::LIBUSB)
  if(LIBUSB_VERSION VERSION_LESS 1.0.16)
    add_compile_definitions(NO_LIBUSB_STRERROR)
  endif()
endif()

add_compile_definitions(VERSION="${PROJECT_VERSION}" SOVERSION="${PROJECT_VERSION_MAJOR}")
add_library(yubihsm SHARED ${core_sources})
target_include_directories(yubihsm PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(yubihsm PRIVATE ${crypto} ${core_libs})
# The connectors are loaded by name at runtime.
set_target_properties(yubihsm PROPERTIES BUILD_RPATH "${CMAKE_CURRENT_BINARY_DIR}")

add_library(yubihsm_usb SHARED yubihsm_usb.c ${usb_source} lib_util.c ${connector_time})
target_link_libraries(yubihsm_usb PRIVATE ${usb_libs})
add_library(yubihsm_http SHARED ${http_source} lib_util.c ${connector_time})
target_link_libraries(yubihsm_http PRIVATE ${http_libs})
add_version_resource(yubihsm version.rc)
add_version_resource(yubihsm_usb version_winusb.rc)
add_version_resource(yubihsm_http version_winhttp.rc)
foreach(target IN ITEMS yubihsm yubihsm_usb yubihsm_http)
  if(MSVC)
    set_target_properties(${target} PROPERTIES WINDOWS_EXPORT_ALL_SYMBOLS ON OUTPUT_NAME lib${target})
  endif()
  install_library(${target})
  add_coverage(${target})
endforeach()
install_api(yubihsm)

if(ENABLE_STATIC)
  add_library(yubihsm_static STATIC ${core_sources} yubihsm_usb.c ${usb_source} ${http_source})
  target_include_directories(yubihsm_static PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}")
  target_compile_definitions(yubihsm_static PRIVATE STATIC)
  target_link_libraries(yubihsm_static PRIVATE ${crypto} ${core_libs} ${http_libs} ${usb_libs})
  set_target_properties(yubihsm_static PROPERTIES OUTPUT_NAME yubihsm)
  if(MSVC)
    set_property(TARGET yubihsm_static PROPERTY MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
  endif()
  add_coverage(yubihsm_static)
endif()

if(FUZZING AND NOT WIN32)
  foreach(target IN ITEMS fuzz_send_plain_msg fuzz_send_secure_msg)
    add_executable(${target} ${core_sources} fuzz/${target}.cc fuzz/yubihsm_fuzz.cc)
    target_include_directories(${target} PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}")
    target_link_libraries(${target} PRIVATE ${crypto} ${core_libs})
    configure_fuzzer(${target})
  endforeach()
endif()

if(BUILD_TESTING)
  add_subdirectory(tests)
endif()

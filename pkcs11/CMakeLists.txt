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

add_parser(yubihsm_pkcs11 --conf-parser --no-handle-error --string-parser)
target_include_directories(yubihsm_pkcs11_parser INTERFACE .)
set(pkcs11_sources ../common/hash.c ../common/util.c ../common/parsing.c
                   ../common/openssl-compat.c util_pkcs11.c yubihsm_pkcs11.c list.c debug_p11.c)
add_compile_definitions(CRYPTOKI_EXPORTS VERSION_MAJOR=${PROJECT_VERSION_MAJOR}
                        VERSION_MINOR=${PROJECT_VERSION_MINOR} VERSION_PATCH=${PROJECT_VERSION_PATCH})

add_library(yubihsm_pkcs11 SHARED ${pkcs11_sources})
set_target_properties(yubihsm_pkcs11 PROPERTIES PREFIX "")
set_target_properties(yubihsm_pkcs11 yubihsm_pkcs11_parser PROPERTIES C_VISIBILITY_PRESET hidden)
target_link_libraries(yubihsm_pkcs11 PRIVATE yubihsm_pkcs11_parser ykhsmauth OpenSSL::Crypto)
if(ENABLE_STATIC)
  target_link_libraries(yubihsm_pkcs11 PRIVATE yubihsm_static)
else()
  target_link_libraries(yubihsm_pkcs11 PRIVATE yubihsm)
endif()
if(WIN32)
  target_sources(yubihsm_pkcs11 PRIVATE ../common/time_win.c)
  target_link_libraries(yubihsm_pkcs11 PRIVATE ws2_32)
  add_version_resource(yubihsm_pkcs11 version.rc)
elseif(APPLE)
  set_target_properties(yubihsm_pkcs11 PROPERTIES INSTALL_RPATH "@loader_path/..")
  target_link_libraries(yubihsm_pkcs11 PRIVATE Iconv::Iconv)
endif()
add_coverage(yubihsm_pkcs11)

install(TARGETS yubihsm_pkcs11
  ARCHIVE DESTINATION "${YUBIHSM_INSTALL_LIB_DIR}/pkcs11"
  LIBRARY DESTINATION "${YUBIHSM_INSTALL_LIB_DIR}/pkcs11"
  RUNTIME DESTINATION "${YUBIHSM_INSTALL_BIN_DIR}/pkcs11")
install(FILES pkcs11.h pkcs11t.h pkcs11f.h pkcs11y.h
        DESTINATION "${YUBIHSM_INSTALL_INC_DIR}/pkcs11")

if(BUILD_TESTING)
  add_subdirectory(tests)
endif()

if(FUZZING)
  if(ENABLE_STATIC)
    target_sources(yubihsm_pkcs11 PRIVATE ../lib/fuzz/yubihsm_fuzz.cc)
    target_compile_definitions(yubihsm_pkcs11 PRIVATE STATIC)
  endif()
  add_executable(fuzz_get_attribute_value fuzz/fuzz_get_attribute_value.cc
    ../lib/fuzz/yubihsm_fuzz.cc ${pkcs11_sources} ../aes_cmac/aes.c ../aes_cmac/aes_cmac.c
    ../common/pkcs5.c ../common/rand.c ../common/ecdh.c ../lib/error.c ../lib/lib_util.c ../lib/yubihsm.c)
  target_include_directories(fuzz_get_attribute_value PRIVATE ../lib ../lib/fuzz)
  target_link_libraries(fuzz_get_attribute_value PRIVATE yubihsm_pkcs11_parser ykhsmauth OpenSSL::Crypto)
  target_compile_options(fuzz_get_attribute_value PRIVATE $<$<COMPILE_LANGUAGE:CXX>:-Wno-nested-anon-types>)
  configure_fuzzer(fuzz_get_attribute_value)
endif()

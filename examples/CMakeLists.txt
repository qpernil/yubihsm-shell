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

foreach(file IN ITEMS rsa2048_pvtkey.pem p256_pvtkey.pem attestation_template.pem
                      ssh_ca_pvtkey.pem ssh_req.dat ed25519_pvtkey.pem)
  configure_file("${file}" "${file}" COPYONLY)
endforeach()

# Only pull the helper objects used by each example into its executable.
add_library(example_helpers STATIC ../common/hash.c ../common/util.c ../common/openssl-compat.c)
target_include_directories(example_helpers PUBLIC ../common ../pkcs11 PRIVATE ../lib)
target_link_libraries(example_helpers PUBLIC OpenSSL::Crypto)

foreach(example IN ITEMS attest generate_ec generate_hmac import_authkey import_rsa
    info wrap wrap_data yubico_otp echo asym_auth import_ec generate_rsa logs ssh
    decrypt_rsa decrypt_ec import_ed change_authkey encrypt_aes)
  add_executable(${example} ${example}.c)
  target_link_libraries(${example} PRIVATE example_helpers yubihsm)
  if(BUILD_TESTING)
    add_test(NAME ${example} COMMAND ${example})
  endif()
endforeach()
if(BUILD_TESTING)
  set_tests_properties(encrypt_aes PROPERTIES SKIP_RETURN_CODE 64)
endif()

if(NOT WIN32)
  add_executable(p11_generate_rsa p11_generate_rsa.c)
  target_include_directories(p11_generate_rsa PRIVATE ../lib)
  target_link_libraries(p11_generate_rsa PRIVATE example_helpers ${CMAKE_DL_LIBS})
endif()

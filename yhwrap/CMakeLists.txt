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

add_parser(yubihsm-wrap)
add_executable(yubihsm-wrap main.c ../common/hash.c ../common/parsing.c
               ../common/pkcs5.c ../common/util.c ../common/openssl-compat.c)
target_include_directories(yubihsm-wrap PRIVATE ../common)
target_link_libraries(yubihsm-wrap PRIVATE yubihsm-wrap_parser OpenSSL::Crypto yubihsm)
if(WIN32)
  target_link_libraries(yubihsm-wrap PRIVATE ws2_32)
endif()
add_coverage(yubihsm-wrap)
install_tool(yubihsm-wrap)

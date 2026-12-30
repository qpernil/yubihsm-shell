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

add_parser(yubihsm-auth)
add_executable(yubihsm-auth main.c ../common/parsing.c ../common/pkcs5.c ../common/hash.c)
target_include_directories(yubihsm-auth PRIVATE ../common ../lib)
target_link_libraries(yubihsm-auth PRIVATE yubihsm-auth_parser OpenSSL::Crypto ykhsmauth)
if(WIN32)
  target_sources(yubihsm-auth PRIVATE ../common/time_win.c)
  target_link_libraries(yubihsm-auth PRIVATE bcrypt)
endif()
install_tool(yubihsm-auth)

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

add_parser(yubihsm-shell --conf-parser)
set(shell_sources commands.c main.c cmd_util.c ../common/util.c ../common/hash.c
                  ../common/parsing.c ../common/openssl-compat.c)

function(add_shell target suffix)
  add_executable(${target} ${shell_sources})
  target_include_directories(${target} PRIVATE ../common)
  target_link_libraries(${target} PRIVATE yubihsm-shell_parser OpenSSL::Crypto
                        ${EDIT_LIBRARY} yubihsm${suffix} ykhsmauth${suffix})
  add_coverage(${target})
endfunction()

add_shell(yubihsm-shell "")
install_tool(yubihsm-shell)
if(ENABLE_STATIC AND NOT FUZZING)
  add_shell(yubihsm-shell_static _static)
  target_compile_definitions(yubihsm-shell_static PRIVATE STATIC)
  add_version_resource(yubihsm-shell_static version.rc)
endif()
if(BUILD_TESTING AND BASH_PROGRAM)
  add_subdirectory(tests)
endif()

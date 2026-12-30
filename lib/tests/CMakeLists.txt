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

add_executable(test_parsing test_parsing.c)
target_link_libraries(test_parsing PRIVATE yubihsm)

add_executable(test_pbkdf2 test_pbkdf2.c ../../common/pkcs5.c ../../common/hash.c)
target_link_libraries(test_pbkdf2 PRIVATE ${crypto})
if(WIN32 AND NOT WIN32_BCRYPT)
  target_sources(test_pbkdf2 PRIVATE ../../common/time_win.c)
endif()

foreach(test IN ITEMS usb_url util)
  add_executable(test_${test} test_${test}.c ../lib_util.c)
  target_include_directories(test_${test} PRIVATE ..)
  if(WIN32)
    target_sources(test_${test} PRIVATE ../../common/time_win.c)
    target_link_libraries(test_${test} PRIVATE ws2_32)
  endif()
endforeach()

foreach(test IN ITEMS parsing pbkdf2 usb_url)
  add_test(NAME ${test} COMMAND test_${test})
  set_tests_properties(${test} PROPERTIES LABELS unit)
endforeach()

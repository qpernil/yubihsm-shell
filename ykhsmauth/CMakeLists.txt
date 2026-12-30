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

add_library(ykhsmauth SHARED error.c ykhsmauth.c)
add_library(ykhsmauth_static STATIC error.c ykhsmauth.c)
foreach(target IN ITEMS ykhsmauth ykhsmauth_static)
  target_include_directories(${target} PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}")
  target_link_libraries(${target} PRIVATE ${PCSC_LIBRARY})
endforeach()
target_compile_definitions(ykhsmauth_static PRIVATE STATIC)
if(MSVC)
  set_target_properties(ykhsmauth PROPERTIES WINDOWS_EXPORT_ALL_SYMBOLS ON)
elseif(NOT WIN32)
  set_target_properties(ykhsmauth_static PROPERTIES OUTPUT_NAME ykhsmauth)
endif()
add_version_resource(ykhsmauth version.rc)
install_library(ykhsmauth)
install_api(ykhsmauth)

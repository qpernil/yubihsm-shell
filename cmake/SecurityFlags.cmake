if(MSVC)
  add_compile_options(/GS /Gs)
  add_link_options(/NXCOMPAT /guard:cf)
  if(SUPRESS_MSVC_WARNINGS)
    add_compile_options(/MP /W4 /wd4706 /wd4996 /wd4005 /wd4244 /wd4267
                        /wd4100 /wd4201 /wd4295 /wd4127 /wd5105 /wd4018)
  endif()
  return()
endif()

include(CheckPIESupported)
check_pie_supported()

if(NOT CMAKE_C_COMPILER_ID MATCHES "^(GNU|Clang|AppleClang)$")
  message(WARNING "No security flags defined for ${CMAKE_C_COMPILER_ID}")
  return()
endif()

add_compile_options(-Wformat -Wformat-nonliteral -Wformat-security -Wshadow
  -Wmissing-prototypes -Wbad-function-cast -pedantic -pedantic-errors
  -Wno-implicit-fallthrough)
if(CMAKE_C_COMPILER_ID STREQUAL "AppleClang")
  add_compile_options(-Wno-nullability-completeness -Wno-nullability-extension
    -Wno-expansion-to-defined -Wno-undef-prefix -Wno-extra-semi)
else()
  add_compile_options(-Wno-missing-braces -Wno-missing-field-initializers)
endif()
if(NOT FUZZING)
  add_compile_options(-Wall -Wextra -Werror)
endif()

include(CheckCCompilerFlag)
foreach(flag IN ITEMS -fstack-protector-all -fstack-protector)
  check_c_compiler_flag("${flag}" "supports_${flag}")
  if(supports_${flag})
    add_compile_options("${flag}")
    add_link_options("${flag}")
    break()
  elseif(flag STREQUAL "-fstack-protector")
    message(WARNING "Compiler does not support stack protection")
  endif()
endforeach()
if(UNIX AND NOT APPLE)
  add_link_options(-Wl,-z,noexecstack -Wl,-z,relro,-z,now
    "$<$<AND:$<CONFIG:Release>,$<STREQUAL:$<TARGET_PROPERTY:TYPE>,EXECUTABLE>>:-Wl,--strip-all>")
endif()

# Keep the toolchain's optimization levels. Enable IPO only for Release.
# MSVC automatic DLL exports need ordinary object files.
if(DISABLE_LTO)
  set(CMAKE_INTERPROCEDURAL_OPTIMIZATION_RELEASE OFF)
elseif(NOT MSVC AND NOT DEFINED CMAKE_INTERPROCEDURAL_OPTIMIZATION_RELEASE)
  include(CheckIPOSupported)
  check_ipo_supported(RESULT CMAKE_INTERPROCEDURAL_OPTIMIZATION_RELEASE LANGUAGES C)
endif()

# Respect the system's fortification level, including distribution defaults.
if(CMAKE_C_COMPILER_ID MATCHES "^(GNU|Clang|AppleClang)$")
  include(CheckSymbolExists)
  check_symbol_exists(_FORTIFY_SOURCE "string.h" HAVE_FORTIFY_SOURCE)
  if(NOT HAVE_FORTIFY_SOURCE)
    add_compile_definitions(
      "$<$<OR:$<CONFIG:Release>,$<CONFIG:RelWithDebInfo>,$<CONFIG:MinSizeRel>>:_FORTIFY_SOURCE=2>")
  endif()
endif()

# Existing packages and macOS loader paths expect lib unless overridden.
if(NOT DEFINED CMAKE_INSTALL_LIBDIR)
  set(CMAKE_INSTALL_LIBDIR "lib${LIB_SUFFIX}")
endif()
include(GNUInstallDirs)
set(YUBIHSM_INSTALL_LIB_DIR "${CMAKE_INSTALL_FULL_LIBDIR}" CACHE PATH "Libraries")
set(YUBIHSM_INSTALL_INC_DIR "${CMAKE_INSTALL_FULL_INCLUDEDIR}" CACHE PATH "Headers")
set(YUBIHSM_INSTALL_BIN_DIR "${CMAKE_INSTALL_FULL_BINDIR}" CACHE PATH "Executables")
set(YUBIHSM_INSTALL_MAN_DIR "${CMAKE_INSTALL_FULL_MANDIR}" CACHE PATH "Manual pages")
if(CMAKE_SYSTEM_NAME STREQUAL "FreeBSD")
  set(pkgconfig_dir "${CMAKE_INSTALL_PREFIX}/libdata/pkgconfig")
else()
  set(pkgconfig_dir "${CMAKE_INSTALL_FULL_DATADIR}/pkgconfig")
endif()
set(YUBIHSM_INSTALL_PKGCONFIG_DIR "${pkgconfig_dir}" CACHE PATH "pkg-config files")

if(APPLE)
  file(RELATIVE_PATH bin_to_lib "${YUBIHSM_INSTALL_BIN_DIR}" "${YUBIHSM_INSTALL_LIB_DIR}")
  set(CMAKE_INSTALL_RPATH "@loader_path/${bin_to_lib}")
else()
  set(CMAKE_INSTALL_RPATH "${YUBIHSM_INSTALL_LIB_DIR}")
endif()

function(add_version_resource target file)
  if(WIN32)
    set(yubihsm_shell_VERSION_MAJOR "${PROJECT_VERSION_MAJOR}")
    set(yubihsm_shell_VERSION_MINOR "${PROJECT_VERSION_MINOR}")
    set(yubihsm_shell_VERSION_PATCH "${PROJECT_VERSION_PATCH}")
    configure_file("${file}.in" "${file}" @ONLY)
    target_sources(${target} PRIVATE "${CMAKE_CURRENT_BINARY_DIR}/${file}")
  endif()
endfunction()

function(install_library target)
  if(APPLE)
    set_target_properties(${target} PROPERTIES INSTALL_RPATH "@loader_path")
  endif()
  set_target_properties(${target} PROPERTIES
    VERSION "${PROJECT_VERSION}" SOVERSION "${PROJECT_VERSION_MAJOR}")
  install(TARGETS ${target}
    ARCHIVE DESTINATION "${YUBIHSM_INSTALL_LIB_DIR}"
    LIBRARY DESTINATION "${YUBIHSM_INSTALL_LIB_DIR}"
    RUNTIME DESTINATION "${YUBIHSM_INSTALL_BIN_DIR}")
endfunction()

function(install_api name)
  set(VERSION "${PROJECT_VERSION}")
  configure_file("${name}.pc.in" "${name}.pc" @ONLY)
  install(FILES "${name}.h" DESTINATION "${YUBIHSM_INSTALL_INC_DIR}")
  install(FILES "${CMAKE_CURRENT_BINARY_DIR}/${name}.pc"
          DESTINATION "${YUBIHSM_INSTALL_PKGCONFIG_DIR}")
endfunction()

# Share a single generated parser between the shared and static builds.
function(add_parser name)
  if(WIN32)
    set(dir "${CMAKE_CURRENT_SOURCE_DIR}")
  else()
    set(dir "${CMAKE_CURRENT_BINARY_DIR}")
    add_custom_command(OUTPUT "${dir}/cmdline.c" "${dir}/cmdline.h"
      COMMAND "${GENGETOPT_EXECUTABLE}" ${ARGN} -i "${CMAKE_CURRENT_SOURCE_DIR}/cmdline.ggo"
              --output-dir "${dir}"
      DEPENDS cmdline.ggo VERBATIM)
  endif()
  add_library(${name}_parser OBJECT "${dir}/cmdline.c")
  target_include_directories(${name}_parser PUBLIC "${dir}")
  target_compile_definitions(${name}_parser PUBLIC PACKAGE="${name}" VERSION="${PROJECT_VERSION}")
  target_compile_options(${name}_parser PRIVATE $<$<C_COMPILER_ID:GNU>:-Wno-unused-but-set-variable>)
  if(MSVC)
    target_link_libraries(${name}_parser PUBLIC getopt::getopt)
  endif()
endfunction()

function(install_tool name)
  add_version_resource(${name} version.rc)
  install(TARGETS ${name} RUNTIME DESTINATION "${YUBIHSM_INSTALL_BIN_DIR}")
  if(NOT WITHOUT_MANPAGES)
    set(page "${CMAKE_CURRENT_BINARY_DIR}/${name}.1")
    add_custom_command(OUTPUT "${page}"
      COMMAND "${HELP2MAN_LOCATION}" -s1 -N -o "${page}" "$<TARGET_FILE:${name}>"
      DEPENDS ${name} VERBATIM)
    add_custom_target(${name}-man ALL DEPENDS "${page}")
    install(FILES "${page}" DESTINATION "${YUBIHSM_INSTALL_MAN_DIR}/man1")
  endif()
endfunction()

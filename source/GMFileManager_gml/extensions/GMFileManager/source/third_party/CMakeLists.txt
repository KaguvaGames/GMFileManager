cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: nativefiledialog-extended 1.4.1 (zlib licence), vendored in third_party/nfd (see nfd/VERSION.md).
#
#  - Desktop only: Windows (IFileDialog, nfd_win.cpp), macOS (NSOpenPanel / NSSavePanel, nfd_cocoa.m), Linux
#    (xdg-desktop-portal over D-Bus, nfd_portal.cpp: GNOME, KDE and every desktop with a portal, no GTK).
#    iOS has its own UIDocumentPicker code in src/ios; Android and HTML5 have no C++.
#  - Built as an OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET), so nothing extra
#    ships next to GMFileManager.dll / .dylib / .so.
# =============================================================================

add_library(ext_third_party INTERFACE)

if(EXTGEN_IS_APPLE_MOBILE OR ANDROID)
  return()
endif()

set(NFD_ROOT "${CMAKE_CURRENT_LIST_DIR}/nfd")
if(WIN32)
  set(_NFD_SRC "${NFD_ROOT}/src/nfd_win.cpp")
elseif(APPLE)
  enable_language(OBJC)
  set(_NFD_SRC "${NFD_ROOT}/src/nfd_cocoa.m")
else()
  set(_NFD_SRC "${NFD_ROOT}/src/nfd_portal.cpp")
endif()
if(NOT EXISTS "${_NFD_SRC}" OR NOT EXISTS "${NFD_ROOT}/src/include/nfd.h")
  message(FATAL_ERROR "[third_party] nativefiledialog-extended not found. Searched: ${_NFD_SRC}, ${NFD_ROOT}/src/include/nfd.h")
endif()

add_library(tp_nfd OBJECT "${_NFD_SRC}")
set_target_properties(tp_nfd PROPERTIES POSITION_INDEPENDENT_CODE ON C_VISIBILITY_PRESET hidden CXX_VISIBILITY_PRESET hidden
                                        OBJC_VISIBILITY_PRESET hidden)
target_include_directories(tp_nfd PUBLIC "${NFD_ROOT}/src/include")
# NFD_EXPORT is not defined: NFD's functions stay internal to our library
if(MSVC)
  target_compile_options(tp_nfd PRIVATE /W1)
  # a default_path the game passes is used every time (not replaced by the folder the user last visited)
  target_compile_definitions(tp_nfd PRIVATE _CRT_SECURE_NO_WARNINGS UNICODE _UNICODE NFD_OVERRIDE_RECENT_WITH_DEFAULT)
else()
  target_compile_options(tp_nfd PRIVATE -w)
endif()
if(APPLE)
  target_compile_options(tp_nfd PRIVATE -fno-objc-arc)  # nfd_cocoa.m does its own retain / release
endif()

target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_nfd>)
target_include_directories(ext_third_party INTERFACE "${NFD_ROOT}/src/include")

if(WIN32)
  target_link_libraries(ext_third_party INTERFACE ole32 uuid shell32)
elseif(APPLE)
  target_link_libraries(ext_third_party INTERFACE "-framework AppKit" "-framework UniformTypeIdentifiers" "-framework Foundation")
else()
  find_package(PkgConfig REQUIRED)
  pkg_check_modules(DBUS REQUIRED dbus-1)
  target_include_directories(tp_nfd PRIVATE ${DBUS_INCLUDE_DIRS})
  target_link_libraries(ext_third_party INTERFACE ${DBUS_LIBRARIES})
endif()

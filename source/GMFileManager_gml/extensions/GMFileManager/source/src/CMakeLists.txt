set(SRC_DIR ${CMAKE_CURRENT_LIST_DIR})

# =============================================================================
# GameMaker iOS integration (optional)
# =============================================================================
set(EXT_GM_XCODEPROJ_OVERRIDE "/ABS/PATH/TO/GAME.xcodeproj" CACHE STRING "" FORCE)
set(EXT_GM_APP_TARGET_OVERRIDE "" CACHE STRING "" FORCE)

# =============================================================================
# Public headers for Apple XCFramework packaging
# Users should edit these to match their project structure.
# The packager will copy these into a headers folder passed to xcodebuild.
# =============================================================================
set(EXT_PUBLIC_HEADERS_IOS
    "${CMAKE_SOURCE_DIR}/src/ios/${PROJECT_NAME}_ios.h;${CMAKE_SOURCE_DIR}/code_gen/ios/${PROJECT_NAME}Internal_ios.h"
    CACHE STRING "Semicolon-separated list of public headers to embed in the iOS xcframework")

set(EXT_PUBLIC_HEADERS_TVOS
    "${CMAKE_SOURCE_DIR}/src/tvos/${PROJECT_NAME}_tvos.h;${CMAKE_SOURCE_DIR}/code_gen/tvos/${PROJECT_NAME}Internal_tvos.h"
    CACHE STRING "Semicolon-separated list of public headers to embed in the tvOS xcframework")

# =============================================================================
# Sources
#  - native/GMFileManager_native.cpp (the API) + native/fm_fs.cpp (files): every C++ platform
#  - desktop: native/fm_platform_desktop.cpp (dialogs through nativefiledialog-extended) + the known folders of
#    the OS: fm_folders_win.cpp / fm_folders_mac.mm / fm_folders_linux.cpp
#  - iOS: ios/GMFileManager_ios.mm (folders, UIDocumentPicker, security-scoped bookmarks)
#  - Android has no C++ (java mode: AndroidSource/Java/GMFileManager.java)
# =============================================================================
set(TARGET_SRCS "${SRC_DIR}/native/GMFileManager_native.cpp" "${SRC_DIR}/native/fm_fs.cpp")

if(WIN32)
  list(APPEND TARGET_SRCS "${SRC_DIR}/native/fm_platform_desktop.cpp" "${SRC_DIR}/native/fm_folders_win.cpp")
elseif(APPLE)
  if(CMAKE_OSX_SYSROOT MATCHES "iphone")
    file(GLOB _IOS_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/ios/*.mm")
    list(APPEND TARGET_SRCS ${_IOS_SRCS})
    target_link_libraries(${PROJECT_NAME} PRIVATE "-framework UIKit" "-framework UniformTypeIdentifiers")
  else()
    list(APPEND TARGET_SRCS "${SRC_DIR}/native/fm_platform_desktop.cpp" "${SRC_DIR}/native/fm_folders_mac.mm")
  endif()
elseif(UNIX AND NOT ANDROID)
  list(APPEND TARGET_SRCS "${SRC_DIR}/native/fm_platform_desktop.cpp" "${SRC_DIR}/native/fm_folders_linux.cpp")
endif()

target_sources(${PROJECT_NAME} PRIVATE ${TARGET_SRCS})
target_include_directories(${PROJECT_NAME} PRIVATE "${SRC_DIR}" "${SRC_DIR}/native")

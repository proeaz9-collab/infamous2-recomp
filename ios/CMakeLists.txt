cmake_minimum_required(VERSION 3.20)
project(If2MetalHost LANGUAGES C CXX OBJC)

if(NOT CMAKE_SYSTEM_NAME STREQUAL "iOS")
    message(FATAL_ERROR "Configure the Metal host with -DCMAKE_SYSTEM_NAME=iOS.")
endif()

set(PS3RECOMP_DIR "${CMAKE_CURRENT_LIST_DIR}/../external/ps3recomp" CACHE PATH
    "Patched ps3recomp checkout")
if(NOT EXISTS "${PS3RECOMP_DIR}/libs/video/rsx_metal_backend.m")
    message(FATAL_ERROR "Run tools/setup.sh in the project root to prepare ps3recomp.")
endif()

include(FetchContent)
set(SDL_SHARED OFF CACHE BOOL "")
set(SDL_STATIC ON CACHE BOOL "")
set(SDL_TEST OFF CACHE BOOL "")
set(SDL_TESTS OFF CACHE BOOL "")
FetchContent_Declare(SDL2
    URL https://codeload.github.com/libsdl-org/SDL/tar.gz/5d249570393f7a37e037abf22cd6012a4cc56a71
    URL_HASH SHA256=10f1194f8d2e4a73ca1c7c553b3189d0b68ab9ef3544e8d2a268e4429456b373
    TIMEOUT 60)
FetchContent_MakeAvailable(SDL2)

set(PS3RECOMP_BUILD_TESTS OFF CACHE BOOL "")
set(PS3RECOMP_SPU_HOST_ISA baseline CACHE STRING "")
add_subdirectory("${PS3RECOMP_DIR}" ps3recomp EXCLUDE_FROM_ALL)

add_executable(if2_metal_host MACOSX_BUNDLE MetalHost.m)
target_compile_options(if2_metal_host PRIVATE -fobjc-arc)
target_include_directories(if2_metal_host PRIVATE "${PS3RECOMP_DIR}/libs/video")
target_link_libraries(if2_metal_host PRIVATE ps3recomp_runtime "-framework UIKit")
set_target_properties(if2_metal_host PROPERTIES
    LINKER_LANGUAGE CXX
    XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "1,2"
    MACOSX_BUNDLE_INFO_PLIST "${CMAKE_CURRENT_LIST_DIR}/Info.plist.in"
    MACOSX_BUNDLE_GUI_IDENTIFIER com.proeaz9.infamous2.metalcheck
    MACOSX_BUNDLE_BUNDLE_NAME "RSX Metal Check"
    MACOSX_BUNDLE_SHORT_VERSION_STRING 0.1
    MACOSX_BUNDLE_BUNDLE_VERSION 1)

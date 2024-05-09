# the minimum version of CMake.
cmake_minimum_required(VERSION 3.4.1)
project(XCOMPONENTGESTURE)

set(NATIVERENDER_ROOT_PATH ${CMAKE_CURRENT_SOURCE_DIR})

add_definitions(-DOHOS_PLATFORM)
include_directories(${NATIVERENDER_ROOT_PATH}
                    ${NATIVERENDER_ROOT_PATH}/include
                    ${NATIVERENDER_ROOT_PATH}/common
                    ${NATIVERENDER_ROOT_PATH}/plugin
                    ${NATIVERENDER_ROOT_PATH}/render
                    )

if(DEFINED PACKAGE_FIND_FILE)
    include(${PACKAGE_FIND_FILE})
endif()

add_library(xcomponentgesture SHARED
            napi_init.cpp
            plugin/plugin_manager.cpp
            render/draw_bitmap.cpp
            )
find_library( # Sets the name of the path variable.
              hilog-lib
              # Specifies the name of the NDK library that
              # you want CMake to locate.
              hilog_ndk.z )

target_link_libraries(xcomponentgesture PUBLIC ${hilog-lib})
target_link_libraries(xcomponentgesture PUBLIC libace_napi.z.so)
target_link_libraries(xcomponentgesture PUBLIC libace_ndk.z.so)
target_link_libraries(xcomponentgesture PUBLIC libnative_window.so)
target_link_libraries(xcomponentgesture PUBLIC libnative_drawing.so)

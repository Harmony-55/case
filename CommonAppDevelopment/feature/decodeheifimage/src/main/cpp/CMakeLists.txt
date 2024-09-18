# the minimum version of CMake.
cmake_minimum_required(VERSION 3.4.1)
project(decodeheifimage)

set(NATIVERENDER_ROOT_PATH ${CMAKE_CURRENT_SOURCE_DIR})

if(DEFINED PACKAGE_FIND_FILE)
    include(${PACKAGE_FIND_FILE})
endif()

include_directories(${NATIVERENDER_ROOT_PATH}
                    ${NATIVERENDER_ROOT_PATH}/include)

add_library(decodeheifimage SHARED napi_init.cpp)

add_definitions("-DLOG_DOMAIN=0xd0d0")
add_definitions("-DLOG_TAG=\"decodeheifimage\"")

target_link_libraries(decodeheifimage PUBLIC libace_napi.z.so  libhilog_ndk.z.so libpixelmap_ndk.z.so)

# 配置动态链接，将libcurl.so加入工程中
target_link_directories(decodeheifimage PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/../../../../../libs/${OHOS_ARCH}/)
target_link_libraries(decodeheifimage PRIVATE libcurl.so)
# 将libcurl的头文件加入工程中
target_include_directories(decodeheifimage PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/curl/${OHOS_ARCH}/include)

# 配置动态链接，将libheif.so加入工程中
target_link_libraries(decodeheifimage PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/libheif/${OHOS_ARCH}/lib/libheif.so)
# 将libheif的头文件加入工程中
target_include_directories(decodeheifimage PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/libheif/${OHOS_ARCH}/include)

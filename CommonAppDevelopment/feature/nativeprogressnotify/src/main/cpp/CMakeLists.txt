# the minimum version of CMake.
cmake_minimum_required(VERSION 3.4.1)
project(myNpmLib)

set(NATIVERENDER_ROOT_PATH ${CMAKE_CURRENT_SOURCE_DIR})

if(DEFINED PACKAGE_FIND_FILE)
    include(${PACKAGE_FIND_FILE})
endif()

include_directories(${NATIVERENDER_ROOT_PATH}
                    ${NATIVERENDER_ROOT_PATH}/include)

# TODO：知识点：定义一个变量 BUILD_FLAG_SO
# TODO：知识点：BUILD_FLAG_SO为0时，编译本模块生成libnativeprogressnotify.so，供native接口调用。
# TODO：知识点：BUILD_FLAG_SO为1时，编译本模块生成GTest程序，可上传到设备进行Gtest单元测试。
set(BUILD_FLAG_SO 0)
if(BUILD_FLAG_SO EQUAL 0)
    add_library(nativeprogressnotify SHARED
        napi_init.cpp
        download/download.cpp
        notifybridge/notify_bridge.cpp
    )
    target_link_libraries(nativeprogressnotify PUBLIC libace_napi.z.so libuv.so libhilog_ndk.z.so)
elseif(BUILD_FLAG_SO EQUAL 1)
    # 设置动态链接库位置
    link_directories(${CMAKE_CURRENT_SOURCE_DIR}/../../../libs/${OHOS_ARCH}/)
    # 设置测试文件的检索范围
    set(TEST_SRC_DIR ${CMAKE_CURRENT_SOURCE_DIR}/../../)
    # 获取文件下所有的.cpp后缀的源文件
    file(GLOB_RECURSE TEST_SRC_FILES ${TEST_SRC_DIR}/*.cpp)
    # 单元测试文件和业务源文件打包到一个可执行测试文件中，将生成的可执行文件上传到设备进行Gtest单元测试。
    add_executable(util_test ${TEST_SRC_FILES} unit_test.cpp)
    target_link_libraries(util_test PUBLIC libgtest.so libgtest_main.so libace_napi.z.so libhilog_ndk.z.so)
endif()
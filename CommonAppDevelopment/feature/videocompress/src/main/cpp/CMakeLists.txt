# the minimum version of CMake.
cmake_minimum_required(VERSION 3.4.1)
project(videocompressLib)

set(NATIVERENDER_ROOT_PATH ${CMAKE_CURRENT_SOURCE_DIR})

set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -Wno-int-conversion -Wl,-Bsymbolic")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -Wno-int-conversion -Wl,-Bsymbolic")

if(DEFINED PACKAGE_FIND_FILE)
    include(${PACKAGE_FIND_FILE})
endif()

include_directories(${NATIVERENDER_ROOT_PATH}
                    ${NATIVERENDER_ROOT_PATH}/include)

# TODO：知识点：定义一个变量 BUILD_FFMPEGCOMPROSS_SO
# TODO：知识点：BUILD_FFMPEGCOMPROSS_SO为1时生成封装好的ffmpeg视频压缩库libffmpegcompress.so，将生成好的so文件放入根目录的libs目录下，供native接口调用。
# TODO：知识点：BUILD_FFMPEGCOMPROSS_SO为0时，生成一个包含native侧的视频压缩接口compressVideoCallback(该接口调用libffmpegcompress.so导出的视频压缩函数VideoCompressWrapper对视频进行压缩)的库，接口compressVideoCallback供ArkTS侧调用。
set(BUILD_FFMPEGCOMPROSS_SO 0)

if(BUILD_FFMPEGCOMPROSS_SO)
    # 生成封装的ffmpeg视频压缩库ffmpegcompress.so
    add_library(ffmpegcompress SHARED ffmpegCompross.cpp)
    # 包含头文件
    target_include_directories(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/include)
    # 导入ffmpeg开源库
    target_link_libraries(ffmpegcompress PUBLIC z)
    target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/ffmpeg/${OHOS_ARCH}/lib/libavcodec.a)
    target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/ffmpeg/${OHOS_ARCH}/lib/libavfilter.a)
    target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/ffmpeg/${OHOS_ARCH}/lib/libavdevice.a)
    target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/ffmpeg/${OHOS_ARCH}/lib/libavformat.a)
    target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/ffmpeg/${OHOS_ARCH}/lib/libavutil.a)
    target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/ffmpeg/${OHOS_ARCH}/lib/libswresample.a)
    target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/ffmpeg/${OHOS_ARCH}/lib/libswscale.a)
    # 导入openssl开源库
    target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/openssl/${OHOS_ARCH}/lib/libcrypto.a)
    target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/openssl/${OHOS_ARCH}/lib/libssl.a)
    # 导入napi、ndk相关库
    target_link_libraries(ffmpegcompress PUBLIC libace_napi.z.so libhilog_ndk.z.so)
else()
    # 生成native侧库,供ArkTS侧调用
    add_library(videocompress SHARED videocompress.cpp)
    # 导入引用的库路径
    target_link_directories(videocompress PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/../../../libs/${OHOS_ARCH}/)
    # 导入napi、ndk相关库及ffmpegcompress.so视频压缩库
    target_link_libraries(videocompress PUBLIC libace_napi.z.so libhilog_ndk.z.so librawfile.z.so libffmpegcompress.so)
endif()

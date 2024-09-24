/*
 * Copyright (c) 2024 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

/** 实现步骤
 * 1.将编译好的libffmpegcompress.so放入到libs目录
 * 2.CMakeLists文件中 BUILD_FFMPEGCOMPROSS_SO 变量值设置为0，即 set(BUILD_FFMPEGCOMPROSS_SO 0)
 * 3.在沙箱中创建一个mp4文件，将RawFile中的视频文件写到该mp4文件中，作为视频压缩的输入文件
 * 4.在沙箱中创建一个空的mp4文件，作为压缩后的视频文件
 * 5.将以上两个mp4文件及压缩分辨率作为参数，调用libffmpegcompress.so导出的VideoCompressWrapper接口对视频进行压缩
 */

#include <fstream>
#include <iostream>
#include <sstream>
#include <dlfcn.h>
#include <dirent.h>
#include <sys/stat.h>
#include <unistd.h>
#include <errno.h>
#include "napi/native_api.h"
#include "hilog/log.h"
#include "rawfile/raw_file_manager.h"
#include "rawfile/raw_file.h"

const char libVideoCompress[256] = "libffmpegcompress.so"; // ffmpeg压缩so文件
const int GLOBAL_RESMGR = 0xFF00;
const char *TAG = "[video_compress]";
const char *RAWFILE_VIDEO_NAME = "inputVideo.mp4";

// 获取当前时间，用于输出文件的命名
std::string getCurrentDateTime() {
    auto now = std::chrono::system_clock::now();
    auto millis = std::chrono::duration_cast<std::chrono::milliseconds>(now.time_since_epoch()) % 1000;
    auto now_c = std::chrono::system_clock::to_time_t(now);
    std::tm now_tm = *std::localtime(&now_c);

    std::ostringstream oss;
    oss << std::put_time(&now_tm, "%Y%m%d%H%M%S") << std::setfill('0') << std::setw(3) << millis.count();
    return oss.str();
}

// 在executeCB、completeCB之间传递视频压缩的参数数据
struct CallbackVideoCompressContext {
    napi_async_work asyncWork = nullptr;          // 异步工作
    napi_ref callbackRef = nullptr;               // 回调函数引用
    std::string inputFileName = "inputVideo.mp4"; // 输入文件名
    int resolvingpower = 90;                      // 分辨率百分比
    bool debugFFmpeg = false;                     // 是否调试ffmpeg代码
    std::string sandboxDir = "";                  // 保存到的沙箱目录
    int inputVideoFd = -1;                        // 输入文件fd
    NativeResourceManager *resMgr = nullptr;      // 资源
    std::string rawFileName = "";                 // rawfile中的文件名
    std::string result = "";                      // 返回结果
};

/**
 * 使用ffmpeg的接口对视频进行压缩
 * @param input_filename 输入文件路径
 * @param output_filename 输出文件路径
 * @param resolvingpower 分辨率百分比
 * @param bDebug 是否调试ffmpeg日志
 * @return 成功返回0，否则返回-1
 */
static int VideoCompress(const char *input_filename, const char *output_filename, int resolvingpower, bool bDebug) {
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "load libFFmpegCompress.so begin");
    // TODO：知识点：使用dlopen动态加载so库，返回so库的句柄
    void *handler = dlopen(libVideoCompress, RTLD_LAZY);
    if (handler == nullptr) {
        // 抛出加载库失败的错误
        dlerror();
        return -1;
    }

    // 声明函数指针类型
    typedef int (*VideoCompressFunc)(const char *, const char *, int, bool);
    VideoCompressFunc videoCompressWrapper =
        reinterpret_cast<VideoCompressFunc>(dlsym(handler, "VideoCompressWrapper"));
    if (videoCompressWrapper) {
        // TODO：知识点：调用libFFmpegCompress.so的VideoCompressWrapper对视频文件进行压缩
        int result = videoCompressWrapper((char *)input_filename, output_filename, resolvingpower, bDebug);
        OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "VideoCompressWrapper finish");
        dlclose(handler);
        return result;
    } else {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "VideoCompressWrapper function is null");
        dlclose(handler);
        return -1;
    }
}

// 业务逻辑处理函数，执行耗时任务，由worker线程池调度执行。
static void CompressVideoCallbackExecuteCB(napi_env env, void *data) {
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "saveVideo2sandbox Begin");
    CallbackVideoCompressContext *videoCompressContext = (CallbackVideoCompressContext *)data;
    if (videoCompressContext == nullptr) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "saveVideo2sandbox VideoCompressContext is null");
        return;
    }

    // 打开Rawfile文件。
    RawFile *rawFile =
        OH_ResourceManager_OpenRawFile(videoCompressContext->resMgr, videoCompressContext->rawFileName.c_str());
    if (rawFile == nullptr) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "saveVideo2sandbox OpenRawFile fail!");
        // 释放资源
        OH_ResourceManager_ReleaseNativeResourceManager(videoCompressContext->resMgr);
        return;
    }
    // 获取文件大小
    long imageDataSize = OH_ResourceManager_GetRawFileSize(rawFile);
    // 申请内存
    std::unique_ptr<char[]> imageData = std::make_unique<char[]>(imageDataSize);
    // TODO：知识点：通过Rawfile的API接口读取Rawfile文件
    long rawFileOffset = OH_ResourceManager_ReadRawFile(rawFile, imageData.get(), imageDataSize);

    // 保存所选视频的沙箱路径
    std::string targetSandboxPath = videoCompressContext->sandboxDir + videoCompressContext->inputFileName;
    // TODO：知识点：通过std::ofstream，将读取的数据写入沙箱文件
    std::ofstream inputFile(targetSandboxPath, std::ios::binary);
    if (!inputFile) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "saveVideo2sandbox 创建沙箱输入文件失败");
        // 释放资源
        OH_ResourceManager_CloseRawFile(rawFile);
        OH_ResourceManager_ReleaseNativeResourceManager(videoCompressContext->resMgr);
        return;
    }

    // 写文件
    inputFile.write(imageData.get(), imageDataSize);
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "saveVideo2sandbox 视频写入沙箱成功，沙箱路径：%{public}s",
                 targetSandboxPath.c_str());

    // 关闭文件
    inputFile.close();

    // 创建目标压缩文件
    std::string dstVideoFileName = videoCompressContext->sandboxDir + getCurrentDateTime() + ".mp4";
    std::ofstream dstFile(dstVideoFileName, std::ios::binary);
    // 关闭压缩文件
    dstFile.close();
    // TODO: 知识点：调用压缩方法，成功则返回压缩后视频的沙箱路径
    int ret = VideoCompress(targetSandboxPath.c_str(), dstVideoFileName.c_str(), videoCompressContext->resolvingpower,
                            videoCompressContext->debugFFmpeg);
    if (ret != -1) {
        videoCompressContext->result = dstVideoFileName;
    }
}

// 业务逻辑处理完成回调函数，在业务逻辑处理函数执行完成或取消后触发，由EventLoop线程中执行。
static void CompressVideoCallbackCompleteCB(napi_env env, napi_status status, void *data) {
    CallbackVideoCompressContext *VideoCompressContext = (CallbackVideoCompressContext *)data;
    if (VideoCompressContext == nullptr) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "saveVideo2sandbox VideoCompressContext is null");
        return;
    }
    napi_value callback = nullptr;
    napi_get_reference_value(env, VideoCompressContext->callbackRef, &callback);
    napi_value undefined = nullptr;
    napi_get_undefined(env, &undefined);
    napi_value callbackResult = nullptr;
    napi_value result;
    napi_create_string_utf8(env, VideoCompressContext->result.c_str(), NAPI_AUTO_LENGTH, &result);
    // 执行回调函数
    napi_call_function(env, undefined, callback, 1, &result, &callbackResult);
    // 删除napi_ref对象
    if (VideoCompressContext->callbackRef != nullptr) {
        napi_delete_reference(env, VideoCompressContext->callbackRef);
    }
    // 删除异步工作项
    napi_delete_async_work(env, VideoCompressContext->asyncWork);
    delete VideoCompressContext;
}

// 视频压缩接口，供ArkTS侧调用
static napi_value CompressVideoCallback(napi_env env, napi_callback_info info) {
    // 异步工作项上下文用户数据，传递到异步工作项的execute、complete中传递数据
    auto videoCompressContext = new CallbackVideoCompressContext{.asyncWork = nullptr};
    if (videoCompressContext == nullptr) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "saveVideo2sandbox new VideoCompressContext fail!");
        return nullptr;
    }
    size_t argc = 5;
    napi_value args[5];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    // 获取保存文件的目标目录
    size_t targetDirectorSize;
    char targetDirectoryBuf[512];
    napi_get_value_string_utf8(env, args[0], targetDirectoryBuf, sizeof(targetDirectoryBuf), &targetDirectorSize);
    std::string targetDirectory(targetDirectoryBuf, targetDirectorSize);
    videoCompressContext->sandboxDir = targetDirectory;

    // 分辨率百分比
    napi_get_value_int32(env, args[1], &videoCompressContext->resolvingpower);

    // 初始化native resource manager
    videoCompressContext->resMgr = OH_ResourceManager_InitNativeResourceManager(env, args[2]);

    videoCompressContext->rawFileName = RAWFILE_VIDEO_NAME;

    // 是否开启ffmpeg代码调试
    int isDebugFFmpeg = 0;
    napi_get_value_int32(env, args[3], &isDebugFFmpeg);
    videoCompressContext->debugFFmpeg = (isDebugFFmpeg > 0 ? true : false);

    // ArkTS端的回调函数
    napi_valuetype valueType = napi_undefined;
    napi_typeof(env, args[4], &valueType);
    if (valueType != napi_function) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "saveVideo2sandbox param[4] is not function");
        return nullptr;
    }
    napi_create_reference(env, args[4], 1, &videoCompressContext->callbackRef);

    // 创建async work，创建成功后通过最后一个参数接收async work的handle
    napi_value resourceName = nullptr;
    napi_create_string_utf8(env, "CompressVideoCallback", NAPI_AUTO_LENGTH, &resourceName);
    napi_create_async_work(env, nullptr, resourceName, CompressVideoCallbackExecuteCB, CompressVideoCallbackCompleteCB,
                           (void *)videoCompressContext, &videoCompressContext->asyncWork);
    // 将刚创建的async work加到队列，由底层去调度执行
    napi_queue_async_work(env, videoCompressContext->asyncWork);
    // 原生方法返回空对象
    napi_value result = 0;
    napi_get_null(env, &result);
    return result;
}

EXTERN_C_START
static napi_value Init(napi_env env, napi_value exports) {
    napi_property_descriptor desc[] = {
        {"compressVideoCallback", nullptr, CompressVideoCallback, nullptr, nullptr, nullptr, napi_default, nullptr}};
    napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc);
    return exports;
}
EXTERN_C_END

static napi_module demoModule = {
    .nm_version = 1,
    .nm_flags = 0,
    .nm_filename = nullptr,
    .nm_register_func = Init,
    .nm_modname = "videocompress",
    .nm_priv = ((void *)0),
    .reserved = {0},
};

extern "C" __attribute__((constructor)) void RegisterVideocompressModule(void) { napi_module_register(&demoModule); }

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
 * 1.将编译好的libcurl.so libcurl.so.4 libnghttp2.so libnghttp2.so.14 libzstd.so放入libs中相应的目录
 * 2.将libcurl头文件放入cpp目录下
 * 3.在cpp文件中引入相关头文件 
 * 4.使用libcurl三方库及文件流实现saveImageOfInternet接口
 * 5.使用Rawfile的API接口及文件流saveImageOfRawfile接口
 */

#include <fstream>
#include "napi/native_api.h"
#include "hilog/log.h"
#include "rawfile/raw_file_manager.h"
#include "rawfile/raw_file.h"
#include "curl/curl.h"

const int GLOBAL_RESMGR = 0xFF00;
const char *TAG = "[testTag]";

// TODO：知识点：回调函数，将获取的数据写入文件
static size_t WriteCallback(void *contents, size_t size, size_t nmemb, void *userp) {
    std::ofstream *file = static_cast<std::ofstream  *>(userp);
     file->write(static_cast<char *>(contents), (size * nmemb));
     return (size * nmemb);
}

/**
 * 网络图片保存到沙箱路径
 * @param env
 * @param info
 * @return 返回图片保存的沙箱地址
 */
static napi_value saveImageOfInternet(napi_env env, napi_callback_info info) {
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "saveImageOfInternet Begin");
    size_t argc = 3;
    napi_value argv[3] = {nullptr};
    napi_get_cb_info(env, info, &argc, argv, nullptr, nullptr);
    
    // 网络图片
    size_t internetPicSize;
    char internetPicBuf[512];
    napi_get_value_string_utf8(env, argv[0], internetPicBuf, sizeof(internetPicBuf), &internetPicSize);
    std::string internetPicUrl(internetPicBuf, internetPicSize);
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "saveImageOfInternet 网络图片路径：%{public}s", internetPicBuf);

    // 保存文件沙箱目录
    size_t targetDirectorSize;
    char targetDirectoryBuf[512];
    napi_get_value_string_utf8(env, argv[1], targetDirectoryBuf, sizeof(targetDirectoryBuf), &targetDirectorSize);
    std::string targetDirectory(targetDirectoryBuf, targetDirectorSize);
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "saveImageOfInternet 保存路径：%{public}s", targetDirectoryBuf);
    
    // 沙箱中的图片名
    size_t internetSandBoxFileNameSize;
    char internetSandBoxFileNameBuf[512];
    napi_get_value_string_utf8(env, argv[2], internetSandBoxFileNameBuf, sizeof(internetSandBoxFileNameBuf),
        &internetSandBoxFileNameSize);
    std::string internetSandBoxFileName(internetSandBoxFileNameBuf, internetSandBoxFileNameSize);

    // 图片沙箱完整路径
    std::string targetSandboxPath = targetDirectory + internetSandBoxFileName; // 保存目标网络图片的沙箱路径
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "saveImageOfInternet 保存沙箱文件：%{public}s",
                 targetSandboxPath.c_str());
    // TODO：知识点：初始化curl, 通过libcurl实现下载图片功能
    CURL *curl = curl_easy_init();
    if (curl) {
        // TODO：知识点： 通过std::ofstream创建目标图片文件
        std::ofstream outputFile(targetSandboxPath, std::ios::binary);
        if (!outputFile) {
            OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "saveImageOfInternet 创建目标文件失败");
            curl_easy_cleanup(curl);
            return nullptr;
        }
        // 网络图片数据写入到目标图片文件
        curl_easy_setopt(curl, CURLOPT_URL, internetPicUrl.c_str());
        OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "saveImageOfInternet internetPicUrl：%{public}s",
                     internetPicUrl.c_str());
        curl_easy_setopt(curl, CURLOPT_WRITEFUNCTION, WriteCallback);
        curl_easy_setopt(curl, CURLOPT_WRITEDATA, &outputFile);
        CURLcode res = curl_easy_perform(curl);
        if (res != CURLE_OK) {
            OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG,
                         "saveImageOfInternet 下载图片失败，%{public}d,  %{public}s", res, curl_easy_strerror(res));
            outputFile.close();
            curl_easy_cleanup(curl);
            std::remove(targetSandboxPath.c_str());
            return nullptr;
        }
        curl_easy_cleanup(curl);
        outputFile.close();
        OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "saveImageOfInternet 下载图片成功，路径：%{public}s",
                     targetSandboxPath.c_str());
    } else {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "saveImageOfInternet 初始化curl失败");
        return nullptr;
    }
    
    napi_value strSandBoxPath;
    napi_create_string_utf8(env, targetSandboxPath.c_str(), NAPI_AUTO_LENGTH, &strSandBoxPath);
    return strSandBoxPath;
}

/**
 * rawfile文件保存到沙箱路径
 * @param env
 * @param info
 * @return 返回图片保存的沙箱地址
 */
static napi_value saveImageOfRawfile(napi_env env, napi_callback_info info) {
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "saveImageOfRawfile Begin");
    size_t argc = 3;
    napi_value argv[3] = {nullptr};
    napi_get_cb_info(env, info, &argc, argv, nullptr, nullptr);

    // 初始化native resource manager
    NativeResourceManager *mNativeResMgr = OH_ResourceManager_InitNativeResourceManager(env, argv[0]);
    // 获取源文件rawfile目录
    size_t rawFileNameSize;
    char rawFileNameBuf[512];
    napi_get_value_string_utf8(env, argv[1], rawFileNameBuf, sizeof(rawFileNameBuf), &rawFileNameSize);
    std::string rawFileName(rawFileNameBuf, rawFileNameSize);
    // 获取保存文件的目标目录
    size_t targetDirectorSize;
    char targetDirectoryBuf[512];
    napi_get_value_string_utf8(env, argv[2], targetDirectoryBuf, sizeof(targetDirectoryBuf), &targetDirectorSize);
    std::string targetDirectory(targetDirectoryBuf, targetDirectorSize);
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "saveImageOfRawfile targetPath:%{public}s", targetDirectoryBuf);

    // 打开Rawfile文件。
    RawFile *rawFile = OH_ResourceManager_OpenRawFile(mNativeResMgr, rawFileName.c_str());
    if (rawFile == nullptr) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "saveImageOfRawfile OpenRawFile fail!");
        // 释放资源
        OH_ResourceManager_ReleaseNativeResourceManager(mNativeResMgr);
        return nullptr;
    }
    // 获取文件大小
    long imageDataSize = OH_ResourceManager_GetRawFileSize(rawFile);
    // 申请内存
    std::unique_ptr<char[]> imageData = std::make_unique<char[]>(imageDataSize);
    // TODO：知识点： 通过Rawfile的API接口读取Rawfile文件
    long rawFileOffset = OH_ResourceManager_ReadRawFile(rawFile, imageData.get(), imageDataSize);
    // 保存目标网络图片的沙箱路径
    std::string targetSandboxPath = targetDirectory + rawFileName;
    // TODO：知识点： 通过std::ofstream，将读取的数据写入沙箱文件
    std::ofstream outputFile(targetSandboxPath, std::ios::binary);
    if (!outputFile) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "saveImageOfRawfile 创建沙箱目标文件失败");
        // 释放资源
        OH_ResourceManager_CloseRawFile(rawFile);
        OH_ResourceManager_ReleaseNativeResourceManager(mNativeResMgr);
        return nullptr;
    }
    // 写文件
    outputFile.write(imageData.get(), imageDataSize);
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "saveImageOfRawfile 图片写入沙箱成功，沙箱路径：%{public}s",
                 targetSandboxPath.c_str());
    // 关闭文件
    outputFile.close();
    // 释放资源
    OH_ResourceManager_CloseRawFile(rawFile);
    OH_ResourceManager_ReleaseNativeResourceManager(mNativeResMgr);
    // 返回沙箱路径
    napi_value strSandBoxPath;
    napi_create_string_utf8(env, targetSandboxPath.c_str(), NAPI_AUTO_LENGTH, &strSandBoxPath);
    return strSandBoxPath;
}

EXTERN_C_START
static napi_value Init(napi_env env, napi_value exports) {
    // TODO：知识点：napi_property_descriptor 为结构体，做用是描述扩展暴露的 属性/方法 的描述。
    napi_property_descriptor desc[] = {
        {"saveImageOfInternet", nullptr, saveImageOfInternet, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"saveImageOfRawfile", nullptr, saveImageOfRawfile, nullptr, nullptr, nullptr, napi_default, nullptr}};
    // TODO: 知识点：定义暴露的方法
    napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc);
    return exports;
}
EXTERN_C_END

static napi_module demoModule = {
    .nm_version = 1,
    .nm_flags = 0,
    .nm_filename = nullptr,
    .nm_register_func = Init,
    .nm_modname = "nativesavepictosandbox",
    .nm_priv = ((void *)0),
    .reserved = {0},
};

extern "C" __attribute__((constructor)) void RegisterNativerawfileModule(void) { napi_module_register(&demoModule); }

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
 */
#include <fstream>
#include "napi/native_api.h"
#include "hilog/log.h"
#include "curl/curl.h"

const int GLOBAL_RESMGR = 0xFF00;
const char *TAG = "[pic2sandbox]";

// TODO：知识点：回调函数，将获取的数据写入文件
static size_t WriteCallback(void *contents, size_t size, size_t nmemb, void *userp) {
    std::ofstream *file = static_cast<std::ofstream *>(userp);
    file->write(static_cast<char *>(contents), (size * nmemb));
    return (size * nmemb);
}

/**
 * 网络图片保存到沙箱路径
 * @param env
 * @param info
 * @return 返回图片保存的沙箱地址
 */
static std::string SaveImageOfInternet(char *internetPicUrl, char *sandboxPath) {
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "saveImageOfInternet Begin，%{public}s", internetPicUrl);
    // TODO：知识点：初始化curl, 通过libcurl实现下载图片功能
    CURL *curl = curl_easy_init();
    if (curl) {
        // TODO：知识点： 通过std::ofstream创建目标图片文件
        std::ofstream outputFile(sandboxPath, std::ios::binary);
        if (!outputFile) {
            OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "saveImageOfInternet %{public}s创建失败。%{public}d，%{public}s",
                sandboxPath, errno, strerror(errno));
            curl_easy_cleanup(curl);
            return "";
        }
        // 网络图片数据写入到目标图片文件
        curl_easy_setopt(curl, CURLOPT_URL, internetPicUrl);
        curl_easy_setopt(curl, CURLOPT_SSL_VERIFYPEER, 0L);
        curl_easy_setopt(curl, CURLOPT_SSL_VERIFYHOST, 0L);
        OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "saveImageOfInternet internetPicUrl：%{public}s",
                     internetPicUrl);
        curl_easy_setopt(curl, CURLOPT_WRITEFUNCTION, WriteCallback);
        curl_easy_setopt(curl, CURLOPT_WRITEDATA, &outputFile);
        curl_easy_setopt(curl, CURLOPT_NOSIGNAL, 1);   // 崩溃问题
        CURLcode res = curl_easy_perform(curl);
        if (res != CURLE_OK) {
            OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG,
                         "saveImageOfInternet 下载图片失败，%{public}d,  %{public}s", res, curl_easy_strerror(res));
            outputFile.close();
            curl_easy_cleanup(curl);
            std::remove(sandboxPath);
            return "";
        }
        curl_easy_cleanup(curl);
        outputFile.close();
        OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "saveImageOfInternet 下载图片成功，路径：%{public}s",
                     sandboxPath);
    } else {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "saveImageOfInternet 初始化curl失败");
        return "";
    }
    return sandboxPath;
}
EXTERN_C_START
 std::string DownloadInternetFileWrapper(char *internetPicUrl, char *sandboxPath) { return
 SaveImageOfInternet(internetPicUrl, sandboxPath); } 
EXTERN_C_END
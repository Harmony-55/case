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

#ifndef COMMONAPPDEVELOPMENT_PROGRESSNOTIFY_H
#define COMMONAPPDEVELOPMENT_PROGRESSNOTIFY_H

#include "napi/native_api.h"
// 线程安全回调结构体
typedef struct CallbackContext {
    napi_env env = nullptr;
    napi_threadsafe_function tsfn = nullptr; // 线程安全函数
    int progress = 0;
} CallbackContext;

// 进度通知类
class ProgressNotify {
public:
    ~ProgressNotify() {}

    static ProgressNotify *GetInstance() 
    { 
        return &ProgressNotify::instance; 
    }
    // 调用ArkTS的回调函数
    static void CallTS(napi_env env, napi_value jsCb, void *context, void *data);
    // 执行下载任务
    static void DownloadTask(CallbackContext *context);
    // 启动下载接口
    static napi_value StartDownload(napi_env env, napi_callback_info info);
    // 导出Native接口
    bool Export(napi_env env, napi_value exports);

private:
    static ProgressNotify instance;
};

#endif // COMMONAPPDEVELOPMENT_PROGRESSNOTIFY_H

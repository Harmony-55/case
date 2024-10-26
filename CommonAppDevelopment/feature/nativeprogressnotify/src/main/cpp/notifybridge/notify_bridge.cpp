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

#include <thread>
#include "hilog/log.h"
#include "notify_bridge.h"

NotifyBridge NotifyBridge::instance;
void NotifyBridge::CallTS(napi_env env, napi_value jsCb, void *context, void *data) {
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "begin callTS");    
    if (env != nullptr) {
        CallbackContext *arg = (CallbackContext *)data;
        napi_value progress;
        napi_create_int32(arg->env, arg->progress, &progress);
        napi_call_function(arg->env, nullptr, jsCb, 1, &progress, nullptr);
    } else {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "env is null");
    }
}

napi_value NotifyBridge::StartDownload(napi_env env, napi_callback_info info) {
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "begin startDownload");
    size_t argc = 1;
    napi_value args[1] = {nullptr};
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);

    auto asyncContext = new CallbackContext();
    asyncContext->env = env;
    // 创建线程安全函数
    napi_value workName;
    napi_create_string_utf8(env, "nativeprogressdownload", NAPI_AUTO_LENGTH, &workName);
    napi_threadsafe_function tsfn;
    napi_create_threadsafe_function(env, args[0], nullptr, workName, 0, 1, nullptr, nullptr, nullptr,
                                    NotifyBridge::CallTS, &tsfn);
    asyncContext->tsfn = tsfn;
    // TODO 知识点：启动下载线程，在子线程中执行下载任务并实时将进度通知到ArkTs线程
    std::thread downloadThread(DownloadTask, asyncContext);
    downloadThread.detach();
    return nullptr;
}

// 导出下载接口。
bool NotifyBridge::Export(napi_env env, napi_value exports) {
    if ((env == nullptr) || (exports == nullptr)) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "Export: env or exports is null");
        return false;
    }
    napi_property_descriptor desc[] = {
        {"startDownload", nullptr, NotifyBridge::StartDownload, nullptr, nullptr, nullptr, napi_default, nullptr}};
    if (napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc) != napi_ok) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "Export: napi_define_properties failed");
    }
    return true;
}
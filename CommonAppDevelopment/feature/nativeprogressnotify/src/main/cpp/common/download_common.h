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
#ifndef COMMONAPPDEVELOPMENT_DOWNLOADCOMM_H
#define COMMONAPPDEVELOPMENT_DOWNLOADCOMM_H

#include "napi/native_api.h"

const int GLOBAL_RESMGR = 0xFF00;
const int NOTIFY_INTERVAL = 100; // 通知时间间隔
#define TAG "[nativeprogressnotify]"

// 线程安全回调结构体
typedef struct CallbackContext {
    napi_env env = nullptr;
    napi_threadsafe_function tsfn = nullptr; // 线程安全函数
    int progress = 0;
    int ret = -1;
} CallbackContext;

#endif //COMMONAPPDEVELOPMENT_DOWNLOADCOMM_H

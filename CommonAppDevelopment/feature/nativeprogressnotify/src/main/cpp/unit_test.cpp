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

#include "gtest/gtest.h"
#include "hilog/log.h"
#include <thread>
#include "common/download_common.h"
#include "download/download.h"
#include "notifybridge/notify_bridge.h"

// 正常路径，传正常文件路径
TEST(TestDownloadNotify, Download_True_FilePath_Progress) {
    auto asyncContext = new CallbackContext();
    asyncContext->env = nullptr;
    // 创建线程安全函数
    napi_value workName;
    napi_create_string_utf8(nullptr, "nativeprogressdownload", NAPI_AUTO_LENGTH, &workName);
    napi_threadsafe_function tsfn;
    napi_create_threadsafe_function(nullptr, nullptr, nullptr, workName, 0, 1, nullptr, nullptr, nullptr,
                                    NotifyBridge::CallTS, &tsfn);
    asyncContext->tsfn = tsfn;
    // 传正常下载文件路径，测试c++的DownloadTask接口，断言下载成功
    asyncContext->downloadFilePath = "https://gitee.com/feature/imagedepthcopy/src/main/resources/rawfile/depthCopy.png";  // 下载文件路径
    bool ret = DownloadTask(asyncContext);
    // 断言返回成功
    ASSERT_TRUE(ret);
}

// 异常路径，文件路径传空
TEST(TestDownloadNotify, Download_Null_FilePath_Progress) {
    auto asyncContext = new CallbackContext();
    asyncContext->env = nullptr;
    // 创建线程安全函数
    napi_value workName;
    napi_create_string_utf8(nullptr, "nativeprogressdownload", NAPI_AUTO_LENGTH, &workName);
    napi_threadsafe_function tsfn;
    napi_create_threadsafe_function(nullptr, nullptr, nullptr, workName, 0, 1, nullptr, nullptr, nullptr,
                                    NotifyBridge::CallTS, &tsfn);
    asyncContext->tsfn = tsfn;
    // 传空的下载文件路径，测试c++的DownloadTask接口，断言下载失败
    asyncContext->downloadFilePath = "";  // 空下载文件路径
    bool ret = DownloadTask(asyncContext);
    // 断言返回失败
    ASSERT_FALSE(ret);
}

GTEST_API_ int main(int args, char **argv) {
    printf("Running main() from %s\n", __FILE__);
    testing::InitGoogleTest(&args, argv);
    return RUN_ALL_TESTS();
}

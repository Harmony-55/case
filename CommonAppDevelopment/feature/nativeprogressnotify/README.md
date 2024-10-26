# 在Native侧实现进度通知功能

### 介绍

本示例通过模拟下载场景介绍如何将Native的进度信息实时同步到ArkTS侧。

### 效果图预览

![](../../product/entry/src/main/resources/base/media/native_progress_notify.gif)

**使用说明**

1. 点击“Start Download“按钮后，Native侧启动子线程模拟下载任务
2. Native侧启动子线程模拟下载，并通过Arkts的回调函数将进度信息实时传递到Arkts侧

### 实现思路

1. 前端进度条使用Progress绘制
    ```typescript
    Progress({ value: this.progress, total: 100, type: ProgressType.Ring })
        .width($r('app.integer.progress_size'))
        .height($r('app.integer.progress_size'))
        .animation({ duration: NativeProgressNotifyConstants.PROGRESS_ANIMATION_DURATION, curve: Curve.Ease })
        .style({ strokeWidth: 15 })
    ```
2. JS侧调用Native侧方法，并传入用于接收下载进度的回调函数，在该回调函数中更改状态变量
   ```typescript
   naitiveprogressnotify.startDownload((data: number) => {
       this.progress = data;
       logger.info(TAG, '[NativeProgressNotify]progress:' + this.progress);
   })
   ```
3. Naitive侧使用std::thread创建子线程执行模拟下载的任务
   ```cpp
   std::thread downloadThread(downloadTask, asyncContext);
   downloadThread.detach();
   ```
4. Native侧模拟下载的线程中，每100ms执行一次uv_queue_work；向eventloop事件堆栈push异步任务
   ```cpp
    while (context && context->progress < 100) {
        context->progress += 1;
        napi_acquire_threadsafe_function(context->tsfn);
        napi_call_threadsafe_function(context->tsfn, (void *)context, napi_tsfn_blocking);
        std::this_thread::sleep_for(std::chrono::milliseconds(100));
    }
   ```
5. 在模拟下载任务的子线程中，调用napi_call_function来执行Arkts回调，向Arkts侧传递进度信息
   ```cpp
    napi_create_int32(arg->env, arg->progress, &progress);
    napi_call_function(arg->env, nullptr, jsCb, 1, &progress, nullptr);
   ```
6. 编写CMakeLists.txt
   ```cpp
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
     file(GLOB_RECURSE TEST_SRC_FILES ${TEST_SRC_DIR}/\*.cpp)  
     # 单元测试文件和业务源文件打包到一个可执行测试文件中，将生成的可执行文件上传到设备进行Gtest单元测试。
     add_executable(util_test ${TEST_SRC_FILES} unit_test.cpp)
     target_link_libraries(util_test PUBLIC libgtest.so libgtest_main.so libace_napi.z.so libhilog_ndk.z.so)
   endif()
   ```
### 高性能知识点

本例中，在Native侧使用子线程执行下载任务，从而避免对主线程资源的占用，能有效提升性能

### 工程结构&模块类型

   ```
   verifycode                                       // har类型
   |---constants
   |   |---NativeProgressNotifyContants.ets         // 常量
   |---view
   |   |---NativeProgressNotify.ets                 // 视图层
   |---src\main\cpp\common
   |   |---download_common.h                        // Native层-公用头文件
   |---src\main\cpp\download
   |   |---download.h                               // Native层-下载业务
   |   |---download.cpp                             // Native层-下载业务
   |---src\main\cpp\notifybridge
   |   |---notify_bridge.h                          // Native层-桥接层
   |   |---notify_bridge.cpp                        // Native层-桥接层
   |---src\main\cpp\
   |   |---napi_init.cpp                            // Native层-入口文件
   |   |---unit_test.cpp                            // Native层-GTest单元测试用例文件
   ```

### 模块依赖

**不涉及**

### 参考资料

1. [Progress](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-progress-0000001820880889)
2. [Napi](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/napi-introduction-0000001821000409)
3. [GTest接入应用指导](../../doc/GTEST_ADAPATATION.md)
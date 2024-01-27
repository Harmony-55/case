# AKI跨线程调用JS方案

### 介绍

针对JS与C/C++跨语言访问场景，NAPI使用比较繁琐。而AKI提供了极简语法糖使用方式，一行代码完成JS与C/C++的无障碍跨语言互调，使用方便。例如，AKI编写跨线程调用JS函数场景代码只需要10行左右，而用NAPI编写需要30行左右。本示例将介绍如何使用AKI实现跨线程调用JS函数，实现对变量value做加10操作的场景，为开发者使用AKI提供参考。NAPI实现跨线程调用JS代码，可查看[NAPI实现跨线程调用](https://gitee.com/openharmony/applications_app_samples/blob/master/code/Performance/PerformanceLibrary/feature/nativeThreadsCallJS/src/main/cpp/hello.cpp)。

### 效果图预览

<img src="../../screenshots/device/AkiThreadsCallJs.gif">

**使用说明**

1. 点击页面“AKI跨线程调用JS函数”按钮，每次点击，显示数值加10。

### 实现思路

1. 使用AKI的JSBIND_ADDON注册OpenHarmony Native插件。源码参考[hello.cpp](https://gitee.com/harmonyos-cases/cases/blob/master/CommonAppDevelopment/feature/akithreadscalljs/src/main/cpp/hello.cpp)。

   ```c++
   ...
   // 使用JSBIND_ADDON注册OpenHarmony Native插件，可从JavaScript import导入插件。注册AKI插件名:即为编译*.so名称，规则与NAPI一致。
   JSBIND_ADDON(aki_threads_call_js)
   ...
   ```

2. 使用AKI的JSBIND_GLOBAL注册FFI特性。在JSBIND_GLOBAL作用域下使用AKI的JSBIND_FUNCTION绑定C++全局函数AkiThreadsCallJs。源码参考[hello.cpp](https://gitee.com/harmonyos-cases/cases/blob/master/CommonAppDevelopment/feature/akithreadscalljs/src/main/cpp/hello.cpp)。

   ```c++
   ...
   // 使用JSBIND_GLOBAL注册FFI特性。用于圈定需要绑定的全局函数作用域。
   JSBIND_GLOBAL() {
       // 在JSBIND_GLOBAL作用域下使用JSBIND_FUNCTION绑定C++全局函数后，可从JavaScript直接调用。
       JSBIND_FUNCTION(AkiThreadsCallJs);
   }
   ```

3. 在AkiThreadsCallJs中创建子线程，子线程中使用aki::JSBind::GetJSFunction获取指定JavaScript函数akiAccumulate的句柄后，使用Invoke触发调用。源码参考[hello.cpp](https://gitee.com/harmonyos-cases/cases/blob/master/CommonAppDevelopment/feature/akithreadscalljs/src/main/cpp/hello.cpp)。

   ```c++
   // 定义C++函数AkiThreadsCallJs。从native主线程中创建子线程subThread调用JavaScript函数。
   void AkiThreadsCallJs(int value) {
       // 创建子线程subThread
       std::thread subThread([=]() {
           // 使用aki::JSBind::GetJSFunction获取指定JavaScript函数句柄后，使用Invoke触发调用。这里获取JS侧定义的函数akiAccumulate。
           if (auto func = aki::JSBind::GetJSFunction("akiAccumulate")) {
               // 定义一个函数对象callback，该函数对象接受一个整数参数并返回void。
               std::function<void(int)> callback = [](int value) {};
               // 调用JavaScript函数，Invoke<T>指定返回值类型。
               func->Invoke<void>(value, callback);
           }
       });
       // 将子线程subThread从主线程中分离出来,独立运行。
       subThread.detach();
       return;
   }
   ```

4. 在ArkTS侧使用AKI的JSBind.bindFunction绑定JavaScript全局函数akiAccumulate。使用AKI调用C++全局函数AkiThreadsCallJs。源码参考[AkiView.ets](https://gitee.com/harmonyos-cases/cases/blob/master/CommonAppDevelopment/feature/akithreadscalljs/src/main/ets/view/AkiView.ets)。

   ```typescript
   ...
   // 使用AKI的JSBind.bindFunction绑定JavaScript全局函数。
   libaki.JSBind.bindFunction("akiAccumulate", (values: number) => {
     // 对变量value做加10操作，刷新Text组件的value值。
     values += 10;
     this.value = values;
   });
   // TODO：知识点：使用AKI调用C++全局函数AkiThreadsCallJs，并传入参数value。
   libaki.AkiThreadsCallJs(this.value);
   ...
   ```

本示例完整代码请参考[AKI跨线程调用](https://gitee.com/harmonyos-cases/cases/blob/master/CommonAppDevelopment/feature/akithreadscalljs/src/main/cpp/hello.cpp)。

### 高性能知识点

1. AKI使用方便，但相比于NPAI，对性能的损耗相对会多一些。对性能要求不高，且更需要易用性开发的场景，推荐使用AKI。

### 工程结构&模块类型

   ```
   akithreadscalljs                               // har类型
   |---src\main\cpp
   |   |---hello.cpp                              // native层-native侧业务处理
   |   |---CMakeLists.txt                         // native层-AKI相关CMake配置
   |---src\main\ets\view
   |   |---AkiView.ets                            // 视图层-AKI跨线程调用JS函数页面 
   ```

### 模块依赖

1. 本模块依赖[AKI](https://gitee.com/openharmony-sig/aki#-%E5%BF%AB%E9%80%9F%E6%8E%A5%E5%85%A5-)。

### 参考资料

[AKI](https://gitee.com/openharmony-sig/aki)
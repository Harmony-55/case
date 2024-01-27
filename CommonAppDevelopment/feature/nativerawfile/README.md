# 读Rawfile中部分内容

### 介绍

本示例主要介绍Native如何读取Rawfile中文本文件部分内容以及如何在Native中加入hilog日志。

### 效果图预览

![](../../screenshots/device/RawFile.gif)

**使用说明**

1. 直接进入页面即可显示当前默认读取的部分内容
2. 输入读取位置、读取长度，点击开始读取按钮，即可读取指定部分内容

### 实现思路

Native中加入hilog日志的实现主要步骤如下：

1. 在CMakeLists中通过target_link_libraries导入libhilog_ndk.z.so。

2. 在需要打印hilog日志的cpp文件开头引入头文件 #include "hilog/log.h"。

3. 在需要打印日志的地方通过OH_LOG_Print打印日志。日志级别有LOG_INFO、LOG_ERROR等。

Native读取Rawfile中文本文件部分内容主要步骤如下：

1. 在前端通过调用Native中的getRawFileContent接口读取文件部分内容。传入的参数为文件名、开始读取位置、读取文件长度。

2. 在Native的getRawFileContent接口中通过Rawfile的API接口以及pread函数读取Rawfile文件部分内容。

### 高性能知识点

**不涉及**

### 工程结构&模块类型

   ```
   nativerawfile                                   // har类型
   |---src\main\ets\components\mainpage
   |   |---MainPage.ets                            // 视图层-读取Rawfile文本文件部分内容界面
   |---src\main\cpp
   |   |---nativeRawFile.cpp                       // native层-读取Rawfile文本文件部分内容逻辑实现
   ```

### 模块依赖

**不涉及**
### 参考资料

**不涉及**
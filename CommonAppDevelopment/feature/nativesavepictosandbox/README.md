# Native保存图片到应用沙箱

### 介绍

本示例主要介绍Native如何将网络上的图片及Rawfile中的图片保存到应用沙箱中。

### 效果图预览

![](../../product/entry/src/main/resources/base/media/native_image2sandbox.gif)

**使用说明**

1. rawfile路径下存有一张图片sandBoxTest.jpg。

2. 设备连接上网络。

3. 从首页进入本页面，前端通过调用Native侧暴露的saveImageOfRawfile接口将rawfile中的图片sandBoxTest.jpg保存到应用沙箱中并返回沙箱路径到前端进行显示；同时前端通过调用Native侧暴露的saveImageOfInternet接口将网络图片http://placekitten.com/200/300保存到应用沙箱中并返回沙箱路径到前端进行显示。

具体代码可参考[NativePictureToSandboxView.ets](./src/main/ets/view/NativePictureToSandboxView.ets)以及[native_picture_to_sandbox.cpp](./src/main/cpp/native_picture_to_sandbox.cpp)。

### 实现思路

#### Native保存Rawfile图片到沙箱的实现主要步骤如下

1. 在前端通过调用Native中的saveImageOfRawfile接口获取沙箱地址并将沙箱地址转换为url地址绑定到Image组件显示。传入的参数为js的资源对象、rawfile中的图片名、获取应用的文件路径。

   ```typescript
    // TODO：知识点：通过Native暴露的接口saveImageOfRawfile接口获取rawfile中图片保存在沙箱中的路径
    let sandBoxPath:string = testNapi.saveImageOfRawfile(this.resMgr, this.rawfilePicpath, this.fileDir);
    if (sandBoxPath === undefined) {
      this.rawfileSandBoxPath = "Rawfile图片写入失败！"
    } else {
      // 将沙箱地址转换为url地址
      this.rawfileSandBoxPath = fileUri.getUriFromPath(sandBoxPath);
    }
   ```

2. 在Native的saveImageOfRawfile接口中通过Rawfile的API接口以及文件流将图片资源写入沙箱。

   ```c++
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
    // 读取rawfile
    long rawFileOffset = OH_ResourceManager_ReadRawFile(rawFile, imageData.get(), imageDataSize);
    // 保存目标网络图片的沙箱路径
    std::string targetSandboxPath = targetDirectory + rawFileName;
    // 打开沙箱文件的文件输出流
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
   ```
   
#### Native保存网络图片到沙箱的实现主要步骤如下：
1. 参考[libcurl编译](https://gitee.com/openharmony-sig/tpc_c_cplusplus/blob/master/thirdparty/curl/docs/hap_integrate.md)，编译libcurl.so等相关库文件。当前编译后加载libcurl.so时，通过hilog日志发现依赖了libcurl.so libcurl.so.4 libnghttp2.so libnghttp2.so.14 libzstd.so几个so文件。

2. 将开源库libcurl相关so文件放入模块下的libs相应目录

3. 在CMakeLists中导入相关库文件

   ```c++   
   target_link_directories(nativesavepictosandbox PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/../../../libs/${OHOS_ARCH}/)
   target_link_libraries(nativesavepictosandbox PUBLIC libace_napi.z.so libzstd.so libnghttp2.so libcurl.so libhilog_ndk.z.so librawfile.z.so)
   ```
   
4. 在前端通过调用Native中的saveImageOfInternet接口获取沙箱地址并将沙箱地址转换为url地址绑定到Image组件显示。传入的参数为js的资源对象、rawfile中的图片名、获取应用的文件路径。

   ```typescript
    // TODO：知识点：通过Native暴露的接口saveImageOfInternet接口获取下载的网络图片保存在沙箱中的路径
    sandBoxPath = testNapi.saveImageOfInternet(this.internetPicUrl, this.fileDir, this.internetSandBoxFileName);
    if (sandBoxPath === undefined) {
      this.internetSandBoxPath = "网络图片写入失败！"
    } else {
      // 将沙箱地址转换为url地址
      this.internetSandBoxPath = fileUri.getUriFromPath(sandBoxPath);
    }
   ```
5. 在Native的saveImageOfInternet接口中通过第三方插件libcurl及文件流将网络图片写入沙箱

   ```c++
   // 初始化curl
    CURL *curl = curl_easy_init();
    if (curl) {
        // 创建目标图片文件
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
   ```

### 高性能知识点

**不涉及**

### 工程结构&模块类型

   ```
   nativesavepictosandbox                               // har类型
   |---src\main\ets\view\
   |   |---NativePictureToSandboxView.ets               // 视图层-图片写入沙箱场景主页面
   |---src\main\cpp\
   |   |---native_picture_to_sandbox.cpp                // native层-图片写入沙箱业务逻辑
   |---src\main\cpp\curl                                // libcurl三方库头文件
   ```

### 模块依赖
1. 本实例依赖common模块来实现[公共组件FunctionDescription](../../common/utils/src/main/ets/FunctionDescription.ets)。
2. 本实例依赖[开源库libcurl](https://github.com/curl/curl)。

### 参考资料 
[公共组件FunctionDescription](../../common/utils/src/main/ets/FunctionDescription.ets)    
[开源库libcurl](https://github.com/curl/curl)    
[libcurl编译](https://gitee.com/openharmony-sig/tpc_c_cplusplus/blob/master/thirdparty/curl/docs/hap_integrate.md)。

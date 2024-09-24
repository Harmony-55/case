# 使用FFmpeg对视频文件进行压缩

### 介绍

本示例主要介绍如何使用开源库FFmpeg对视频文件进行压缩，涉及到FFmpeg库及相关视频编码格式的编译配置。示例暂不支持H264、H265编码格式。

### 效果图预览

![](../../product/entry/src/main/resources/base/media/videocompress.gif)

**使用说明**

1. 输入分辨率压缩比。
2. 点击“开始压缩”，压缩成功后会显示压缩后的视频、压缩后的文件大小及存放位置(当前不支持对H264、H265视频编码格式的压缩)。

### 实现思路

#### 封装FFmpeg视频压缩功能

1. 编译FFmpeg开源库(需另行配置支持H264、H265)。参考链接[FFmpeg-ff4.0三方库](https://gitee.com/openharmony-sig/tpc_c_cplusplus/tree/master/thirdparty/FFmpeg-ff4.0)。

2. 将编译好FFmpeg库、openssl库放到cpp/thirdparty目录下，将FFmpeg、openssl头文件放到cpp/thirdparty/include目录下。

3. 将CMakeLists文件中 BUILD_FFMPEGCOMPROSS_SO 变量值设置为1，即set(BUILD_FFMPEGCOMPROSS_SO 1)。

  ```c++
    set(BUILD_FFMPEGCOMPROSS_SO 1)

    if(BUILD_FFMPEGCOMPROSS_SO)
      # 生成封装的ffmpeg视频压缩库ffmpegcompress.so
      add_library(ffmpegcompress SHARED ffmpegCompross.cpp)
      # 包含头文件
      target_include_directories(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/include)
      # 导入ffmpeg开源库
      target_link_libraries(ffmpegcompress PUBLIC z)
      target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/ffmpeg/${OHOS_ARCH}/lib/libavcodec.a)
      target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/ffmpeg/${OHOS_ARCH}/lib/libavfilter.a)
      target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/ffmpeg/${OHOS_ARCH}/lib/libavdevice.a)
      target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/ffmpeg/${OHOS_ARCH}/lib/libavformat.a)
      target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/ffmpeg/${OHOS_ARCH}/lib/libavutil.a)
      target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/ffmpeg/${OHOS_ARCH}/lib/libswresample.a)
      target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/ffmpeg/${OHOS_ARCH}/lib/libswscale.a)
      # 导入openssl开源库
      target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/openssl/${OHOS_ARCH}/lib/libcrypto.a)
      target_link_libraries(ffmpegcompress PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/openssl/${OHOS_ARCH}/lib/libssl.a)
      # 导入napi、ndk相关库
      target_link_libraries(ffmpegcompress PUBLIC libace_napi.z.so libhilog_ndk.z.so)
   ```

4. 实现视频压缩函数VideoCompress。具体代码可参考[ffmpegCompross.cpp的VideoCompress函数](./src/main/cpp/ffmpegCompross.cpp)。

 ```c++
    // 打开输入文件
    AVFormatContext *input_format_context = NULL;
    if (avformat_open_input(&input_format_context, input_filename, NULL, NULL) != 0) {
    ...
    
    // 检索输入文件的流信息
    if (avformat_find_stream_info(input_format_context, NULL) < 0) {
    ...

    // 打开输出文件
    AVFormatContext *output_format_context = NULL;
    if (avformat_alloc_output_context2(&output_format_context, NULL, NULL, output_filename) != 0) {
    ...
    
    // 检索视频流、音频流信息
    for (unsigned int i = 0; i < input_format_context->nb_streams; i++) {
        // 1、获取输入流
        AVStream *in_stream = input_format_context->streams[i];
        // 2、创建一个流通道
        AVStream *out_stream = avformat_new_stream(output_format_context, NULL);
        ...
        // 3、复制输入视频、音频流参数到输出视频、音频流
        AVCodecParameters *in_codecpar = in_stream->codecpar;
        int ret = avcodec_parameters_copy(out_stream->codecpar, in_codecpar);
        ...
         // 初始化输出视频流编码器上下文
        output_codec_context = avcodec_alloc_context3(output_codec);
        if (!output_codec_context) {
        ...
        
        // 设置视频输出流参数
        output_codec_context->bit_rate = input_codec_context->bit_rate;
        // TODO: 知识点： 将输入流视频参数赋给输出流视频参数，主要通过改变宽高(即分辨率)来进行压缩
        output_codec_context->width = input_codec_context->width * resolvingpower / 100;
        output_codec_context->height = input_codec_context->height * resolvingpower / 100;
        // time_base 时间基点，重要，否则视频压缩(重新编码)后，长度会不一致
        output_codec_context->time_base = av_make_q(1, ceil(video_frame_rate));
        output_codec_context->gop_size = input_codec_context->gop_size;
        output_codec_context->pix_fmt = input_codec_context->pix_fmt;
        output_codec_context->get_format = input_codec_context->get_format;
        output_codec_context->max_b_frames = input_codec_context->max_b_frames;
        ...
        
    // 写输出文件头
    if ((ret = avformat_write_header(output_format_context, NULL)) != 0) {
    ...
    
    // 循环将输入文件的视频音频帧数据写入到输出文件
    while (av_read_frame(input_format_context, &input_packet) >= 0) {
         // 处理视频帧
        index++;
        if (input_packet.stream_index == video_stream_index) {
    ...
    // 写输出文件尾
    av_write_trailer(output_format_context);
    
   ```

5. 编译videocompress模块，生成libffmpegcompress.so。

#### 实现Native侧的视频压缩接口

1. 将上一步编译好的libffmpegcompress.so放入到libs目录。

2. CMakeLists文件中 BUILD_FFMPEGCOMPROSS_SO 变量值设置为0，即 set(BUILD_FFMPEGCOMPROSS_SO 0)。

   ```c++
    set(BUILD_FFMPEGCOMPROSS_SO 0)

    if(BUILD_FFMPEGCOMPROSS_SO)
      ...
    else()
      # 生成native侧库,供ArkTS侧调用
      add_library(videocompress SHARED videocompress.cpp)
      # 导入引用的库路径
      target_link_directories(videocompress PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/../../../libs/${OHOS_ARCH}/)
      # 导入napi、ndk相关库及ffmpegcompress.so视频压缩库
      target_link_libraries(videocompress PUBLIC libace_napi.z.so libhilog_ndk.z.so librawfile.z.so libffmpegcompress.so)
   
   ```

3. 将RawFile中的视频文件写入到沙箱中作为视频压缩的输入文件，同时创建一个空的输出文件。

   ```c++
    // 打开Rawfile文件。
    RawFile *rawFile =
        OH_ResourceManager_OpenRawFile(videoCompressContext->resMgr, videoCompressContext->rawFileName.c_str());
    if (rawFile == nullptr) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "saveVideo2sandbox OpenRawFile fail!");
        // 释放资源
        OH_ResourceManager_ReleaseNativeResourceManager(videoCompressContext->resMgr);
        return;
    }
    // 获取文件大小
    long imageDataSize = OH_ResourceManager_GetRawFileSize(rawFile);
    // 申请内存
    std::unique_ptr<char[]> imageData = std::make_unique<char[]>(imageDataSize);
    // TODO：知识点：通过Rawfile的API接口读取Rawfile文件
    long rawFileOffset = OH_ResourceManager_ReadRawFile(rawFile, imageData.get(), imageDataSize);

    // 原始视频的沙箱路径
    std::string targetSandboxPath = videoCompressContext->sandboxDir + videoCompressContext->inputFileName;
    // TODO：知识点：通过std::ofstream，将读取的数据写入沙箱文件
    std::ofstream inputFile(targetSandboxPath, std::ios::binary);
    if (!inputFile) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "saveVideo2sandbox 创建沙箱输入文件失败");
        // 释放资源
        OH_ResourceManager_CloseRawFile(rawFile);
        OH_ResourceManager_ReleaseNativeResourceManager(videoCompressContext->resMgr);
        return;
    }

    // 写文件
    inputFile.write(imageData.get(), imageDataSize);
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "saveVideo2sandbox 视频写入沙箱成功，沙箱路径：%{public}s",
                 targetSandboxPath.c_str());

    // 关闭文件
    inputFile.close();
    // 创建目标压缩文件
    std::string dstVideoFileName = videoCompressContext->sandboxDir + getCurrentDateTime() + ".mp4";
    std::ofstream dstFile(dstVideoFileName, std::ios::binary);
   ```

4. 调用libffmpegcompress.so的视频压缩接口VideoCompressWrapper，对视频进行压缩。

   ```c++
    void *handler = dlopen(libVideoCompress, RTLD_LAZY);
    if (handler == nullptr) {
        // 抛出加载库失败的错误
        dlerror();
        return -1;
    }

    // 声明函数指针类型
    typedef int (*VideoCompressFunc)(const char *, const char *, int, bool);
    VideoCompressFunc videoCompressWrapper =
        reinterpret_cast<VideoCompressFunc>(dlsym(handler, "VideoCompressWrapper"));
    if (videoCompressWrapper) {
        // TODO：知识点：调用libFFmpegCompress.so的VideoCompressWrapper对视频文件进行压缩
        int result = videoCompressWrapper((char *)input_filename, output_filename, resolvingpower, bDebug);
        OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "VideoCompressWrapper finish");
        dlclose(handler);
        return result;
    } else {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "VideoCompressWrapper function is null");
        dlclose(handler);
        return -1;
    }

   ```

#### ArkTS前端调用Native侧的视频压缩接口进行视频压缩

1. 获取rawfile中原始视频的大小。

   ```typescript
    try {
      this.resMgr.getRawFd(this.rawfileVideo, (error: BusinessError, value: resourceManager.RawFileDescriptor) => {
        if (error != null) {
          console.error(`callback getRawFd failed error code: ${error.code}, message: ${error.message}.`);
        } else {
          this.videoSizeInput = (value.length / BYTE_CONVERSION).toFixed(1) + "kb";
          logger.info(TAG, "openSync inputFile ok,size:" + this.videoSizeInput);
        }
      });
    } catch (error) {
      let code = (error as BusinessError).code;
      let message = (error as BusinessError).message;
      logger.error(TAG, `callback getRawFd failed, error code: ${code}, message: ${message}.`);
    }
   ```

2. 调用native侧的compressVideoCallback接口对所选视频进行压缩。

   ```typescript
   // TODO：知识点：通过Native暴露的接口compressVideoCallback接口对所选视频进行压缩，成功则返回压缩后视频保存的沙箱路径。
    testNapi.compressVideoCallback(this.fileDir, this.resolvingpower, this.resMgr, IS_DEBUG_FFMPEG, ((result: string) => {
      this.compressStatus = CompressStatus.START;
      if (result === undefined || result === '') {
        this.videoSandBoxPath = "";
        AlertDialog.show({
          message: $r('app.string.videocompress_compress_fail'),
          alignment: DialogAlignment.Center
        });

      } else {
        this.videoSandBoxPath = fileUri.getUriFromPath(result);
        const outputFile = fs.openSync(this.videoSandBoxPath, fs.OpenMode.READ_ONLY);
        if (!outputFile) {
          logger.error(TAG, "openSync outputFile fail");
        } else {
          const stat = fs.statSync(outputFile.fd);
          this.videoSizeOutput = (stat.size / BYTE_CONVERSION).toFixed(1) + "kb";
          logger.info(TAG, "openSync outputFile ok, fd:" + outputFile.fd.toString() + " ,size:" + this.videoSizeOutput);
        }
      }
   ```

### 高性能知识点

**不涉及**

### 工程结构&模块类型

   ```
   videocompress                                // har类型
   |---libs\
   |   |---arm64-v8a\libffmpegcompress.so       // arm64-v8a类型封装好的视频压缩库
   |---src\main\ets\pages\
   |   |---VideoCompress.ets                    // 视图层-视频压缩场景主页面
   |---src\main\cpp\
   |   |---ffmpegCompross.cpp                   // 封装好的视频压缩库业务逻辑
   |   |---videocompress.cpp                    // Native层视频压缩接口
   ```

### 模块依赖

1. 本实例依赖common模块中的[日志工具类logger](../../common/utils/src/main/ets/log/Logger.ets)。
2. 本实例依赖[开源库FFmpeg](https://github.com/FFmpeg/FFmpeg/)。

### 参考资料

[开源库FFmpeg](https://github.com/FFmpeg/FFmpeg/)  
[FFmpeg-ff4.0三方库编译](https://gitee.com/openharmony-sig/tpc_c_cplusplus/tree/master/thirdparty/FFmpeg-ff4.0)   

# 视频剪辑

### 介绍

本示例主要介绍视频的剪辑、压缩、以及上传到服务器进行保存。从相册中选择一个视频保存到沙箱中，再使用FFmpeg命令对沙箱中的视频进行压缩、剪辑。最后并使用request.agent将剪辑后的视频上传到服务器进行保存。

### 效果图预览

<img src="../../product/entry/src/main/resources/base/media/video_trimmer.gif" width="300" >

**使用说明**

1. 点击加载完成的视频的背景图片，进入到视频播放界面。
2. 在视频播放界面，点击右上角的图片按钮，进入到视频分享弹窗。
3. 在视频分享弹窗点击“下载”按钮，将视频下载到相册。
4. 在首页点击右上角的“添加”按钮，从相册中选择要剪辑的视频。
5. 视频选择后，点击界面上视频首页的图片，进入到视频剪辑界面。
6. 在视频剪辑界面，选择要剪辑的时间范围后，点击“完成”按钮，进行视频剪辑。
7. 视频剪辑成功后自动返回到上一页，点击右上角的“保存”按钮，将视频保存到服务器。

### 实现步骤  

1. 下载视频。点击视频列表中某个视频，进入视频播放界面。点击播放界面右上角的图片按钮，进行视频分享界面。点击视频分享界面中的下载按钮，将视频下载到相册保存。源码参考[RequestDownload.ets](./src/main/ets/uploadanddownload/RequestDownload.ets)。

    ```typescript    
      let tasks = await request.agent.search({
        state: request.agent.State.RUNNING,
        action: request.agent.Action.DOWNLOAD,
        mode: request.agent.Mode.FOREGROUND
      });
  
      let splitUrl = url.split('//')[1].split('/');
      let context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      // 下载保存的本地路径
      let localPath = `${folder}/${splitUrl[splitUrl.length-1]}`;
      logger.info(TAG, 'downloadFile, localPath:' + localPath);
      let downloadConfig: request.agent.Config = {
        action: request.agent.Action.DOWNLOAD,
        url: url,
        method: 'GET',
        title: 'download',
        mode: request.agent.Mode.BACKGROUND,
        retry: true,
        network: request.agent.Network.ANY,
        saveas: `./${localPath}`,
        overwrite: true
      }
  
      try {
        this.downloadTask = await request.agent.create(context, downloadConfig);
        // 监听下载进度
        this.downloadTask.on('progress', this.progressCallback = (progress: request.agent.Progress) => {
          logger.info(TAG, `progress = ${progress.processed} ,state =  ${progress.state}`);
          let processed = Number(progress.processed.toString()).valueOf();
          let size = progress.sizes[0];
          let process: number = Math.floor(processed / size * CommonConstants.PROGRESS_MAX);
          if (process < CommonConstants.PROGRESS_MAX) {
            callback(process, false, '');
          }
        })
        // 监听下载完成
        this.downloadTask.on('completed', this.completedCallback = (progress: request.agent.Progress) => {
          logger.info(TAG, `download complete, file= ${url}, progress = ${progress.processed}, localPath=${localPath}`);
          callback(CommonConstants.PROGRESS_MAX, true, localPath);
          this.deleteTask();
        })
   
        await this.downloadTask.start();
      } catch (error) {
        const err: BusinessError = error as BusinessError;
        logger.error(TAG, `task  err, Code is ${err.code}, message is ${err.message}`);
        callback(CommonConstants.PROGRESS_MAX, false, '');
      }
    }
    
    ```    
  
    ```typescript
    let phAccessHelper = photoAccessHelper.getPhotoAccessHelper(this.context);
    try {
      let photoCreationConfigs: Array<photoAccessHelper.PhotoCreationConfig> = [
        {
          title: 'videoDoanload',
          fileNameExtension: 'mp4',
          photoType: photoAccessHelper.PhotoType.VIDEO,
          subtype: photoAccessHelper.PhotoSubtype.DEFAULT,
        }
      ];
      // TODO: 知识点: 拉起授予权限的弹窗，获取将视频保存到图库的权限
      let desFileUris: Array<string> = await phAccessHelper.showAssetsCreationDialog(srcFileUris, photoCreationConfigs);
      logger.info(TAG, 'saveVideo des is：' + desFileUris[0]);
      // 转换为uri
      let uri: string = fileUri.getUriFromPath(srcFileUris[0]);
      // 打开沙箱路径下视频
      const file: fs.File = fs.openSync(uri, fs.OpenMode.READ_WRITE);
      // 将沙箱视频内容写入buffer
      const videoSize: number = fs.statSync(file.fd).size;
      let arrayBuffer: ArrayBuffer = new ArrayBuffer(videoSize);
      let readLength: number = fs.readSync(file.fd, arrayBuffer);
      let videoBuffer: ArrayBuffer = buffer.from(arrayBuffer, 0, readLength).buffer;
      try {
        // 打开图库视频保存的路径
        let fileInAlbum = fs.openSync(desFileUris[0], fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
        // 写入图库
        await fs.write(fileInAlbum.fd, videoBuffer);
        // 关闭文件
        await fs.close(file.fd);
        await fs.close(fileInAlbum.fd);
        logger.info(TAG, 'saveVideo success');
        // 视频保存成功后，删掉沙箱路径下视频
        fs.unlinkSync(srcFileUris[0]);
        promptAction.showToast({
          message: $r("app.string.video_trimmer_save_success"),
          duration: DURATION
        });
        this.controller.close();
      } catch (error) {
        logger.error(TAG, `saveVideo failed, code is: ${error.code}, message is: ${error.message}`);
      }
    } catch (err) {
      logger.error(TAG, `showAssetsCreationDialog failed, errCode is: ${err.code}, message is: ${err.message}`);
    }
      ```   

2. 选择相册中的视频并存入沙箱。源码参考[VideoTrimmer.ets](./src/main/ets/pages/VideoTrimmer.ets)。

      ```typescript    
       /**
       * 将图库中的视频保存到沙箱中
       */
      async saveFileToSandbox(filePathString: string): Promise<void> {
        this.localSelectVideoUrl[0] = filePathString;
        try {
          // 打开图库中视频的文件
          let resFile = fs.openSync(filePathString, fs.OpenMode.READ_ONLY);
        
          const dateStr = (new Date().getTime()).toString()
          let newPath = getContext().cacheDir + "/" + `${dateStr + resFile.name}`;
          // 将图库中的视频保存到沙箱中
          fs.copyFileSync(resFile.fd, newPath);
          // 新的路径
          this.localSelectVideoUrl[0] = newPath;
          logger.info(TAG,
          `selectPhotoFromAlbum, VideoUpload url:${this.localSelectVideoUrl[0].toString()}`);
          if (this.localSelectVideoUrl[0] !== undefined && this.localSelectVideoUrl[0] !== '') {
            // 进入到视频剪辑页面
            DynamicsRouter.pushUri("videotrimmer/VideoUpload", this.localSelectVideoUrl[0]);
          }
        } catch (err) {
          logger.error(TAG, `selectPhotoFromAlbum.select failed :, error code: ${err.code}, message: ${err.message}.`);
        }
      }
      
      /**
       * 拉起图库选择视频
       */
      async selectVideoFromAlbum(): Promise<void> {
        // 创建图库选项实例
        const photoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
        // 设置选择的媒体文件类型
        photoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.VIDEO_TYPE;
        // 设置选择媒体文件的最大数目
        photoSelectOptions.maxSelectNumber = 1;
        // 创建图库选择器实例
        const photoViewPicker = new photoAccessHelper.PhotoViewPicker();
        // 调用photoViewPicker.select()接口拉起图库界面进行图片选择，图片选择成功后，返回photoSelectResult结果集。
        photoViewPicker.select(photoSelectOptions).then((photoSelectResult) => {
          if (photoSelectResult !== null && photoSelectResult !== undefined) {
            // 将相册图片保存到沙箱中
            this.saveFileToSandbox(photoSelectResult.photoUris[0]);
          }
        }).catch((err: BusinessError) => {
        logger.error(TAG,
          `selectPhotoFromAlbum PhotoViewPicker.select failed :, error code: ${err.code}, message: ${err.message}.`);
        })
      }
      ```

3. 选择要截取的时间范围，源码参考[RangeSeekBarView.ets](./src/main/ets/videotrimmer/RangeSeekBarView.ets)。

    ```typescript
    .onActionUpdate((event?: GestureEvent) => {
      let touchXNew: number = this.clearUndefined(event?.offsetX);
      let deltax: number = touchXNew - this.touchXOld;
      // 左边滑块移动
      if (this.touchStatus == this.touch_left_thumb) {
        this.leftThumbUpdate(deltax);
      } else if (this.touchStatus == this.touch_right_thumb) {
        // 右边滑块移动
        this.rightThumbUpdate(deltax);
      } else if (this.touchStatus == this.touch_hor_scroll) {
        this.scrollUpdate(deltax);
      }
      this.touchDeltaX = deltax;
      this.touchXOld = this.clearUndefined(event?.offsetX);
    })
    .onActionEnd((event?: GestureEvent) => {
      this.touchStatus = this.touch_hor_scroll;
      this.onRangeStopScrollChanged();
    })
    ```

4. 根据压缩参数，生成压缩命令，源码参考[VideoTrimmerView.ets](./src/main/ets/videotrimmer/VideoTrimmerView.ets)。

    ```typescript
    // TODO: 知识点: 如果要压缩分辨率，则加载第一张图时，获取视频的压缩分辨率相关参数信息
    if (this.videoTrimmerOption!.scaleNum! > 0 && this.videoTrimmerOption!.scaleNum !== CommonConstants.SCALE_NUM &&
      this.imageWidth === 0) {
      // 读取图片信息
      const imageInfo: image.ImageInfo = await imageSource!.getImageInfo();
      this.imageWidth = imageInfo.size.width;
      this.imageHeight = imageInfo.size.height;
      this.scaleCmd =
        'scale=' + ((this.imageWidth / CommonConstants.SCALE_NUM) * this.videoTrimmerOption!.scaleNum!).toString() + ':' +
        ((this.imageHeight / CommonConstants.SCALE_NUM) * this.videoTrimmerOption!.scaleNum!).toString()
      logger.info(TAG,
        'init imageSize width = ' + this.imageWidth.toString() + ' height =' + this.imageHeight.toString() +
          ', scaleNum = ' + this.videoTrimmerOption!.scaleNum?.toString());
    }
    ```

5. 点击完成按钮，对视频进行压缩和剪辑。源码参考[VideoTrimmerView.ets](./src/main/ets/videotrimmer/VideoTrimmerView.ets)。

    ```typescript
      // TODO: 知识点: 视频剪辑。  scaleCmd为视频压缩命令
    videoClip(sTime: string, eTime: string, srcFilePath: string, outFilePath: string, scaleCmd: string,
    callback: ICallBack) {
      let ffmpegCmd: string = '';
      if (scaleCmd !== '') {
        ffmpegCmd =
          'ffmpeg -y -i ' + srcFilePath + ' -vf ' + scaleCmd + ' -c:v mpeg4 -c:a aac -ss ' + sTime + ' -to ' + eTime +
            ' ' + outFilePath;
      } else {
        ffmpegCmd = 'ffmpeg -y -i ' + srcFilePath + ' -c:v mpeg4 -c:a aac -ss ' + sTime + ' -to ' + eTime +
          ' ' + outFilePath;
      }
      logger.info(TAG, 'videoClip cmd: ' + ffmpegCmd);
      MP4Parser.ffmpegCmd(ffmpegCmd, callback);
    }
    ```

6. 参照[environment](./environment/README.md)配置服务器地址,视频剪辑完成后点击“保存”，上传到服务器时需要该服务器地址。

7. 剪辑成功自动返回上传界面，点击右上角的保存按钮，将剪辑过后的视频上传到服务器。源码参考[VideoUpload.ets](./src/main/ets/uploadanddownload/VideoUpload.ets)。
  
    ```typescript
    let tasks = await request.agent.search({
      state: request.agent.State.RUNNING,
      action: request.agent.Action.UPLOAD,
      mode: request.agent.Mode.FOREGROUND
    });
  
    let context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    this.config.data = await this.getFilesAndData(context.cacheDir, fileUris);
    
    this.config.url = await urlUtils.getUrl(context);
    this.config.mode = request.agent.Mode.FOREGROUND;
    try {
      this.uploadTask = await request.agent.create(context, this.config);
      this.uploadTask.on('progress', this.progressCallback = (progress: request.agent.Progress) => {
        let processed = Number(progress.processed.toString()).valueOf();
        let size = progress.sizes[0];
        let process: number = Math.floor(processed / size * CommonConstants.PROGRESS_MAX);
        if (process < CommonConstants.PROGRESS_MAX) {
          callback(process, false);
        }
      });
      this.uploadTask.on('completed', this.completedCallback = (progress: request.agent.Progress) => {
        logger.info(TAG, `complete,  progress = ${progress.processed}, state= ${progress.state}`);
        callback(CommonConstants.PROGRESS_MAX, true);
        this.deleteTask();
      });
      this.uploadTask.on('failed', this.failedCallback = async (progress: request.agent.Progress) => {
        if (this.uploadTask) {
          let taskInfo = await request.agent.touch(this.uploadTask.tid, UPLOAD_TOKEN);
          logger.error(TAG, `fail,  resean = ${taskInfo.reason}, faults = ${JSON.stringify(taskInfo.faults)}`);
        }
        this.deleteTask();
        callback(CommonConstants.PROGRESS_MAX, false);
      });
      await this.uploadTask.start();
    } catch (err) {
      logger.error(TAG, `task  err, err  = ${JSON.stringify(err)}`);
      callback(CommonConstants.PROGRESS_MAX, false);
    }
    ```

### 高性能知识点

本示例使用了[LazyForEach](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-rendering-control-lazyforeach-V5) 进行数据懒加载优化，以降低内存占用和渲染开销。

### 工程结构&模块类型

   ```   
videotrimmer                                 // har类型
|---constants                                // 常量
|   |---Constants.ets                        // 通用常量
|   |---DoanloadConstants.ets                // 下载常量
|---customcomponents                         // 自定义组件
|   |---CustomLoadingProgressDlg.ets         // 加载进度
|   |---CustomSetServerDlg.ets               // 设置上传下载服务器
|   |---CustomShareDlg.ets                   // 视频分享
|   |---CustomTabBar.ets                     // 首页底部自定义组件
|   |---CustomTabBar.ets                     // 首页底部自定义组件
|---model 
|   |---ShareInfo.ets                        // 分享信息数据
|   |---TabBarModel.ets                      // Tab组件信息  
|   |---WorkListDataSource.ets               // IDataSource处理数据监听的基本实现 
|   |---WorkItemModel.ets                    // 单条视频信息模型  
|---pages
|   |---VideoDetail.ets                      // 视图层-视频播放界面
|   |---VideoTrimmerHomePage.ets             // 视图层-应用主页面
|   |---VideoUpload.ets                      // 视图层-视频保存上传界面
|---uploadanddownload                        // 上传下载
|   |---RequestDownload.ets                  // 下载类
|   |---VideoUpload.ets                      // 上传类
|---utils                                    // 通用工具
|   |---FileUtil.ets                         // 文件处理
|   |---Logger.ets                           // 日志
|   |---TimeUtils.ets                        // 时间处理
|   |---UrlUtils.ets                         // 服务器地址处理
|---videoplaycomponents                      // 视频播放组件
|   |---VideoPlayController.ets              // 视频控制器
|   |---VideoPlayListener.ets                // 视频播放侦听回调
|   |---XComponentVideo.ets                  // 视频播放组件
|---videotrimmer                             // 视频裁剪组件
|   |---RangeSeekBarView.ets                 // 视频剪辑时间长度选择组件
|   |---RangSeekBarListener.ets              // 视频剪辑长度侦听接口
|   |---RangSeekBarOption.ets                // 视频剪辑长度选项
|   |---VideoLoadFramesListener.ets          // 视频帧加载回调接口
|   |---VideoThumbListView.ets               // 视频帧图片列表预览组件
|   |---VideoThumbOption.ets                 // 视频帧图片选项
|   |---VideoTrimListener.ets                // 视频剪辑回调接口
|   |---VideoTrimmerOption.ets               // 视频剪辑选项
|   |---VideoTrimmerView.ets                 // 视频裁剪组件
   ```

### 模块依赖

  依赖[动态路由模块](../../common/routermodule/src/main/ets/router/DynamicsRouter.ets)来实现页面的动态加载。   

  依赖[mp4parser](https://ohpm.openharmony.cn/#/cn/detail/@ohos%2Fmp4parser)来使用FFmpeg命令。  

### 参考资料  

  [video_trimmer](https://ohpm.openharmony.cn/#/cn/detail/@ohos%2Fvideotrimmer)源码      
  [XComponent](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-basic-components-xcomponent-V5)   
  [mp4parser](https://ohpm.openharmony.cn/#/cn/detail/@ohos%2Fmp4parser)   
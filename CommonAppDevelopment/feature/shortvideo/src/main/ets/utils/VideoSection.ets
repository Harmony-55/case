import { VideoBuilder } from '../model/DataModel';
import { logger } from './Logger';
import { GlobalStateDialogManager } from '@ohos/base/Index';
import { Constants } from '../constant/Contants';

const TAG: string = 'VideoSection';

@Component
export struct VideoSection {
  // -------------------对外暴露变量-----------------------
  // 短视频数据
  @Prop videoData: VideoBuilder;
  // 是否在切换视频
  @Link changeVideo: boolean;
  // 默认上次播放视频下标
  defaultIndex: number = 0;
  // 视频下标
  videoItemIndex: number = 0;
  // 当前视频下标
  @Prop @Watch('playVideo') currentVideoIndex: number = -1;
  // 播放按钮视图
  @BuilderParam playButtonView: () => void;
  // --------------------私有属性----------------------------
  // 视频播放状态
  @State playBoo: boolean = true;
  // 视频控制器
  controller: VideoController = new VideoController();
  // 初始化控制评论半模态弹窗显示
  @StorageProp('isShowGlobalStateDialog') isShowGlobalStateDialog: boolean = false; // 是否展示全局弹窗

  // 播放短视频
  playVideo() {
    if (this.currentVideoIndex === this.videoItemIndex) {
      this.controller.start();
    }
  }

  build() {
    Stack() {
      Video({
        // 使用Video组件实现播放视频并控制其播放状态
        src: this.videoData.data.video,
        controller: this.controller,
        previewUri: this.videoData.data.previewUri
      })
        .width($r('app.string.shortvideo_hundred_percent'))
        .height($r('app.string.shortvideo_hundred_percent'))
        .animation({ duration: Constants.NUMBER_200 })
        .objectFit(ImageFit.Contain) // 保持宽高比进行缩小或者放大，使得图片完全显示在显示边界内
        .loop(true)
        .autoPlay(false)
        .controls(false) // 控制视频播放的控制栏是否显示
        .onPrepared((e) => { // 准备事件回调
          this.videoData.data.duration = e.duration;
          if (this.currentVideoIndex === this.defaultIndex && !this.changeVideo) {
            this.controller.start();
          }
        })
        .onStart(() => {
          logger.info(TAG,`onStart`);
          if (this.changeVideo) {
            this.changeVideo = !this.changeVideo;
          }
        })
        .onPause(() => {
           logger.info(TAG,`onPause start`);
        })
        .onUpdate((e) => {
          logger.info(TAG, `onUpdate start`);
        })
        .onFinish(() => {
          logger.info(TAG, `onFinish start`);
          this.controller.reset();
        })
        .onError(() => {
          logger.error(TAG, `onError start`);
        })
        .onClick(() => {
          if (this.isShowGlobalStateDialog) {
            GlobalStateDialogManager.operateGlobalStateDialog({ isShowGlobalStateDialog: false });
            return;
          }
          this.playBoo = false;
          this.controller.pause();
        }) // 组件可见区域变化事件
      if (!this.playBoo && !this.changeVideo) {
        Column() {
          this.playButtonView()
        }
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .width($r('app.string.shortvideo_hundred_percent'))
        .height($r('app.string.shortvideo_hundred_percent'))
        .onClick(() => {
          this.playBoo = true;
          this.controller.start();
        })
      }
    }.width($r('app.string.shortvideo_hundred_percent'))
    .height(this.isShowGlobalStateDialog ? $r('app.string.shortvideo_fifty_percent') :
    $r('app.string.shortvideo_hundred_percent'))
  }
}
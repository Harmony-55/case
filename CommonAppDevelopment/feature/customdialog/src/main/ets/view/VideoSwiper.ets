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

import curves from '@ohos.curves';
import { promptAction } from '@kit.ArkUI';
import { GlobalStateDialogManagerOfModule } from '../components/GlobalStateDialog';
import { logger } from '../common/Logger';
import { BasicDataSource } from '../model/BasicDataSource';
import { CommentDataSource, VideoData } from '../model/DataModel';
import { Constants } from '../common/Constants';
import { MediaDes, Side } from './Side';
import { DynamicsRouter } from '@ohos/dynamicsrouter';

const TAG = Constants.VIDEO_PAGE_TAG;
// 视频下标
let videoIndex: number = 0;

/**
 * 功能描述：
 * 1. 视频划动组件，UI展示视频播放、右侧红包及侧边栏信息、底部信息栏
 * 2. 通过点击不同组件展示不同子窗
 *
 * 推荐场景：
 * 1. 不同类型子窗口按需使用
 *
 * 核心组件：
 * 1. Dialog 自定义弹窗封装弹窗组件，实现点击后弹出登录提示
 * 2. SubWindowApi 子窗口方式弹窗，实现详见RedEnvelopeSubWindow组件
 * 3. GlobalStateDialogManager 全局状态保留能力弹窗，实现点击展示评论，全局状态保留能力弹窗展示时，视频播放组件height为原布局的一半
 * 4. NavDialogComment NavDestinationDialog方式弹窗，实现点击展示评论，与主界面内容联动过渡动画
 *
 * 实现步骤：
 * 1. 自定义弹窗封装弹窗组件使用，源码参考：Side.ets：
 * (1) 自定义弹窗封装组件显隐控制
 * @example
 * @State visible: boolean = false;
 *
 * (2) 通过点击事件触发更改显隐控制
 * @example
 * onClick(() => {
 *  this.visible = !this.visible;
 * })
 *
 * (3) 开启自定义弹窗封装组件
 * @example
 * Dialog({
 *  visible: $visible
 * })
 *
 * 2. 子窗口方式弹窗使用，源码参考：Side.ets：
 * (1) 获取windowStage并初始化SubWindowApi对象
 * @example
 * @StorageLink('windowStage') windowStage: window.WindowStage | undefined = AppStorage.get('windowStage');
 * private SubWindowApi: api.SubWindowApi | null = null;
 *
 * (2) 通过点击事件触发
 * @example
 * onClick(() => {
 *  if (this.windowStage) {
 *   this.SubWindowApi = new api.SubWindowApi();
 *  }
 *   showApiSubWindow(this.SubWindowApi, this.windowStage);
 * })
 *
 * (3) 如需初始页面弹出可将事件回调代码填在aboutToAppear
 *
 * 3. 全局状态保留能力弹窗使用，源码参考：Side.ets：
 * (1) 首先在页面首页初始化并设置布局，参考MainPage.ets
 * @example
 * GlobalStateDialogManagerOfModule.getGlobalStateDialogNodeControllerOfModule().setUIContext(this.getUIContext());
 * @example
 * GlobalStateDialogOfModule()
 *
 * (2) 准备数据(示例中为评论数据)
 * @example
 * @Builder
 * function commentBuilder(commentData: CommentDataSource): void {
 *  CommentComponent({ commentData: commentData })
 * }
 *
 * (3) 控制全局弹窗的显隐及内容布局并填充内容
 * @example
 * GlobalStateDialogManagerOfModule.operateGlobalStateDialog({
 *  wrapBuilder: wrapBuilder(commentBuilder),
 *  params: this.commentData
 * });
 *
 * (4) 开启弹窗
 * @example
 * GlobalStateDialogManagerOfModule.operateGlobalStateDialog({ isShowGlobalStateDialogOfModule: true });
 *
 * 4. NavDestinationDialog方式弹窗使用，源码参考VideoSwiper.ets：
 * (1) NavDialogComment组件配置路由，组件使用NavDestination组件作为评论区子页面的根容器（需实现想要跳转弹窗的组件）
 * @example
 * @AppRouter({ name: "customdialog/NavDialogComment" })
 * @Component
 * export struct NavDialogComment{
 * ...
 * }
 * @example
 * // 配置全局pageMap：../product/entry/src/main/ets/pages/EntryView.ets
 * pageMap(name: string, param: ESObject) {
 *  ...
 *  } else if (this.customdialog === name) {
 *  // customdialog需要设置成dialog
 *  NavDestination() {
 *    // 根据模块名，获取WrappedBuilder对象，通过builder接口创建页面
 *    DynamicsRouter.getBuilder(name).builder(param);
 *  }
 *   // 需要背景透明，设置为DIALOG
 *  .mode(NavDestinationMode.DIALOG)
 *  ...
 * }
 *
 * (2) 主页面使用点击评论button时回调：跟手动画及动态路由
 * @example
 * this.hotspotBar(() => {
 *  animateTo({ duration: Constants.COMMENT_DIALOG_TRANS_DURATION, curve: Curve.Ease }, () => {
 *    this.ndDialogHeight = this.ndPageHeight * Constants.COMMENT_DIALOG_SCALE;
 *  })
 *  DynamicsRouter.pushUri("customdialog/NavDialogComment");
 *  })
 *
 * @example
 * @Builder
 * hotspotBar(callback: () => void) {
 *  ...
 *  //
 *  .onClick(callback) // 开启navDialog
 *  ...
 * }
 *
 * (3) 关联主页面和弹窗页面的尺寸关联，通过@LocalStorageLink装饰器配置的状态变量实现联动，并添加相应的手势
 * @example
 * @LocalStorageLink('ndDialogHeight') ndDialogHeight: number = 0;
 * @LocalStorageLink('ndPageHeight') ndPageHeight: number = 0;
 */
@Component
export struct VideoSwiper {
  private swiperController: SwiperController = new SwiperController();
  @State playBoo: boolean = true; // 是否为播放状态
  @State changeVideo: boolean = false; // 是否在切换视频
  @State index: number = 0; // 当前视频下标
  @StorageProp('isShowGlobalStateDialogOfModule') isShowGlobalStateDialogOfModule: boolean = false; // 是否展示全局弹窗
  private data: VideoNew = new VideoNew(); // 视频数据源

  // TODO: 知识点：使用NavDialog弹窗
  @LocalStorageLink('ndDialogHeight') ndDialogHeight: number = 0; // NavDestinationDialog子窗口评论高度
  @LocalStorageLink('ndPageHeight') ndPageHeight: number = 0; // NavDestinationDialog子窗口高度
  @StorageProp('screenHeight') screenHeight: number = 0; // 屏幕高度
  @StorageProp('statusHeight') statusHeight: number = 0; // 底部状态栏高度
  @StorageProp('bottomHeight') bottomHeight: number = 0; // 底部高度

  videoData: Array<VideoData> = [
    {
      video: $r("app.media.shortvideo_short_video1"),
      name: '@北大是只猫',
      description: '欢迎来到霍格莫德村',
      time: '2024-1-3 14:52',
      controller: new VideoController(),
      auto: true,
      duration: 0,
      head: $r("app.media.shortvideo_photo33"),
      likeCount: '1234',
      commentCount: '2234',
      favoriteCount: '3234',
      shareCount: '4234',
      hotspot: '猫长藓要多晒太阳',
      play: false,
      index: 0,
      commentDataSource: new CommentDataSource()
    },
    {
      video: $r("app.media.shortvideo_short_video2"),
      name: '@谭 雪',
      description: '#栈桥',
      time: '2024-1-2 10:52',
      controller: new VideoController(),
      auto: true,
      duration: 0,
      head: $r("app.media.shortvideo_photo35"),
      likeCount: '7890',
      commentCount: '8890',
      favoriteCount: '9990',
      shareCount: '9991',
      hotspot: '栈桥海鸥',
      play: false,
      index: 1,
      commentDataSource: new CommentDataSource()
     }
  ]

  // 页面展示的时候，视频开始播放
  onPageShow() {
    this.data.getData(this.index).controller.start();
  }

  // 页面隐藏时，视频停止播放
  aboutToDisappear() {
    if (this.isShowGlobalStateDialogOfModule) {
      GlobalStateDialogManagerOfModule.operateGlobalStateDialog({ isShowGlobalStateDialogOfModule: false });
    }
    this.data.getData(this.index).controller.pause();
  }

  // 视频数据初始化
  videoInfoInit() {
    if (videoIndex) {
      this.index = videoIndex;
    }

    for (let i = 0; i < this.videoData.length; i++) {
      // 模拟评论数据,真实场景需要请求后台获取评论数据
      for (let j = 0; j < 100; j++) {
        this.videoData[i].commentDataSource.pushData({
          id: j + "",
          avatar: this.videoData[i].head,
          name: "精灵球收七龙珠" + j,
          commentContent: "此评论弹窗使用全局状态保留能力弹窗实现" + j,
          timeAgo: j + "小时前",
          address: "广州",
          likeCount: j + ""
        });
      }
      this.data.pushData(this.videoData[i]);
    }
  }

  // 计算窗口高度
  calWindowHeight() {
    // TODO: 知识点：使用NavDialog弹窗，窗口高度跟随热点评论弹窗
    this.ndPageHeight = px2vp(this.screenHeight - this.statusHeight - this.bottomHeight) - Constants.BOTTOM_STATUS_HEIGHT;
    logger.debug(TAG, `window's height: ${this.ndPageHeight}vp`);
  }

  // 视频数据初始化并计算窗口高度
  aboutToAppear() {
    this.videoInfoInit();
    this.calWindowHeight();
  }

  build() {
    Column() {
      Swiper(this.swiperController) { // 使用Swiper组件实现滑动轮播显示的能力
        /*
         *TODO 性能知识点：列表中数据较多且不确定的情况下，使用LazyForEach进行数据循环渲染。
         *当组件滑出可视区域外时，框架会进行组件销毁回收以降低内存占用。
         *文档参考链接：https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V2/arkts-rendering-control-lazyforeach-0000001524417213-V2
         */
        LazyForEach(this.data, (item: VideoData, index: number) => {
          Stack({ alignContent: Alignment.Center }) { // 点击屏幕时，显示暂停图标
            Stack({ alignContent: Alignment.BottomStart }) { // 展示视频信息
              Stack({ alignContent: Alignment.TopEnd }) { // 视频播放组件
                Video({
                  // 使用Video组件实现播放视频并控制其播放状态
                  src: item.video,
                  controller: item.controller
                })
                  .width($r('app.string.custom_dialog_shortvideo_hundred_percent'))
                  .height(this.isShowGlobalStateDialogOfModule ? $r('app.string.custom_dialog_shortvideo_fifty_percent') :
                  $r('app.string.custom_dialog_shortvideo_hundred_percent'))
                  .animation({ duration: Constants.NUMBER_200 })
                  .objectFit(ImageFit.Contain)// 保持宽高比进行缩小或者放大，使得图片完全显示在显示边界内
                  .loop(true)
                  .autoPlay(item.auto)
                  .controls(false) // 控制视频播放的控制栏是否显示
                  .onPrepared((e) => { // 准备事件回调
                    item.duration = e.duration;
                    logger.info(TAG, 'onPrepared index=' + item.index.toString() + ', isplay=' + item.play.toString() +
                      ', SwiperIndex=' + videoIndex.toString() + ', duration=' + e.duration.toString());
                  })
                  .onStart(() => {
                    logger.info(TAG, 'onStart index=' + item.index.toString() + ', isplay=' + item.play.toString() +
                      ', SwiperIndex = ' + videoIndex.toString());
                    item.play = true;
                    if (this.changeVideo) {
                      this.changeVideo = !this.changeVideo;
                    }
                    this.playBoo = this.data.getData(this.index).play;
                  })
                  .onPause(() => {
                    logger.info(TAG, 'onPause index=' + item.index.toString() + ', isplay=' + item.play.toString() +
                      ', SwiperIndex = ' + videoIndex.toString());
                    item.play = false;
                    this.playBoo = this.data.getData(this.index).play;
                  })
                  .onUpdate((e) => {
                    if (e !== undefined) {
                      const isPlayFinish: boolean = ((e.time === item.duration) ? true : false);
                      if (isPlayFinish) {
                        logger.debug(TAG,
                          'onUpdate index=' + item.index.toString() + ', isplay=' + item.play.toString() +
                            ', SwiperIndex=' + videoIndex.toString() + ' duration=' + e.time.toString());
                      }
                    }
                  })
                  .onFinish(() => {
                    logger.info(TAG, 'onFinish index=' + item.index.toString() + ', isplay=' + item.play.toString() +
                      ', SwiperIndex=' + videoIndex.toString());
                  })
                  .onError(() => {
                    logger.error(TAG, 'onError, index=' + item.index.toString() + ', isplay=' + item.play.toString() +
                      ', SwiperIndex=' + videoIndex.toString());
                  })
                  .onClick(() => {
                    if (this.isShowGlobalStateDialogOfModule) {
                      GlobalStateDialogManagerOfModule.operateGlobalStateDialog({ isShowGlobalStateDialogOfModule: false });
                      return;
                    }
                    if (item.play) {
                      item.controller.pause();
                    } else {
                      item.controller.start();
                    }
                  })// 组件可见区域变化事件
                  .onVisibleAreaChange([0.0, 1.0], (isVisisble: boolean, currentRatio: number) => {
                    // 通过设置ratios为[0.0, 1.0]，实现当组件完全显示或完全消失在屏幕中时触发回调
                    logger.info(TAG,
                      'onVisibleAreaChange index=' + item.index.toString() + ', isplay=' + item.play.toString() +
                        ', SwiperIndex=' + videoIndex.toString() + ', visble=' + isVisisble.toString());
                    if (isVisisble && currentRatio >= 1.0 && item.index === videoIndex) {
                      item.controller.start();
                    }
                  })
                // 展示视频播放界面右侧用户头像、视频评论数量、收藏数量、分享数量等信息
                Side({
                  head: item.head,
                  likeCount: item.likeCount,
                  commentCount: item.commentCount,
                  favoriteCount: item.favoriteCount,
                  shareCount: item.shareCount,
                  index: item.index,
                  commentData: item.commentDataSource,
                })
              }.width('100%').height('100%').padding($r("app.integer.custom_dialog_shortvideo_stack_padding"))

              // 展示视频播放界面左下角作者名字、作品描述等相关信息
              MediaDes({
                name: item.name,
                description: item.description,
                hotspot: item.hotspot,
                time: item.time
              })
                .margin({ bottom: $r("app.integer.custom_dialog_shortvideo_video_des_margin_bottom") })
              Row() {
                Row() {
                  Image($r("app.media.shortvideo_ic_public_upgrade_filled"))
                    .height($r("app.integer.custom_dialog_shortvideo_upgrade_icon_size"))
                    .width($r("app.integer.custom_dialog_shortvideo_upgrade_icon_size"))
                  Text($r("app.string.custom_dialog_shortvideo_upgrade_hot"))
                    .fontSize($r("app.integer.custom_dialog_shortvideo_upgrade_text_font_size"))
                    .fontColor($r("app.color.custom_dialog_shortvideo_up_color"))
                  Text(' · ' + item.hotspot)
                    .fontSize($r("app.integer.custom_dialog_shortvideo_mus_font_size"))
                    .maxLines(1)
                    .width(item.hotspot.length * 12)
                    .fontColor(Color.White)
                    .height($r("app.integer.custom_dialog_shortvideo_mus_height"))
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .layoutWeight(1)
                }
                .width('66%')

                // TODO: 知识点：使用NavDialog弹窗
                this.hotspotBar(() => {
                  animateTo({ duration: Constants.COMMENT_DIALOG_TRANS_DURATION, curve: Curve.Ease }, () => {
                    this.ndDialogHeight = this.ndPageHeight * Constants.COMMENT_DIALOG_SCALE;
                  })
                  DynamicsRouter.pushUri("customdialog/NavDialogComment") // TODO: 新路由没有push方法
                  logger.info(TAG, `open dialog`);
                })
              }
              .width('100%')
              .height($r("app.integer.custom_dialog_shortvideo_upgrade_height"))
              .backgroundColor(Color.Gray)
              .opacity($r("app.float.custom_dialog_shortvideo_fabulous_opacity"))
              .padding({
                left: $r("app.integer.custom_dialog_shortvideo_upgrade_padding"),
                right: $r("app.integer.custom_dialog_shortvideo_upgrade_padding")
              })
              .justifyContent(FlexAlign.Start)
              .onClick(() => {
                // 调用Toast显示提示：此样式仅为案例演示
                promptAction.showToast({ message: $r("app.string.custom_dialog_shortvideo_demo_toast_tips") });
              })

            }.width('100%').height('100%').padding({ bottom: $r("app.integer.custom_dialog_graphview_bottom_padding") })

            if (!this.playBoo && !this.changeVideo) {
              Image($r("app.media.shortvideo_pau"))
                .height($r("app.integer.custom_dialog_shortvideo_play_icon_size"))
                .width($r("app.integer.custom_dialog_shortvideo_play_icon_size"))
                .onClick(() => {
                  item.controller.start();
                  item.play = true;
                  this.playBoo = true;
                })
            }
          }.width('100%').height('100%').padding($r("app.integer.custom_dialog_shortvideo_stack_padding"))
        }, (item: VideoData) => JSON.stringify(item))
      }
      .index(videoIndex) // 设置当前在容器中显示的子组件的索引值
      .displayCount(1)
      .width('100%')
      .height('100%')
      .autoPlay(false)
      .indicator(false)
      .loop(true)
      .duration(200) // 子组件切换的动画时长
      .cachedCount(0)
      .vertical(true)
      .itemSpace(0)
      /**
       * 弹性曲线产生自然的弹簧效果，四个参数分别对应附着在弹簧上的对象的初始速度、附着在弹簧上的对象的质量、单位形变量所需弹力的大小、
       * 弹簧在振动过程中的减震力，使得弹簧振幅逐渐减小直至停止在平衡位置
       */
      .curve(curves.interpolatingSpring(-1, 1, 328, 34))
      .onAnimationStart((index: number, targetIndex: number, extraInfo: SwiperAnimationEvent) => {
        logger.info(TAG,
          'onAnimationStart old index=' + index.toString() + ', isplay=' + this.data.getData(index).play.toString() +
            ', new index=' + targetIndex.toString());
        // 跳转之前停止当前视频
        this.data.getData(index).controller.pause();
        this.changeVideo = true;
      })
      .onChange(async (index) => {
        this.index = index;
        // 跳转成功之后播放当前视频
        this.data.getData(this.index).controller.start();
        this.playBoo = true;
        videoIndex = index;
        logger.info(TAG,
          'onChange New index=' + this.index.toString() + ', isplay=' + this.data.getData(this.index).play.toString() +
            ', SwiperIndex=' + videoIndex.toString());
      })
    }
    .width('100%')
    // TODO: 知识点：使用NavDialog弹窗
    .height(this.ndPageHeight - this.ndDialogHeight) // 跟随navDialog动作
  }

  // 上升热点跳转栏
  @Builder
  hotspotBar(callback: () => void) {
      // 上升热点
      Row() {
        Divider()
          .vertical(true)
          .color(Color.White)
          .strokeWidth(1)
          .height($r("app.integer.custom_dialog_shortvideo_upgrade_text_font_size"))
          .margin({
            left: $r("app.integer.custom_dialog_shortvideo_upgrade_margin"),
            right: $r("app.integer.custom_dialog_shortvideo_upgrade_margin")
          })
        Text($r("app.string.custom_dialog_shortvideo_online_people"))
          .fontSize($r("app.integer.custom_dialog_shortvideo_mus_font_size"))
          .fontColor(Color.White)
        Image($r("app.media.shortvideo_ic_arrow_right"))
          .width($r("app.integer.custom_dialog_shortvideo_upgrade_text_font_size"))
      }
      // TODO: 知识点：使用NavDialog弹窗
      .onClick(callback) // 开启navDialog
      .layoutWeight(1)
      .justifyContent(FlexAlign.End)
  }
}

class VideoNew extends BasicDataSource {
  videoNew: Array<VideoData> = [];

  // 获取数组长度
  public totalCount(): number {
    return this.videoNew.length;
  }

  // 获取指定索引数据
  public getData(index: number): VideoData {
    return this.videoNew[index];
  }

  // 改变单个数据
  public addData(index: number, data: VideoData): void {
    this.videoNew.splice(index, 0, data);
    this.notifyDataAdd(index);
  }

  // 添加数据
  public pushData(data: VideoData): void {
    this.videoNew.push(data);
    this.notifyDataAdd(this.videoNew.length - 1);
  }
}

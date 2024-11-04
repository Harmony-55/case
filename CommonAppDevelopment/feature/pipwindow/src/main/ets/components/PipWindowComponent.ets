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

import { PiPWindow, promptAction } from '@kit.ArkUI';
import { XComponentView } from './XComponentView';
import { PipManager } from '../model/PipManager';
import { getTimeString } from '../util/TimeTools';
import { AVPlayer } from '../model/AVPlayer';
import { DynamicsRouter } from '@ohos/dynamicsrouter';

const TAP_GESTURE = 2; // 双击事件
const COMPONENT_OPACITY = 0.6; // 视频进度条组件透明度
const TAKE_SURPLUS = 100; // 对视频时长进行取余

// 画中画控制开启、播放组件
/**
 * 功能描述：
 * 1.悬浮窗的开启条件以及开启后台模式下的悬浮穿
 * 2.视频资源加载的动效
 * 3.原视频界面播放暂停的控制
 * 4.原视频暂停关闭悬浮窗
 * 5.点击小窗口图标拉起悬浮窗
 *
 * 实现原理：
 * 1.通过PiPWindow.isPiPEnabled()来判断当前设备是否开启画中画
 * 2.通过PipManager.getInstance().init(getContext(this));来创建画中画
 * 3.通过this.player.isLoading来监听在线资源是否加载完成
 * 4.通过对this.player.isPlaying进行更改，并使用@Watch监听整个AVPlayer的变化，来确定isPlaying是否改变，并通过来this.player.getPlay()、this.player.getPause()控制视频的播放和暂停
 * 5.当this.player.isPlaying===false时，应关闭画中画的开启，使用PipManager.getInstance().setAutoStart(false)关闭
 * 6.点击小窗口图标使用PipManager.getInstance().startPip()手动开启悬浮窗
 *
 * @param {string} url - 视频源（必需，本案例仅支持使用在线视频）
 * @param {AVPlayer} player - 初始化视频播放控制器（必需）
 * @param {string | number | Resource} videoHeight - 视频高度（必需）
 * @param {string | number | Resource} videoWidth - 视频宽度（必需）
 */
@Component
export struct PipWindowComponent {
  @Link url: string; // 在线视频路径
  @ObjectLink @Watch("onPlayingChange") player: AVPlayer;
  @Link videoHeight: string | number | Resource; // 视频高度
  @Link videoWidth: string | number | Resource; // 视频宽度

  onPlayingChange() {
    this.player.isPlaying ? this.player.getPlay() : this.player.getPause();
    if (this.player.isPlaying === false) {
      PipManager.getInstance().setAutoStart(false)
    } else {
      PipManager.getInstance().setAutoStart(true)
      PipManager.getInstance().updatePiPControlStatus()
    }
  }

  async aboutToAppear() {
    // 判断当前设备是否开启画中画
    if (PiPWindow.isPiPEnabled()) {
      promptAction.showToast({ message: $r('app.string.pip_window_open') });
      // 创建画中画控制器
      PipManager.getInstance().init(getContext(this));
    } else {
      promptAction.showToast({ message: $r('app.string.pip_window_not_activated') });
    }
    // 获取当前视频总时长
    this.player.setTimeUpdateCallback((time) => {
      this.player.currentTime = time;
    })
  }

  aboutToDisappear() {
    // 关闭画中画
    this.player.isPiPWindowLoad = false;
    // 释放AVPlayer资源
    this.player.release()
    // 关闭画中画
    PipManager.getInstance().stopPip();
    // 当回桌面时关闭画中画
    PipManager.getInstance().setAutoStart(false)
  }

  build() {
    Stack() {
      Text($r('app.string.pip_window_video_playing'))
        .fontColor($r('app.color.pip_window_component_stack_text'))

      this.XComponentVideo()
    }
    .height(this.videoHeight)
    .width(this.videoWidth)
    .backgroundColor($r('app.color.pip_window_component_stack_background_color'))
    .alignContent(Alignment.Bottom)
  }

  /**
   * 视频渲染页面
   */
  @Builder
  XComponentVideo() {
    Stack(this.player.isLoading ? { alignContent: Alignment.Center } :
      { alignContent: Alignment.Bottom }) {

      /**
       * 视频播放组件
       * url:视频源（本案例仅支持使用在线视频）
       */
      XComponentView({
        url: this.url
      })
        .gesture(
          // 双击视频，视频暂停/播放
          GestureGroup(GestureMode.Exclusive,
            TapGesture({ count: TAP_GESTURE }).onAction((event?: GestureEvent) => {
              this.player.isPlaying = !this.player.isPlaying
              if (this.player.isPlaying === false) {
                PipManager.getInstance().setAutoStart(false)
                PipManager.getInstance().updatePiPControlStatus()
              } else {
                PipManager.getInstance().setAutoStart(true)
                PipManager.getInstance().updatePiPControlStatus()
              }
            })
          ))

      // 开发者可自定义播放组件
      if (this.player.isLoading) {
        // 加载页面
        Column() {
          // TODO: 知识点：创建加载进展组件，除支持通用属性外，还支持设置加载进度条前景色和设置动画显示或者不显示。
          LoadingProgress()
            .color(Color.White)
            .width($r('app.integer.pip_window_loading_progress_width'))
            .height($r('app.integer.pip_window_loading_progress_width'))
          Text($r('app.string.pip_window_loading_progress'))
            .fontSize($r('app.integer.pip_window_loading_progress_text'))
            .fontColor(Color.White)
        }
        .justifyContent(FlexAlign.Center)
        .zIndex(2)
      } else {
        // 视频进度条
        this.ProgressBar()
      }
    }
    .visibility(this.player.isPiPWindowLoad ? Visibility.Hidden : Visibility.Visible)
  }

  @Builder
  ProgressBar() {
    Row() {
      // 播放icon
      Image(this.player.isPlaying ? $r("app.media.pip_window_icon_play") :
      $r("app.media.pip_window_icon_pause"))
        .width($r('app.integer.pip_window_progress_bar_icon_play_width'))
        .height($r('app.integer.pip_window_progress_bar_icon_play_width'))
        .margin({
          left: $r('app.integer.pip_window_progress_bar_icon_play_margin_left'),
          right: $r('app.integer.pip_window_progress_bar_icon_play_margin_left')
        })
        .onClick(() => {
          this.player.isPlaying = !this.player.isPlaying
          if (this.player.isPlaying === false) {
            PipManager.getInstance().setAutoStart(false)
            PipManager.getInstance().updatePiPControlStatus()
          } else {
            PipManager.getInstance().setAutoStart(true)
            PipManager.getInstance().updatePiPControlStatus()
          }
        })
      // 时间轴
      Row() {
        Text(getTimeString(this.player.currentTime))
          .fontSize($r('app.integer.pip_window_loading_progress_text'))
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
          .opacity(COMPONENT_OPACITY)
        Slider({
          value: Math.round(this.player.currentTime /
          this.player.totalDuration * TAKE_SURPLUS)
        })
          .selectedColor(Color.White)
          .layoutWeight(1)
          .trackColor(Color.Gray)
          .onChange((value: number) => {
            this.player.currentTime =
              this.player.totalDuration * value / TAKE_SURPLUS;
            this.player.avPlayer.seek(this.player.currentTime);
          })
        Text(getTimeString(this.player.totalDuration))
          .fontSize($r('app.integer.pip_window_loading_progress_text'))
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
          .opacity(COMPONENT_OPACITY)
      }
      .layoutWeight(1)
      .height($r('app.integer.pip_window_slider_height'))

      // 全屏icon
      Image($r("app.media.pip_window_icon_large"))
        .width($r('app.integer.pip_window_progress_bar_icon_play_width'))
        .height($r('app.integer.pip_window_progress_bar_icon_play_width'))
        .margin({
          left: $r('app.integer.pip_window_progress_bar_icon_play_margin_left'),
          right: $r('app.integer.pip_window_progress_bar_icon_play_margin_left')
        })
        .opacity(COMPONENT_OPACITY)
        .onClick(() => {
          // 调用Toast显示提示:此样式仅为案例展示
          promptAction.showToast({ message: $r("app.string.pip_window_toast_tips") });
        })

      // 手动开启悬浮窗
      Image($r("app.media.pip_window_icon_move_out"))
        .width($r('app.integer.pip_window_progress_bar_icon_play_width'))
        .height($r('app.integer.pip_window_progress_bar_icon_play_width'))
        .margin({
          right: $r('app.integer.pip_window_progress_bar_icon_play_margin_left')
        })
        .opacity(COMPONENT_OPACITY)
        // TODO：知识点：开发者可在此手动开启悬浮窗，也可以从此处进行页面的路由跳转，相关功能请开发者根据业务场景实现。注意当开发者动手开启悬浮窗后立即点击返回在模拟器上异常，需要开发者在真机验证。
        .onClick(() => {
          // 手动开启悬浮窗
          PipManager.getInstance().startPip();
          // 手动开启悬浮窗时，视频在悬浮窗界面保持播放
          this.player.isPlaying = true;
        })
    }
    .padding({ bottom: $r('app.integer.pip_window_progress_bar_padding_bottom') })
  }
}



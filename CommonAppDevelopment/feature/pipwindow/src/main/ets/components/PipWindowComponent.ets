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

const TAP_GESTURE = 2; // 双击事件
const COMPONENT_OPACITY = 0.6; // 视频进度条组件透明度
const TAKE_SURPLUS = 100; // 对视频时长进行取余

@ComponentV2
export struct PipWindowComponent {
  PipManager: PipManager = new PipManager(); // 创建画中画控制器
  @Local url: string = "https://gitee.com/harmonyos-cases/cases/raw/master/CommonAppDevelopment/feature/mediafullscreen/src/main/resources/rawfile/media_full_screen_video1.MP4"; // 传入在线视频资源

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
    PipManager.getInstance().player.setTimeUpdateCallback((time) => {
      PipManager.getInstance().player.currentTime = time;
    })
  }

  aboutToDisappear() {
    // 关闭画中画
    PipManager.getInstance().player.isPiPWindowLoad = false;
    // 关闭画中画
    PipManager.getInstance().stopPip();
    // 关闭生命周期监听，关闭画中画控制面板控件动作事件的监听
    PipManager.getInstance().unregisterPipStateChangeListener();
    // 但会桌面时关闭画中画
    PipManager.getInstance().setAutoStart(false)
  }

  build() {
    Stack() {
      Text($r('app.string.pip_window_video_playing'))
        .fontColor($r('app.color.pip_window_component_stack_text'))

      this.XComponentVideo()
    }
    .height($r('app.integer.pip_window_component_stack_height'))
    .width($r('app.string.pip_window_full_width'))
    .backgroundColor($r('app.color.pip_window_component_stack_background_color'))
    .alignContent(Alignment.Bottom)
  }

  /**
   * 视频渲染页面
   */
  @Builder
  XComponentVideo() {
    Stack(PipManager.getInstance().player.isLoading ? { alignContent: Alignment.Center } :
      { alignContent: Alignment.Bottom }) {
      /**
       * 视频播放页面
       * @param url:视频源（本案例仅支持使用在线视频）
       */
      XComponentView({
        url: this.url
      })
        .gesture(
          // 双击视频，视频暂停/播放
          GestureGroup(GestureMode.Exclusive,
            TapGesture({ count: TAP_GESTURE }).onAction((event?: GestureEvent) => {
              PipManager.getInstance().player.isPlaying = !PipManager.getInstance().player.isPlaying
              if (PipManager.getInstance().player.isPlaying === false) {
                PipManager.getInstance().setAutoStart(false)
                PipManager.getInstance().updatePiPControlStatus()
              } else {
                PipManager.getInstance().setAutoStart(true)
                PipManager.getInstance().updatePiPControlStatus()
              }
            })
          ))

      // 开发者可自定义播放组件
      if (PipManager.getInstance().player.isLoading) {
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
    .visibility(PipManager.getInstance().player.isPiPWindowLoad ? Visibility.Hidden : Visibility.Visible)
  }

  @Builder
  ProgressBar() {
    Row() {
      // 播放icon
      Image(PipManager.getInstance().player.isPlaying ? $r("app.media.pip_window_icon_play") :
      $r("app.media.pip_window_icon_pause"))
        .width($r('app.integer.pip_window_progress_bar_icon_play_width'))
        .height($r('app.integer.pip_window_progress_bar_icon_play_width'))
        .margin({
          left: $r('app.integer.pip_window_progress_bar_icon_play_margin_left'),
          right: $r('app.integer.pip_window_progress_bar_icon_play_margin_left')
        })
        .onClick(() => {
          PipManager.getInstance().player.isPlaying = !PipManager.getInstance().player.isPlaying
          if (PipManager.getInstance().player.isPlaying === false) {
            PipManager.getInstance().setAutoStart(false)
            PipManager.getInstance().updatePiPControlStatus()
          } else {
            PipManager.getInstance().setAutoStart(true)
            PipManager.getInstance().updatePiPControlStatus()
          }
        })
      // 时间轴
      Row() {
        Text(getTimeString(PipManager.getInstance().player.currentTime))
          .fontSize($r('app.integer.pip_window_loading_progress_text'))
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
          .opacity(COMPONENT_OPACITY)
        Slider({
          value: Math.round(PipManager.getInstance().player.currentTime /
          PipManager.getInstance().player.totalDuration * TAKE_SURPLUS)
        })
          .selectedColor(Color.White)
          .layoutWeight(1)
          .trackColor(Color.Gray)
          .onChange((value: number) => {
            PipManager.getInstance().player.currentTime =
              PipManager.getInstance().player.totalDuration * value / TAKE_SURPLUS;
            PipManager.getInstance().player.avPlayer.seek(PipManager.getInstance().player.currentTime);
          })
        Text(getTimeString(PipManager.getInstance().player.totalDuration))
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
    }
    .padding({ bottom: $r('app.integer.pip_window_progress_bar_padding_bottom') })
  }
}



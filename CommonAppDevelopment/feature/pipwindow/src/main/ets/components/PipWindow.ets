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

import { VideoInfoComponent } from './VideoInfoComponent';
import { PipWindowComponent } from './PipWindowComponent';

/**
 * 功能描述：本示例主要介绍视频小窗口播放场景，利用媒体的AVPlayer实现视频播放以及相关操作，利用PiPWindow开启悬浮窗从而实现小窗口播放视频。
 *
 * 推荐场景：需跨出应用开启悬浮窗时使用
 *
 * 核心组件：1.XComponentView
 *
 * 实现步骤：
 * 1.使用媒体的AVPlayer实现视频播放。
 * 2.使用PiPWindow开启悬浮窗从而实现小窗口播放视频。
 * 3.通过绑定同一个XComponent控制器使得视频页面和悬浮窗页面视频保持统一播放进度。
 * 4.@ObservedV2装饰器与@Trace装饰器用于装饰类以及类中的属性，使得被装饰的类和属性具有深度观测的能力。可以使用@ObservedV2和@Trace深度监听状态变量的变化。
 * 5.使用@Monitor监听isPlaying的发生变化时，会触发@Monitor的回调方法。组件中需要手动控制视频的播放与暂停，因为视频的播放状态是需要根据视频加载进度和手动控制来改变的，所以可以使用@Monitor进行监听。
 * 6.悬浮窗的从小窗口恢复到原始播放界面以及关闭悬浮窗，需要通过相关生命周期来进行控制视频的播放状态。
 * 7.因为当悬浮窗的从小窗口恢复到原始播放界面以及关闭悬浮窗时对视频播放状态进行操作，悬浮窗的播放图标并不会实时更新，所以手动进行更新
 *
 */
@Component
export struct PipWindowViewComponent {
  build() {
    Column() {
      PipWindowComponent();
      // 视频介绍页面，渲染效果不参与画中画功能开发
      VideoInfoComponent();
    }
  }
}
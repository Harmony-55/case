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

import { PipManager } from '../model/PipManager';

/**
 * 视频播放页面
 * @param url:视频源（本案例仅支持使用在线视频）
 */
@ComponentV2
export struct XComponentView {
  @Param url: string = ''; // 在线视频路径

  build() {
    Column() {
      XComponent({
        type: XComponentType.SURFACE,
        controller: PipManager.getInstance().getXComponentController()
      })
        .onLoad(() => {
          // 将surfaceId设置给媒体源
          PipManager.getInstance()
            .getXComponentController()
            .onSurfaceCreated(PipManager.getInstance().getXComponentController().getXComponentSurfaceId())
          // 初始化AVPlayer
          PipManager.getInstance().player.init(this.url);
        })
    }
  }
}
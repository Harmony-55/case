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

import window from '@ohos.window';
import * as api  from '../components/SubWindowApi'; // 导入命名路由页面
import { showApiSubWindow } from '../components/SubWindowFunction';
import { common } from '@kit.AbilityKit';

const context = getContext(this) as common.UIAbilityContext; // 获取当前页面的上下文

/**
 * 功能描述：
 * 1. 子窗口弹窗组件视图，点击弹出子窗口，关闭后复原
 *
 * 实现原理：
 * 1. 获取windowStage并初始化SubWindowApi对象
 * 2. 通过点击事件回调showApiSubWindow创建并展示弹窗
 */
@Component
export struct RedEnvelopeSubWindow {
  // TODO: 知识点：使用子窗口弹窗
  @StorageLink('windowStage') windowStage: window.WindowStage | undefined = AppStorage.get('windowStage'); // 获取windowStage
  private SubWindowApi: api.SubWindowApi | null = null; // 初始化SubWindowApi对象

  private subWindowImage: Resource = $r("app.media.custom_dialog_red_packet_icon"); // 红包小图标

  build() {
    Column({ space: context.resourceManager.getNumber($r('app.integer.custom_dialog_elements_margin').id) }) { // 获取像素点
      Row() {
        Image(this.subWindowImage)
          .height($r('app.integer.custom_dialog_subwindow_height'))
          .width($r('app.integer.custom_dialog_subwindow_width'))
          .margin({ left: $r('app.integer.custom_dialog_subwindow_icon_margin'), right: $r('app.integer.custom_dialog_subwindow_icon_margin') })
           // TODO: 知识点：使用子窗口弹窗
          .onClick(() => {
            if (this.windowStage) {
              this.SubWindowApi = new api.SubWindowApi();
            }
            /**
             * 创建并展示弹窗
             * SubWindowApi: SubWindowApi对象
             * windowStage: WindowStage对象
             */
            showApiSubWindow(this.SubWindowApi, this.windowStage);
          })
      }
      .height($r("app.integer.custom_dialog_shortvideo_all_fabulous_height"))
    }
  }
}
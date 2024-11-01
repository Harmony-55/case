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

import { ImmersiveDialog } from "../dialog/ImmersiveDialog";
import { FullScreenImmersive } from "./FullScreenImmersive";
import { ListImmersive } from "./ListImmersive";
import { WebImmersive } from "./WebImmersive";

/**
 * 功能描述：开发应用沉浸式效果主要指通过调整状态栏、应用界面和导航条的显示效果来减少状态栏导航条等系统界面的突兀感，从而使用户获得最佳的UI体验。
 *         本模块分别针对Navigation、列表滑动、Web页、底部弹框等场景实现了沉浸式适配。
 *
 * 核心组件:
 * 1. NavImmersive: Navigation场景沉浸式适配(组件安全区方案)
 * 2. WebImmersive: Web场景沉浸式适配(组件安全区方案)
 * 3. ListImmersive: 列表滑动场景沉浸式适配(组件安全区方案)
 * 4. ImmersiveDialog: 底部弹框沉浸式适配
 * 5. FullScreenImmersive：窗口全屏布局方案示例
 *
 * 实现步骤:
 * 1. 通过组件属性expandSafeArea设置父布局绘制延伸至状态栏和导航条(组件安全区方案)
 * 2. 使用WebImmersive组件展示Web场景沉浸式(组件安全区方案)
 * 3. 使用ListImmersive组件展示列表滑动场景沉浸式(组件安全区方案)
 * 4. 使用ImmersiveDialog展示底部弹框场景沉浸式
 * 5. 使用FullScreenImmersive展示窗口全屏布局方案实现沉浸式
 */
@Component
export struct NavImmersive {
  @Provide navPathStack: NavPathStack = new NavPathStack();

  // 底部弹框
  dialogController: CustomDialogController | null = new CustomDialogController({
    builder: ImmersiveDialog(),
    cancel: () => {
      this.dialogController?.close();
    },
    isModal: true,
    alignment: DialogAlignment.Bottom,
    customStyle: true
  });

  @Builder
  pageMap(name: string) {
    NavDestination() {
      if (name === 'WebImmersive') {
        WebImmersive()
      } else if (name === 'ListImmersive') {
        ListImmersive()
      } else {
        FullScreenImmersive()
      }
    }
    .hideTitleBar(true)
  }

  build() {
    Stack() {
      Navigation(this.navPathStack) {
        Column({ space: 30 }) {
          // title
          Text($r('app.string.immersive_adaption'))
            .fontSize($r('app.integer.integer_40'))
            .fontColor(Color.Black)
            .margin({ bottom: $r('app.integer.integer_50') })
          // 跳转至Web场景沉浸式
          Button($r('app.string.web_immersive_adaption'))
            .onClick(() => {
              this.navPathStack.pushPathByName("WebImmersive", null);
            })
            .width($r('app.integer.integer_230'))
            .type(ButtonType.Normal)
            .backgroundColor(Color.White)
            .height($r('app.integer.integer_50'))
            .borderRadius($r('app.integer.integer_5'))
            .fontColor(Color.Black)
            .margin({ bottom: $r('app.integer.integer_20') })
          // 跳转至列表滑动场景沉浸式
          Button($r('app.string.list_immersive_adaption'))
            .onClick(() => {
              this.navPathStack.pushPathByName("ListImmersive", null);
            })
            .width($r('app.integer.integer_230'))
            .type(ButtonType.Normal)
            .backgroundColor(Color.White)
            .height($r('app.integer.integer_50'))
            .borderRadius($r('app.integer.integer_5'))
            .fontColor(Color.Black)
            .margin({ bottom: $r('app.integer.integer_20') })
          // 打开底部弹框，展示底部弹框场景沉浸式
          Button($r('app.string.dialog_immersive_adaption'))
            .onClick(() => {
              this.dialogController?.open();
            })
            .width($r('app.integer.integer_230'))
            .type(ButtonType.Normal)
            .backgroundColor(Color.White)
            .height($r('app.integer.integer_50'))
            .borderRadius($r('app.integer.integer_5'))
            .fontColor(Color.Black)
            .margin({ bottom: $r('app.integer.integer_20') })
          // 跳转至窗口全屏布局方案实现沉浸式示例
          Button($r('app.string.full_screen_immersive_adaption'))
            .onClick(() => {
              this.navPathStack.pushPathByName("FullScreenImmersive", null);
            })
            .width($r('app.integer.integer_230'))
            .type(ButtonType.Normal)
            .backgroundColor(Color.White)
            .height($r('app.integer.integer_50'))
            .borderRadius($r('app.integer.integer_5'))
            .fontColor(Color.Black)
            .margin({ bottom: $r('app.integer.integer_20') })
        }.alignItems(HorizontalAlign.Center)
      }
      .hideTitleBar(true)
      .navDestination(this.pageMap)
      .mode(NavigationMode.Auto)
    }
    .alignContent(Alignment.Center)
    .height('100%')
    .width('100%')
    .backgroundColor($r('app.color.immersive_background_color'))
    // 将整体绘制延伸至状态栏和导航条
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
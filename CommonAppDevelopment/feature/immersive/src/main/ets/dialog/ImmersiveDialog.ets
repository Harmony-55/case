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

import { Constants } from "../common/Constants";
import { window } from "@kit.ArkUI";

/**
 * 底部弹框沉浸式适配
 * 1、设置弹框尾部元素对导航条避让
 */
@CustomDialog
export struct ImmersiveDialog {
  customController: CustomDialogController;
  private arr: number[] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
  @State bottomHeight: number = 0;

  aboutToAppear(): void {
    window.getLastWindow(getContext(), (err, data) => {
      const avoidAreaBottom = data.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR);
      this.bottomHeight = avoidAreaBottom.bottomRect.height;
    })
  }

  build() {
    Column() {
      Row() {
        Row() {
          Text($r('app.string.dialog_immersive_adaption'))
            .textOverflow({ overflow: TextOverflow.Clip })
            .fontColor(Color.Black)
            .fontWeight(Constants.NUMBER_700)
            .fontSize($r('app.integer.integer_20'))
        }
        .width($r('app.integer.integer_276'))

        Column() {
          Stack() {
            Column() {
            }
            .width($r('app.integer.integer_40'))
            .height($r('app.integer.integer_40'))
            .borderRadius($r('app.integer.integer_100'))
            .backgroundColor(Color.Black)
            .opacity(0.05)

            Image($r('app.media.ic_public_cancel'))
              .fillColor(Color.Black)
              .width($r('app.integer.integer_20'))
          }
        }
        .onClick(() => {
          this.customController.close();
        })
        .justifyContent(FlexAlign.Center)
        .width($r('app.integer.integer_40'))
        .height($r('app.integer.integer_40'))
        .borderRadius($r('app.integer.integer_100'))
      }
      .padding({ left: Constants.NUMBER_17, right: Constants.NUMBER_17 })
      .margin({ top: Constants.NUMBER_16, bottom: Constants.NUMBER_10 })
      .justifyContent(FlexAlign.SpaceBetween)
      .width('100%')
      .layoutWeight(Constants.NUMBER_1)

      List({ space: 20, initialIndex: 0 }) {
        ForEach(this.arr, (item: number, index: number) => {
          ListItem() {
            Text('' + item)
              .width('100%')
              .height($r('app.integer.integer_20'))
              .fontSize(Constants.NUMBER_16)
              .textAlign(TextAlign.Center)
              .borderRadius(Constants.NUMBER_10)
              .backgroundColor(Color.Gray)
          }
          // 在尾项留出导航条的高度的空白位置
          .margin({ bottom: index === this.arr.length - 1 ? px2vp(this.bottomHeight) : 0 })
        }, (item: number) => item.toString())
      }
      .listDirection(Axis.Vertical) // 排列方向
      .scrollBar(BarState.Off)
      .friction(0.6)
      .divider({
        strokeWidth: 2,
        color: Color.Black,
        startMargin: $r('app.integer.integer_20'),
        endMargin: $r('app.integer.integer_20')
      }) // 每行之间的分界线
      .edgeEffect(EdgeEffect.Spring) // 边缘效果设置为Spring
      .width('90%')
      .layoutWeight(Constants.NUMBER_6)
    }
    .width('100%')
    .height('40%')
    .backgroundColor(Color.White)
    .borderRadius({ topLeft: $r('app.integer.integer_15'), topRight: $r('app.integer.integer_15') })
  }
}
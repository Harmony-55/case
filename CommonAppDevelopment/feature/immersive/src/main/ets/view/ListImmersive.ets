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

import { Constants } from "../common/Constants"

/**
 * 列表滑动沉浸式
 * 1、设置列表的父布局组件绘制延伸到状态栏和导航条
 * 2、设置List组件的视窗范围延伸至导航条
 */
@Component
export struct ListImmersive {
  private arr: number[] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]

  build() {
    Column() {
      Text($r('app.string.list_immersive_adaption'))
        .textAlign(TextAlign.Center)
        .width('100%')
        .fontSize($r('app.integer.integer_40'))
        .fontColor(Color.Black)// 必须设置title的高度，这样才能给定list的高度
        .height('10%')
      List({ space: 20, initialIndex: 0 }) {
        ForEach(this.arr, (item: number) => {
          ListItem() {
            Text('' + item)
              .width('100%')
              .height($r('app.integer.integer_100'))
              .fontSize(Constants.NUMBER_16)
              .textAlign(TextAlign.Center)
              .borderRadius(Constants.NUMBER_10)
              .backgroundColor(Color.White)
          }
        }, (item: number) => item.toString())
      }
      .listDirection(Axis.Vertical) // 排列方向
      .scrollBar(BarState.Off)
      .friction(0.6)
      .divider({
        strokeWidth: 2,
        color: Color.White,
        startMargin: 20,
        endMargin: 20
      }) // 每行之间的分界线
      .edgeEffect(EdgeEffect.Spring) // 边缘效果设置为Spring
      .width('90%')
      .height('90%')
      // List组件的视窗范围扩展至导航条。
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.immersive_background_color'))
    // 设置背景绘制延伸到状态栏和导航条
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
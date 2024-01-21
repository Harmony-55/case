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

import { Item, ItemList, Model } from './Model'

@Component
export default struct ViewStruct {
  @Link model: Model;

  build() {
    Column() {
      Flex({ direction: FlexDirection.Row }) {
        Text($r('app.string.special_ticket'))
          .width('70%')
          .fontSize(18)
          .fontColor($r('app.color.text_color'))
          .padding({ left: 20, right: 20, top: 15, bottom: 15})
          .fontWeight(FontWeight.Bold)
        Row() {
          Text($r('app.string.more')).fontSize(12).padding({ right: 6 })
          Image($r('app.media.icon')).width(6).height(11)
        }
        .width('30%')
        .padding({ top: 18, right: 20})
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.End)
        .onClick(() => {

        })
      }
      Views({ data: this.model.itemList})
    }
  }
}

@Component
struct Views {
  @ObjectLink data: ItemList

  build() {
    List() {
      ForEach(this.data, (item: Item, index: number) => {
        ListItem() {
          SubView({ item: this.data[index] })
        }
      })
    }.listDirection(Axis.Vertical)
  }
}

@Component
struct SubView {
  @ObjectLink item: Item

  build() {
    Column() {
      Image(this.item.imgSrc)
        .alt($r('app.media.icon'))
        .width('100%')
        .height(70)
        .borderRadius({ topLeft: 6, topRight: 6})
      Text(this.item.name.toString()).fontSize(14).fontColor(Color.Black)
    }
    .margin({ left: 15, bottom: 20 })
    .width('40%')
    .alignItems(HorizontalAlign.Start)
    .shadow({ radius: 6, color: $r('app.color.shadow_color'), offsetY: 6 })
    .borderRadius(6)
    .backgroundColor(Color.White)
  }
}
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

import { RegisterCallback, UpdaterCallback } from '../utils/BuilderNodePool';
import { ViewItem } from '../data/ViewItem';

// 自定义组件复用池瀑布流子组件
@Component
export struct FlowItemNode {
  @State item: ViewItem = new ViewItem();
  @State itemHeight: number = 0;
  @State itemColor: Color = 0;
  // 数据更新方法
  updater: (item: ViewItem) => void = (item: ViewItem) => {
  }
  // 复用池组件数据更新回调
  callback: RegisterCallback = (callback: UpdaterCallback) => {
  }

  print(): boolean {
    return true;
  }

  build() {
    Column() {
      Image(this.item.image)
        .width($r('app.string.customreusablepool_percent_100'))
        .borderRadius({
          topLeft: $r('app.integer.customreusablepool_flow_item_comp_border_radius'),
          topRight: $r('app.integer.customreusablepool_flow_item_comp_border_radius')
        })
      Text(this.item.name)
        .fontSize($r('app.integer.customreusablepool_flow_item_comp_name_font_size'))
        .fontColor(Color.Black)
        .margin({
          top:$r('app.integer.customreusablepool_item_name_margin_top')
        })
      Text(this.item.des)
        .fontSize($r('app.integer.customreusablepool_flow_item_comp_des_font_size'))
        .fontColor(Color.Grey)
    }
    // .height(this.itemHeight)
    .borderRadius($r('app.integer.customreusablepool_flow_item_comp_border_radius'))
    .backgroundColor(this.itemColor)

  }

  // 更新数据
  update(data: ESObject) {
    this.item = data.item;
  }

  aboutToAppear(): void {
    this.callback((data: ESObject) => {
      this.update(data);
    })
  }
}
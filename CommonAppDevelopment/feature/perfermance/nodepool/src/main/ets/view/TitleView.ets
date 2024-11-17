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
import { Title } from "../model/Title";

// 标题栏子组件
@Component
export struct TitleView {
  @ObjectLink title: Title;
  private clickListener: (() => void) = () => {
  };

  build() {
    Column() {
      Text(this.title.name)
        .fontColor(this.title.isSelected ? $r("app.color.node_pool_tabs_title_selected_color") : $r("app.color.node_pool_tabs_title_color"))
        .fontSize(this.title.isSelected ? 18 : 15)
        .fontWeight(this.title.isSelected ? FontWeight.Bold : FontWeight.Normal)
        .onClick(() => {
          if (this.clickListener) {
            this.clickListener();
          }
        })
    }
    .justifyContent(FlexAlign.Center)
    .height(40)
  }
}
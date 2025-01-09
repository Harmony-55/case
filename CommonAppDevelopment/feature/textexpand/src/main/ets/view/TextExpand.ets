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

import promptAction from '@ohos.promptAction';
import { ItemPart } from '../components/ItemPart';
import { ItemPartWithIcon } from '../components/ItemPartWithIcon';

const SEARCH_BUTTON: string = '搜索'; // 搜索按钮文字

// 单条信息对象
class ItemData {
  profileImg: Resource = $r('app.string.text_expand_url1');
  rawTitle: Resource = $r('app.string.text_expand_long_title');
  imgUrlList: Resource[] | string[] = [
    $r('app.string.text_expand_url2'),
    $r('app.string.text_expand_url3'),
    $r('app.string.text_expand_url4')
  ];
}

// TabContent对象
class TabData {
  id: number;
  name: string | Resource;
  ItemList: ItemData[] = [
    new ItemData(),
    new ItemData(),
    new ItemData()
  ];

  constructor(id: number, name: string | Resource) {
    this.id = id;
    this.name = name
  }
}

/**
 * 功能描述: 本示例介绍了使用@ohos.measure 组件接口实现文字段落展开收起的功能，且同时介绍了如何解决图文混排的问题
 *
 * 推荐场景: 文字内容过多的场景
 *
 * 核心组件:
 * 1. ItemPart
 *
 * 实现步骤:
 * 1. 使用measure.measureTextSize方法来判断总体文字的高度
 * 2. 使用measure.measureTextSize方法来判断两行文字的高度，当前为两行文字的高度
 * 3. 减少接收文字字符数。当接收文字高度小于指定行数高度时，使文字显示两行，达到实现收起状态的目的。否则继续计算直到小于指定行数的高度
 */
@Component
export struct TextExpand {
  @State currentIndex: number = 0; // 当前索引
  @State changeValue: string = ''; // 搜索框关键词
  private controller: TabsController = new TabsController();
  private controllerSearch: SearchController = new SearchController();
  tabData: TabData[] = [
    new TabData(0, $r('app.string.text_expand_tab_name_main_page')),
    new TabData(1, $r('app.string.text_expand_tab_name_hot')),
    new TabData(2, $r('app.string.text_expand_tab_name_same_city')),
    new TabData(3, $r('app.string.text_expand_tab_name_else'))
  ];

  @Builder
  tabBuilder(index: number, name: string | Resource) {
    Column() {
      Text(name)
        .fontColor(this.currentIndex === index ? $r('app.color.text_expand_selected_tab_name') : $r('app.color.text_expand_tab_name'))
        .font({
          size: $r('app.integer.text_expand_text_font_size'),
          weight: this.currentIndex === index ? 500 : 400
        })
        .lineHeight($r('app.integer.text_expand_text_line_height'))
        .margin({
          top: $r('app.integer.text_expand_text_margin_top'),
          bottom: $r('app.integer.text_expand_text_margin_bottom')
        })
      Divider()
        .strokeWidth(2)
        .color($r('app.color.text_expand_divider_color'))
        .opacity(this.currentIndex === index ? $r('app.integer.text_expand_divider_opacity_1') : $r('app.integer.text_expand_divider_opacity_0'))
    }
    .width($r('app.string.text_expand_layout_100'))
  }

  build() {
    Column() {
      Search({
        value: this.changeValue,
        placeholder: $r('app.string.text_expand_search_placeholder'),
        controller: this.controllerSearch
      })
        .enableKeyboardOnFocus(false)
        .searchButton(SEARCH_BUTTON)
        .width($r('app.string.text_expand_layout_95'))
        .height($r('app.integer.text_expand_search_height'))
        .backgroundColor($r('app.color.text_expand_search_background_color'))
        .placeholderColor(Color.Grey)
        .placeholderFont({
          size: $r('app.integer.text_expand_search_placeholder_font_size'),
          weight: 400
        })
        .onSubmit((value: string) => {
          promptAction.showToast({ message: $r('app.string.text_expand_show_button') });
        })
        .onChange((value: string) => {
          this.changeValue = value;
        })
      Tabs({
        barPosition: BarPosition.Start, index: this.currentIndex, controller: this.controller
      }) {
        ForEach(this.tabData, (item: TabData, index: number) => {
          TabContent() {
            Column() {
              List({ space: 20, initialIndex: 0 }) {
                ForEach(item.ItemList, (itemData: ItemData, index2: number) => {
                  if (index % 2 === 0) {
                    ItemPart({
                      index: `${index}${index2}`,
                      profileImg: itemData.profileImg,
                      imgUrlList: itemData.imgUrlList,
                      rawTitle: itemData.rawTitle
                    })
                  } else {
                    ItemPartWithIcon({
                      index: `${index}${index2}`,
                      profileImg: itemData.profileImg,
                      imgUrlList: itemData.imgUrlList,
                      rawTitle: itemData.rawTitle
                    })
                  }
                }, (itemData: ItemData, index2: number) => index2.toString())
              }
              .layoutWeight(1)
              .divider({
                strokeWidth: $r('app.integer.text_expand_divider_stroke_width'),
                color: $r('app.color.text_expand_divider_0c_color')
              })
            }
            .width($r('app.string.text_expand_layout_100'))
            .height($r('app.string.text_expand_layout_100'))
          }
          .tabBar(this.tabBuilder(item.id, item.name))
        }, (item: TabData, index: number) => index.toString())
      }
      .vertical(false)
      .barMode(BarMode.Fixed)
      .barWidth($r('app.integer.text_expand_tab_bar_width'))
      .barHeight($r('app.integer.text_expand_tab_bar_height'))
      .animationDuration(400)
      .onChange((index: number) => {
        // 变更时修改当前索引
        this.currentIndex = index;
      })
      .width($r('app.string.text_expand_layout_100'))
      .layoutWeight(1)
      .backgroundColor($r('app.color.text_expand_bar_background_color'))
    }
    .width($r('app.string.text_expand_layout_100'))
    .height($r('app.string.text_expand_layout_100'))
  }
}

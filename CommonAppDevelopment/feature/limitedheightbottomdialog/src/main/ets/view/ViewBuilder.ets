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

import { promptAction } from "@kit.ArkUI";

// 通用视图创建工具

/**
 * 创建特定样式的分隔线
 */
@Builder
export function createDivider() {
  Divider()
    .vertical(false)
    .strokeWidth(0.5)
    .color($r('app.color.limited_height_bottom_dialog_divider_color'))
}

/**
 * 创建一条操作栏目的视图
 * @param title
 * @param onClick
 * @param subTitle
 */
@Builder
export function createActionItem(title: Resource,
  onClick: () => void = () => {
    promptAction.showToast({
      message: $r('app.string.limited_height_bottom_dialog_toast_tips')
    });
  }, subTitle?: Resource) {
  Row() {
    Text(title)
      .fontSize($r('app.integer.limited_height_bottom_dialog_section_item_title_font_size'))
      .fontColor(Color.Black)

    if (subTitle) {
      Text(subTitle)
        .fontSize($r('app.integer.limited_height_bottom_dialog_section_item_sub_title_font_size'))
        .fontColor(Color.Gray)
        .margin({
          left: $r('app.integer.limited_height_bottom_dialog_section_item_sub_title_left_margin')
        })
    }

    Blank()

    Image($r("app.media.limited_height_bottom_dialog_right_arrow"))
      .width($r('app.integer.limited_height_bottom_dialog_right_arrow_width'))
      .height($r('app.integer.limited_height_bottom_dialog_right_arrow_height'))
  }
  .alignItems(VerticalAlign.Center)
  .width($r('app.string.limited_height_bottom_dialog_full_width'))
  .height($r('app.integer.limited_height_bottom_dialog_section_item_height'))
  .onClick(() => {
    if (onClick) {
      onClick();
    }
  })
}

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

import { createDivider, createActionItem } from "../view/ViewBuilder";

/**
 * 常用设置底部弹窗视图
 */
@Component
export struct CommonSettingView {

  build() {
    Column() {
      Column() {
        createActionItem($r('app.string.limited_height_bottom_dialog_shipping_address'))

        createDivider()

        createActionItem($r('app.string.limited_height_bottom_dialog_my_file'))

        createDivider()

        createActionItem($r('app.string.limited_height_bottom_dialog_invoice_management'))
      }.sectionStyle()

      Column() {
        createActionItem($r('app.string.limited_height_bottom_dialog_mode_switch'))

        createDivider()

        createActionItem($r('app.string.limited_height_bottom_dialog_theme_skin_peeler'))

        createDivider()

        createActionItem($r('app.string.limited_height_bottom_dialog_dark_mode'))
      }.sectionStyle()
      .margin({
        top: $r('app.integer.limited_height_bottom_dialog_section_gap')
      })

      Column() {
        createActionItem($r('app.string.limited_height_bottom_dialog_clear_cache'))

        createDivider()

        createActionItem($r('app.string.limited_height_bottom_dialog_message_notification'))

        createDivider()

        createActionItem($r('app.string.limited_height_bottom_dialog_personalized_recommendation'))

        createDivider()

        createActionItem($r('app.string.limited_height_bottom_dialog_network_detection'))
      }.sectionStyle()
      .margin({
        top: $r('app.integer.limited_height_bottom_dialog_section_gap')
      })

      Column() {
        createActionItem($r('app.string.limited_height_bottom_dialog_personal_information_collection_list'))

        createDivider()

        createActionItem($r('app.string.limited_height_bottom_dialog_third_party_sharing_personal_information_list'))

        createDivider()

        createActionItem($r('app.string.limited_height_bottom_dialog_service_agreement'))

        createDivider()

        createActionItem($r('app.string.limited_height_bottom_dialog_privacy_statement'))
      }.sectionStyle()
      .margin({
        top: $r('app.integer.limited_height_bottom_dialog_section_gap')
      })
    }.width($r('app.string.limited_height_bottom_dialog_full_width'))
    .padding({
      left: $r('app.integer.limited_height_bottom_dialog_common_setting_left_and_right_padding'),
      right: $r('app.integer.limited_height_bottom_dialog_common_setting_left_and_right_padding'),
      top: $r('app.integer.limited_height_bottom_dialog_common_setting_top_padding'),
      bottom: $r('app.integer.limited_height_bottom_dialog_common_setting_bottom_padding')
    })
  }

  @Styles
  sectionStyle() {
    .width($r('app.string.limited_height_bottom_dialog_full_width'))
    .backgroundColor(Color.White)
    .borderRadius($r('app.integer.limited_height_bottom_dialog_section_border_radius'))
    .padding({
      left: $r('app.integer.limited_height_bottom_dialog_section_left_and_right_padding'),
      right: $r('app.integer.limited_height_bottom_dialog_section_left_and_right_padding')
    })
  }

}
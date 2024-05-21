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

import Consts from '../common/Constants';
import { showCaseOnly } from '../common/Utils';

@Preview
@Component
export struct ShopBar {
  /** 评论按钮的点击回调 */
  commentClick: () => void = () => {};
  private icon: ResourceStr = $r('app.media.shopIcon');

  build() {
    Row({ space: Consts.SHOP_BAR_SPACE }) {
      Image(this.icon)
        .width(Consts.SHOP_ICON_SIZE)
        .height(Consts.SHOP_ICON_SIZE)
        .borderRadius(Consts.SHOP_ICON_SIZE)
        .backgroundColor(Color.White)
        .objectFit(ImageFit.Cover)

      Column() {
        Text($r('app.string.navdialog_example_shop_name'))
          .fontColor(Color.White)
          .fontSize($r('app.integer.navdialog_shopbar_shop_name_size'))
        Text($r('app.string.navdialog_shopbar_welcome_prompt'))
          .fontSize($r('app.integer.navdialog_shopbar_welcome_prompt_font_size'))
          .fontColor($r('app.color.navdialog_shop_bar_welcome_prompt'))
      }
      .alignItems(HorizontalAlign.Start)
      .width($r('app.string.navdialog_shopbar_shop_desc_width'))
      .onClick(() => {
        showCaseOnly();
      })

      Image($r('app.media.ic_star'))
        .width(Consts.SHOP_BAR_ICON_SIZE)
        .height(Consts.SHOP_BAR_ICON_SIZE)
        .onClick(() => {
          showCaseOnly();
        })
      Image($r('app.media.ic_comment'))
        .width(Consts.SHOP_BAR_ICON_SIZE)
        .height(Consts.SHOP_BAR_ICON_SIZE)
        .onClick(this.commentClick)

      // 购物车和购买按钮
      Row() {
        Row() {
          Image($r('app.media.ic_shopping_cart'))
            .width($r('app.integer.navdialog_shopbar_cart_img_size'))
            .height($r('app.integer.navdialog_shopbar_cart_img_size'))
        }
        .backgroundColor($r('app.color.navdialog_shop_bar_cart_bg'))
        .borderRadius({
          topLeft: $r('app.integer.navdialog_shopbar_cart_img_radius'),
          bottomLeft: $r('app.integer.navdialog_shopbar_cart_img_radius')
        })
        .height($r('app.string.navdialog_full_size'))
        .padding({
          left: $r('app.integer.navdialog_comment_padding'),
          right: $r('app.integer.navdialog_comment_padding')
        })

        Row() {
          Text($r('app.string.navdialog_shopbar_shop_purchase_label'))
            .fontSize($r('app.integer.navdialog_shopbar_purchase_font_size'))
            .fontColor(Color.White)
            .fontWeight(FontWeight.Bold)
        }
        .padding({
          left: $r('app.integer.navdialog_comment_padding'),
          right: $r('app.integer.navdialog_comment_padding')
        })
        .backgroundColor($r('app.color.navdialog_shop_bar_purchase_bg'))
        .borderRadius({
          topRight: $r('app.integer.navdialog_shopbar_purchase_radius'),
          bottomRight: $r('app.integer.navdialog_shopbar_purchase_radius')
        })
        .height($r('app.string.navdialog_full_size'))
      }
      .width($r('app.integer.navdialog_shopbar_buy_button_width'))
      .height($r('app.integer.navdialog_shopbar_buy_button_height'))
      .onClick(() => {
        showCaseOnly();
      })
    }
    .height(Consts.SHOP_BAR_HEIGHT)
    .width($r('app.string.navdialog_full_size'))
    .backgroundColor($r('app.color.navdialog_shop_bar_bg'))
    .padding({
      left: $r('app.integer.navdialog_comment_padding'),
      right: $r('app.integer.navdialog_comment_padding')
    })
    .alignItems(VerticalAlign.Center)
  }
}
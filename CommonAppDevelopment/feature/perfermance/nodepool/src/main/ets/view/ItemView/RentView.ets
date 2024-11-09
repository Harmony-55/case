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

import { CommonConstants } from '../../constants/CommonConstants';
import { ViewItem } from '../../data/ViewItem';

@Component
export struct RentView {
  @Prop item: ViewItem ;

  build() {
    Column() {
      Stack({ alignContent: Alignment.TopStart }) {
        Stack({ alignContent: Alignment.BottomStart }) {
          Image(this.item.coverImage)
            .alt($r('app.media.default_image'))
            .width($r('app.string.node_pool_full_percent'))
          Row() {
            Image(this.item.positionIcon)
              .width(12)
              .height(12)
            Text(this.item.positionTitle)
              .margin(4)
              .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_NORMAL)
              .fontSize(CommonConstants.TEXT_FONT_SMALL)
              .fontColor($r("app.color.node_pool_position_font_color"))
          }.margin({ left: 10, bottom: 6 })
        }

        Row() {
          Text($r('app.string.node_pool_rent_tag_label_cheap'))
            .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_NORMAL)
            .fontSize(CommonConstants.TEXT_FONT_SMALL)
            .fontColor(Color.White)
            .margin({ left: 10 })
        }
        .width(40)
        .height(16)
        .borderRadius({ bottomRight: 16 })
        .backgroundColor($r("app.color.node_pool_rent_label_background_color"))
      }

      Column() {
        Text(this.item.title)
          .fontSize(CommonConstants.TEXT_FONT_NORMAL)
          .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_LARGE)
          .width($r('app.string.node_pool_full_percent'))
          .maxLines(CommonConstants.TEXT_MAX_LINES)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
        Row() {
          Row() {
            Text($r('app.string.node_pool_rent_tag_label_no_deposit'))
              .fontSize(CommonConstants.TEXT_FONT_SMALL)
              .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_MIDDLE)
              .fontColor($r("app.color.node_pool_rent_no_font_color"))
              .margin({
                top: $r('app.integer.node_pool_tag_label_padding_top'),
                bottom: $r('app.integer.node_pool_tag_label_padding_bottom'),
                left: $r('app.integer.node_pool_tag_label_padding_left'),
                right: $r('app.integer.node_pool_tag_label_padding_right')
              })
          }
          .backgroundColor($r("app.color.node_pool_rent_background_color"))
          .borderRadius(CommonConstants.BORDER_RADIUS_NORMAL)

          Row() {
            Text($r('app.string.node_pool_rent_tag_label_cancel'))
              .fontSize(CommonConstants.TEXT_FONT_SMALL)
              .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_NORMAL)
              .fontColor($r("app.color.node_pool_rent_label_font_color"))
              .margin({
                top: $r('app.integer.node_pool_tag_label_padding_top'),
                bottom: $r('app.integer.node_pool_tag_label_padding_bottom'),
                left: $r('app.integer.node_pool_tag_label_padding_left'),
                right: $r('app.integer.node_pool_tag_label_padding_right')
              })
          }
          .backgroundColor($r("app.color.node_pool_rent_tag_background_color"))
          .borderRadius(CommonConstants.BORDER_RADIUS_NORMAL)
          .borderColor($r("app.color.node_pool_rent_border_color"))
          .margin({ left: 4 })

          Row() {
            Text($r('app.string.node_pool_rent_tag_label_park'))
              .fontSize(CommonConstants.TEXT_FONT_SMALL)
              .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_NORMAL)
              .fontColor($r("app.color.node_pool_rent_label_font_color"))
              .margin({
                top: $r('app.integer.node_pool_tag_label_padding_top'),
                bottom: $r('app.integer.node_pool_tag_label_padding_bottom'),
                left: $r('app.integer.node_pool_tag_label_padding_left'),
                right: $r('app.integer.node_pool_tag_label_padding_right')
              })
          }
          .backgroundColor($r("app.color.node_pool_rent_tag_background_color"))
          .borderRadius(CommonConstants.BORDER_RADIUS_NORMAL)
          .margin({ left: 4 })
        }
        .margin({ top: 8 })

        Row() {
          Text($r('app.string.node_pool_rent_tag_label_economic'))
            .fontSize(CommonConstants.TEXT_FONT_SMALL)
            .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_MIDDLE)
            .fontColor($r("app.color.node_pool_rent_economic_font_color"))
            .margin({
              top: $r('app.integer.node_pool_tag_label_padding_top'),
              bottom: $r('app.integer.node_pool_tag_label_padding_bottom'),
              left: $r('app.integer.node_pool_tag_label_padding_left'),
              right: $r('app.integer.node_pool_tag_label_padding_right')
            })
        }
        .margin({ top: 8 })
        .backgroundColor($r("app.color.node_pool_rent_economic_background_color"))
        .borderRadius(CommonConstants.BORDER_RADIUS_NORMAL)

      }
      .alignItems(HorizontalAlign.Start)
      .padding({
        left: 12,
        right: 12,
        top: 12,
        bottom: 4
      })
    }
    .alignItems(HorizontalAlign.Start)
    .width($r('app.string.node_pool_full_percent'))
  }
}
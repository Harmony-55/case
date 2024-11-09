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
export struct SceneView {
  @Prop item: ViewItem = new ViewItem();

  build() {
    Column() {
      Image(this.item.coverImage)
        .alt($r('app.media.default_image'))
        .width($r('app.string.node_pool_full_percent'))

      Column() {
        Text(this.item.title)
          .fontSize(CommonConstants.TEXT_FONT_NORMAL)
          .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_LARGE)
          .width($r('app.string.node_pool_full_percent'))
          .maxLines(CommonConstants.TEXT_MAX_LINES)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
        Row() {
          Text(this.item.rankTitle)
            .fontSize(CommonConstants.TEXT_FONT_SMALL)
            .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_MIDDLE)
            .fontColor($r("app.color.node_pool_rank_font_color"))
            .margin({
              top: 3,
              bottom: 3,
              left: 4,
              right: 4
            })
        }
        .margin({ top: 8 })
        .backgroundColor($r("app.color.node_pool_rank_background_color"))
        .borderRadius(CommonConstants.BORDER_RADIUS_NORMAL)

        Row() {
          Row() {
            Text(this.item.score)
              .fontSize(CommonConstants.TEXT_FONT_SMALL)
              .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_MIDDLE)
              .fontColor(Color.White)
              .margin({
                top: $r('app.integer.node_pool_tag_label_padding_top'),
                bottom: $r('app.integer.node_pool_tag_label_padding_bottom'),
                left: $r('app.integer.node_pool_tag_label_padding_left'),
                right: $r('app.integer.node_pool_tag_label_padding_right')
              })
          }.backgroundColor($r("app.color.node_pool_score_background_color"))
          .borderRadius(CommonConstants.BORDER_RADIUS_NORMAL)

          Row() {
            Text($r('app.string.node_pool_sence_tag_label_cheap'))
              .fontSize(CommonConstants.TEXT_FONT_SMALL)
              .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_NORMAL)
              .fontColor($r("app.color.node_pool_scene_font_color1"))
              .margin({
                top: 1,
                bottom: 1,
                left: $r('app.integer.node_pool_tag_label_padding_left'),
                right: $r('app.integer.node_pool_tag_label_padding_right')
              })
          }
          .backgroundColor(Color.White)
          .borderRadius(CommonConstants.BORDER_RADIUS_NORMAL)
          .borderWidth(1)
          .borderColor($r("app.color.node_pool_scene_font_color1"))
          .margin({ left: 4 })

          Row() {
            Text($r('app.string.node_pool_sence_tag_label_profit'))
              .fontSize(CommonConstants.TEXT_FONT_SMALL)
              .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_NORMAL)
              .fontColor($r("app.color.node_pool_scene_font_color1"))
              .margin({
                top: 1,
                bottom: 1,
                left: $r('app.integer.node_pool_tag_label_padding_left'),
                right: $r('app.integer.node_pool_tag_label_padding_right')
              })
          }
          .backgroundColor(Color.White)
          .borderRadius(CommonConstants.BORDER_RADIUS_NORMAL)
          .borderWidth(1)
          .borderColor($r("app.color.node_pool_scene_font_color1"))
          .margin({ left: 4 })

        }
        .margin({ top: 6 })

        Text(this.item.des)
          .fontSize(CommonConstants.TEXT_FONT_SMALL)
          .fontColor($r("app.color.node_pool_scene_font_color3"))
          .margin({ top: 4 })

        Row() {
          Text($r('app.string.node_pool_sence_tag_label_yuan'))
            .fontSize(CommonConstants.TEXT_FONT_SMALL)
            .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_NORMAL)
            .fontColor($r("app.color.node_pool_scene_font_color2"))
          Text(this.item.price)
            .fontSize(CommonConstants.TEXT_FONT_NORMAL)
            .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_LARGE)
            .margin({ left: 2 })
            .fontColor($r("app.color.node_pool_scene_font_color2"))
          Text($r('app.string.node_pool_sence_tag_label_start'))
            .fontSize(CommonConstants.TEXT_FONT_SMALL)
            .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_NORMAL)
            .margin({ left: 2 })
            .fontColor($r("app.color.node_pool_scene_font_color2"))
        }
        .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .padding({
        left: 12,
        right: 12,
        top: 12,
        bottom: 10
      })
    }
    .alignItems(HorizontalAlign.Start)
    .width($r('app.string.node_pool_full_percent'))
  }
}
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
import { intl } from '@kit.LocalizationKit';
import { ViewItem } from '../../data/ViewItem';

@Component
export struct RaidersView {
  @Prop item: ViewItem = new ViewItem();
  // 格式化点赞数
  private numberFormat: intl.NumberFormat = new intl.NumberFormat('collectionsCount', { maximumFractionDigits: 1 });
  @Prop @Watch('onIsLikeChange') isLike: boolean = false;
  @State flag: boolean = false;
  @State likeCount: number = this.item.likeCount;

  onIsLikeChange() {
    this.flag = this.isLike;
    if (this.flag) {
      this.item.likeCount++;
    }
  }

  build() {
    Column() {
      Text(this.item.title)
        .fontSize(CommonConstants.TEXT_FONT_NORMAL)
        .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_LARGE)
        .width($r('app.string.node_pool_full_percent'))
        .maxLines(CommonConstants.TEXT_MAX_LINES)
        .textOverflow({ overflow: TextOverflow.Ellipsis });

      Row() {
        Row() {
          Image(this.item.userIcon)
            .width(20)
            .height(20)
            .borderRadius(10)
            .margin({ right: 5 })
          Text(this.item.userName)
            .fontSize(12)
            .fontWeight(CommonConstants.TEXT_FONT_WEIGHT_NORMAL)
            .fontColor(Color.Black)
            .opacity(0.6)
        }
        .justifyContent(FlexAlign.Center)

        Blank();

        Row() {
          Image(this.flag ? $r("app.media.like_selected") : $r('app.media.like_unselected'))
            .fillColor(Color.Black)
            .objectFit(ImageFit.Fill)
            .width(16)
            .height(16)

          Text(this.item.likeCount < 1000 ? this.item.likeCount + '' :
            this.numberFormat.format(this.item.likeCount / 1000) + 'k')
            .fontSize(12)
            .fontFamily($r('sys.string.ohos_id_text_font_family_regular'))
            .fontColor(Color.Black)
            .opacity(0.6)
            .margin({ left: 4 })
        }
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .width($r('app.string.node_pool_full_percent'))
      .margin({ top: 8 })

      Row() {
        Image($r('app.media.rank_icon'))
          .width(12)
          .height(12)
          .margin({ left: 10, top: 4, bottom: 4 })
        Text($r('app.string.node_pool_raiders_tag_label'))
          .fontSize(CommonConstants.TEXT_FONT_NORMAL)
          .fontColor($r("app.color.node_pool_raider_rank_font_color"))
          .margin(
            {
              left: 5,
              right: 10,
              top: 2,
              bottom: 2
            }
          )
      }
      .margin({ bottom: 5, top: 8 })
      .backgroundColor($r("app.color.node_pool_raider_rank_background_color"))
      .justifyContent(FlexAlign.Center)
      .borderRadius(CommonConstants.BORDER_RADIUS_MORE)
    }
    .alignItems(HorizontalAlign.Start)
    .padding({
      left: 12,
      right: 12,
      top: 12,
      bottom: 10
    })
    .width($r('app.string.node_pool_full_percent'))
  }
}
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

import { CommonConstants, ItemTypeConstants } from '../constants/CommonConstants';
import { ViewItem } from '../data/ViewItem';
import { HotelView } from './ItemView/HotelView';
import { RaidersView } from './ItemView/RaidersView';
import { SceneView } from './ItemView/SceneView';
import { TravelImageView } from './ItemView/TravelImageView';
import { VideoView } from './ItemView/VideoView';
import { UniversalView } from './ItemView/UniversalView';
import { RentView } from './ItemView/RentView';

// 自定义组件复用池瀑布流子组件
@Component
export struct ItemNode {
  @ObjectLink item: ViewItem;
  @State itemHeight: number = 0;

  build() {
    Column() {
      if (this.item.type === ItemTypeConstants.TYPE_UNIVERSAL) {
        this.universalView();
      } else if (this.item.type === ItemTypeConstants.TYPE_RAIDERS) {
        this.raidersView();
      } else if (this.item.type === ItemTypeConstants.TYPE_TRAVEL_IMAGE) {
        this.travelImageView();
      } else if (this.item.type === ItemTypeConstants.TYPE_TRAVEL_VIDEO) {
        this.videoView();
      } else if (this.item.type === ItemTypeConstants.TYPE_SCENE) {
        SceneView({ item: this.item });
      } else if (this.item.type === ItemTypeConstants.TYPE_HOTEL) {
        HotelView({ item: this.item });
      } else if (this.item.type === ItemTypeConstants.TYPE_RENT) {
        RentView({ item: this.item });
      }
    }
    .borderRadius(10)
  }

  // 点击是否喜欢
  setIsLike() {
    this.item.isLike = !this.item.isLike;
  }

  @Builder
  universalView() {
    Image(this.item.coverImage)
      .width($r('app.string.node_pool_full_percent'))
      .onClick(() => {
        this.setIsLike();
      })

    UniversalView({ item: this.item, isLike: this.item.isLike });
  }

  @Builder
  raidersView() {
    Column() {
      Stack({ alignContent: Alignment.BottomStart }) {
        Image(this.item.coverImage)
          .width($r('app.string.node_pool_full_percent'))

        Row() {
          Image(this.item.positionIcon)
            .width(12)
            .height(12)
            .margin({ left: 10 })
          Text(this.item.positionTitle)
            .fontSize(CommonConstants.TEXT_FONT_SMALL)
            .fontColor($r("app.color.node_pool_position_font_color"))
            .margin({ left: 5 })
        }
        .margin({ bottom: 6 })
        .align(Alignment.BottomStart)
      }
      .width($r('app.string.node_pool_full_percent'))
      .onClick(() => {
        this.setIsLike();
      })

      RaidersView({ item: this.item, isLike: this.item.isLike });
    };
  }

  @Builder
  travelImageView() {
    Column() {
      Stack({ alignContent: Alignment.BottomStart }) {
        Image(this.item.coverImage)
          .width($r('app.string.node_pool_full_percent'))

        Row() {
          Image($r('app.media.position_icon'))
            .width(12)
            .height(12)
            .margin({ left: 10 })
          Text(this.item.positionTitle)
            .fontSize(CommonConstants.TEXT_FONT_SMALL)
            .fontColor($r("app.color.node_pool_position_font_color"))
            .margin({ left: 5 })
        }
        .margin({ bottom: 6 })
        .align(Alignment.BottomStart)
      }
      .width($r('app.string.node_pool_full_percent'))
      .onClick(() => {
        this.setIsLike();
      })

      TravelImageView({ item: this.item, isLike: this.item.isLike });
    };
  }

  @Builder
  videoView() {
    Column() {
      Stack({ alignContent: Alignment.BottomStart }) {
        Stack({ alignContent: Alignment.TopEnd }) {
          Image(this.item.coverImage)
            .width($r('app.string.node_pool_full_percent'))
          Image($r('app.media.arrow_right_play'))
            .width(24)
            .height(24)
            .margin({ right: 10, top: 10 })
        }
        .width($r('app.string.node_pool_full_percent'))

        Row() {
          Image(this.item.positionIcon)
            .width(12)
            .height(12)
            .margin({ left: 10 })
          Text(this.item.positionTitle)
            .fontSize(CommonConstants.TEXT_FONT_SMALL)
            .fontColor($r("app.color.node_pool_position_font_color"))
            .margin({ left: 5 })
        }
        .margin({ bottom: 6 })
        .align(Alignment.BottomStart)
      }
      .width($r('app.string.node_pool_full_percent'))
      .onClick(() => {
        this.setIsLike();
      })

      VideoView({ item: this.item, isLike: this.item.isLike });
    }
  }
}
/*
 * Copyright (c) 2025 Huawei Device Co., Ltd.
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

import { AlbumInfo } from '../constants/MeidaInfo';

const ANIMATION_DURATION: number = 200;

@Component
export struct AlbumListView {
  @State albumList: Array<AlbumInfo> = [];
  // 相册列表点击事件
  albumItemClick: (albumInfo: AlbumInfo) => void = (albumInfo: AlbumInfo) => {
  }

  build() {
    Column() {
      List() {
        ForEach(this.albumList, (item: AlbumInfo) => {
          ListItem() {
            AlbumItemView({ album: item })
          }.onClick(() => {
            this.albumItemClick(item);
          })
        })
      }
    }
    // 设置转场动画
    .transition(TransitionEffect.move(TransitionEdge.BOTTOM).animation({ duration: ANIMATION_DURATION }))
    .width($r('app.string.custom_photo_picker_percent_100'))
    .height($r('app.string.custom_photo_picker_percent_100'))
  }
}

@Component
export struct AlbumItemView {
  @State album: AlbumInfo | undefined = undefined;

  build() {
    Row() {
      Image(this.album?.cover)
        .margin($r('app.integer.custom_photo_picker_size_6'))
        .height($r('app.integer.custom_photo_picker_size_60'))
        .width($r('app.integer.custom_photo_picker_size_60'))
        .borderRadius($r('app.integer.custom_photo_picker_size_10'))
      Column() {
        Text(this.album?.title)
          .fontColor(Color.White)
          .fontSize($r('app.integer.custom_photo_picker_size_16'))
          .margin({
            top: $r('app.integer.custom_photo_picker_size_8')
          })
        Text(this.album?.count.toString())
          .fontColor(Color.Grey)
          .fontSize($r('app.integer.custom_photo_picker_size_12'))
          .textAlign(TextAlign.Start)
          .margin({
            top: $r('app.integer.custom_photo_picker_size_6'),
            left: $r('app.integer.custom_photo_picker_size_4')
          })
      }.alignItems(HorizontalAlign.Start)
    }
    .width($r('app.string.custom_photo_picker_percent_100'))
  }
}
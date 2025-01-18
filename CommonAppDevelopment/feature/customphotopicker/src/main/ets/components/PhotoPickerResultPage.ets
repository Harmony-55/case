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
import { AlbumInfo, MediaInfo, PermissionResult } from '../constants/MeidaInfo';
import { MediaUtils } from '../utils/MediaUtils';
import { common } from '@kit.AbilityKit';
import { GridColumnCount, GridColumnGap, screenWidth } from '../constants/Constants';
import { MediaView } from './MediaView';
import { promptAction } from '@kit.ArkUI';
import { photoAccessHelper } from '@kit.MediaLibraryKit';

/**
 * 实现思路：
 * 1.申请读取图库媒体权限
 * 2.用户同意权限后，获取所有图库列表和相册列表
 * 3.显示图库列表
 * 4.用户选择相册时，根据选择的相册获取对应相册下的媒体列表
 * 5.选中相册中的媒体，将数据返回到首页
 */

@Entry
@Component
export struct PhotoPickerResultPage {
  // 是否显示自定义photoPicker
  @State showMediaView: boolean = false;
  // 媒体列表
  @State mediaList: Array<MediaInfo> = [];
  // 相册列表
  @State albumList: Array<AlbumInfo> = [];
  // 媒体列表item宽度
  @State itemWidth: number = 0;
  // 选中显示的媒体列表
  @State selectedMediaList: Array<Array<MediaInfo>> = [];
  private scroller: Scroller = new Scroller();

  async aboutToAppear(): Promise<void> {
    // 根据屏幕尺寸和Grid的列数、间隔获取item宽度，用于后续设置item的高度
    this.itemWidth = px2vp((screenWidth - (GridColumnCount + 1) * GridColumnGap) / GridColumnCount);
  }

  // 选择媒体结果监听
  selectMediaResultListener(selectedMedia: Array<MediaInfo>) {
    if (selectedMedia.length > 0) {
      this.selectedMediaList.push(selectedMedia);
      // 更新列表后滑动到最底部
      this.scroller.scrollToIndex(this.selectedMediaList.length - 1, false, ScrollAlign.END);
    }
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Row() {
        Text($r('app.string.custom_photo_picker_tips_main_page'))
          .padding({
            left: $r('app.integer.custom_photo_picker_size_6'),
            right: $r('app.integer.custom_photo_picker_size_6')
          })
          .width($r('app.string.custom_photo_picker_percent_85'))
          .fontSize($r('app.integer.custom_photo_picker_size_14'))
          .backgroundColor($r('app.color.custom_photo_picker_color_F7F7F7'))
          .borderRadius($r('app.integer.custom_photo_picker_size_10'))
          .height($r('app.integer.custom_photo_picker_size_40'))
          .textAlign(TextAlign.Center)
          .onClick(() => {
            promptAction.showToast({ message: $r('app.string.custom_photo_picker_tips_main_page') })
          })

        Image($r('app.media.icon_select_pic'))
          .id('id_select_pic')
          .onClick(async () => {
            // 获取媒体权限
            let permissionResult: PermissionResult =
              await MediaUtils.requestPermission(getContext(this) as common.UIAbilityContext)
            switch (permissionResult) {
              case PermissionResult.Agree:
                // 用户同意权限，显示媒体列表
                this.showMediaList();
                break;
              case PermissionResult.Disagree:
                // 用户拒绝权限，不做操作
                break;
              case PermissionResult.Retry:
                // 用户拒绝权限后重新申请权限
                let retryPermissionResult: PermissionResult =
                  await MediaUtils.requestPermissionOnSetting(getContext(this) as common.UIAbilityContext);
                // 如果用户同意权限，则显示媒体列表
                if (retryPermissionResult === PermissionResult.Agree) {
                  this.showMediaList();
                }
                break;
            }
          })
          .objectFit(ImageFit.Auto)
          .borderRadius($r('app.integer.custom_photo_picker_size_4'))
          .height($r('app.integer.custom_photo_picker_size_40'))
          .width($r('app.integer.custom_photo_picker_size_40'))
          .padding($r('app.integer.custom_photo_picker_size_6'))
          .margin({
            right: $r('app.integer.custom_photo_picker_size_12')
          })
      }.width($r('app.string.custom_photo_picker_percent_100'))
      .justifyContent(FlexAlign.SpaceBetween)
      .padding({
        left: $r('app.integer.custom_photo_picker_size_12')
      })
      .margin({
        bottom:$r('app.integer.custom_photo_picker_size_32')
      })

      List({ scroller: this.scroller }) {
        ForEach(this.selectedMediaList, (item: Array<MediaInfo>) => {
          ListItem() {
            MessageItemView({
              selectedMedia: item
            })
          }
          .margin({
            right: $r('app.integer.custom_photo_picker_size_10'),
            bottom: $r('app.integer.custom_photo_picker_size_10')
          })
          .padding({
            bottom: $r('app.integer.custom_photo_picker_size_10'),
            left: $r('app.integer.custom_photo_picker_size_10'),
            right: $r('app.integer.custom_photo_picker_size_10')
          })
          .width($r('app.string.custom_photo_picker_percent_70'))
          .backgroundColor(Color.White)
          .borderRadius($r('app.integer.custom_photo_picker_size_10'))
        }, (index: number) => index + "_" + Date.now())
      }
      .alignListItem(ListItemAlign.End)
      .backgroundColor($r('app.color.custom_photo_picker_color_E7E7E7'))
      .height($r('app.string.custom_photo_picker_percent_90'))
      .width($r('app.string.custom_photo_picker_percent_100'))
      .padding({
        top: $r('app.integer.custom_photo_picker_size_10')
      })
      .margin({
        bottom: $r('app.integer.custom_photo_picker_size_82')
      })

      if (this.showMediaView) {
        MediaView({
          mediaList: this.mediaList,
          showMedia: this.showMediaView,
          itemWidth: this.itemWidth,
          albumList: this.albumList,
          selectMediaListResultListener: (selectedMedia: Array<MediaInfo>) => {
            // 设置选择媒体结果监听
            this.selectMediaResultListener(selectedMedia);
          }
        })
      }
    }
    .backgroundColor(Color.White)
    .height($r('app.string.custom_photo_picker_percent_100'))
    .width($r('app.string.custom_photo_picker_percent_100'))
  }

  // 显示媒体列表
  async showMediaList() {
    this.mediaList = [];
    // 获取媒体列表
    this.mediaList = await MediaUtils.getMediaList();
    this.albumList = [];
    // 获取相册列表
    this.albumList = await MediaUtils.getAlbumList();

    if (this.mediaList.length > 0) {
      // 如果媒体列表不为空，则设置媒体列表中第一张图/视频的缩略图为封面
      this.albumList[0].cover = await this.mediaList[0].info?.getThumbnail();
    } else {
      // 如果媒体列表是空的，则设置默认封面图片
      this.albumList[0].cover = $r('app.media.no_thumb');
    }
    this.albumList[0].count = await this.mediaList.length;
    this.showMediaView = true;
  }
}

@Component
struct MessageItemView {
  @State selectedMedia: MediaInfo[] | undefined = undefined;

  build() {
    Column() {
      ForEach(this.selectedMedia, (mediaInfo: MediaInfo) => {
        if (mediaInfo.info?.photoType === photoAccessHelper.PhotoType.VIDEO) {
          Video({ src: mediaInfo.info?.uri })
            .height($r('app.integer.custom_photo_picker_size_200'))
            .margin({
              top: $r('app.integer.custom_photo_picker_size_10')
            })
        } else {
          Image(mediaInfo.info?.uri)
            .height($r('app.integer.custom_photo_picker_size_200'))
            .margin({
              top: $r('app.integer.custom_photo_picker_size_10')
            })
        }
      })
    }
  }
}
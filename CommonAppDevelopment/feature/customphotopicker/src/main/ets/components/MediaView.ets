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

import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { image } from '@kit.ImageKit';
import { promptAction } from '@kit.ArkUI';
import { AlbumInfo, MediaInfo } from '../constants/MeidaInfo';
import { AlbumListView } from './AlbumView';
import { GridColumnCount, GridColumnGap, GridRowGap } from '../constants/Constants';
import { MediaUtils } from '../utils/MediaUtils';
import { resourceManager } from '@kit.LocalizationKit';

const ANIMATION_DURATION: number = 300;

@Component
export struct MediaView {
  // 媒体列表
  @State mediaList: Array<MediaInfo> = [];
  // 相册列表
  @State albumList: Array<AlbumInfo> = [];
  // 是否显示媒体列表
  @Link showMedia: boolean;
  // 是否显示相册
  @State showAlbum: boolean = false;
  // 媒体item宽度
  itemWidth: number = 0;
  // 是否使用原图
  @State isOriginPic: boolean = false;
  // Grid的滑动监听
  private scroller: Scroller = new Scroller();
  // 被选中的媒体列表
  @State selectedMediaList: Array<MediaInfo> = [];
  // 是否有被选中的媒体
  @State hasSelectedMedia: boolean = false;
  // 被选中的相册名称
  @State selectedAlbumName: string = '最近项目';
  // 获取被选中的媒体
  selectMediaListResultListener: (result: Array<MediaInfo>) => void = (result: Array<MediaInfo>) => {
  };

  aboutToAppear(): void {
    // 默认滑动到底部
    this.scroller.scrollToIndex(this.albumList.length);
  }

  build() {
    RelativeContainer() {
      Text($r('app.string.custom_photo_picker_cancel'))
        .onClick(() => {
          // 隐藏媒体列表
          this.showMedia = false;
        })
        .fontColor(Color.White)
        .padding({
          top: $r('app.integer.custom_photo_picker_size_6'),
          bottom: $r('app.integer.custom_photo_picker_size_6'),
          left: $r('app.integer.custom_photo_picker_size_12'),
          right: $r('app.integer.custom_photo_picker_size_12')
        })
        .alignRules({
          top: { anchor: "__container__", align: VerticalAlign.Top },
          left: { anchor: "__container__", align: HorizontalAlign.Start }
        })
        .id('id_text_cancel')

      Text() {
        Span(this.selectedAlbumName)
        ImageSpan(this.showAlbum ? $r('app.media.arrow_white_up_1') : $r('app.media.arrow_white_down_1'))
          .width($r('app.integer.custom_photo_picker_size_16'))
          .height($r('app.integer.custom_photo_picker_size_16'))
          .alignSelf(ItemAlign.Center)
      }
      .fontColor(Color.White)
      .textAlign(TextAlign.Center)
      .padding({
        top: $r('app.integer.custom_photo_picker_size_6'),
        bottom: $r('app.integer.custom_photo_picker_size_6')
      })
      .onClick(async () => {
        // 显示相册列表
        this.showAlbum = !this.showAlbum;
      })
      .alignRules({
        top: { anchor: "__container__", align: VerticalAlign.Top },
        middle: { anchor: "__container__", align: HorizontalAlign.Center }
      })
      .id('id_text_albums')

      Column() {
        Row() {
          Text($r('app.string.custom_photo_picker_preview'))
            .enabled(this.hasSelectedMedia)
            .padding($r('app.integer.custom_photo_picker_size_10'))
            .fontColor(this.hasSelectedMedia ? Color.White : $r('app.color.custom_photo_picker_color_F7F7F7'))
            .onClick(() => {
              // TODO：进入图片预览页面，可接入ImageViewer案例或者使用三方库进行预览
              promptAction.showToast({ message: $r('app.string.custom_photo_picker_preview') })
            })
          Flex({ alignItems: ItemAlign.Center }) {
            Checkbox()
              .select(this.isOriginPic)
              .onChange((isSelected: boolean) => {
                promptAction.showToast({
                  message: isSelected ? $r('app.string.custom_photo_picker_use_origin_image') :
                  $r('app.string.custom_photo_picker_unuse_origin_image')
                })
              })
            Text($r('app.string.custom_photo_picker_origin_image'))
              .fontColor(this.hasSelectedMedia ? Color.White : $r('app.color.custom_photo_picker_color_F7F7F7'))
          }.onClick(() => {
            // 选择是否发送原图
            this.isOriginPic = !this.isOriginPic;
            promptAction.showToast({
              message: this.isOriginPic ? $r('app.string.custom_photo_picker_use_origin_image') :
              $r('app.string.custom_photo_picker_unuse_origin_image')
            })
          })
          .enabled(this.hasSelectedMedia)
          .width($r('app.integer.custom_photo_picker_size_72'))

        }.width($r('app.string.custom_photo_picker_percent_100'))
        .justifyContent(FlexAlign.Start)
        .alignItems(VerticalAlign.Center)

        Row() {
          Text($r('app.string.custom_photo_picker_send_with_text'))
            .fontColor(this.hasSelectedMedia ? Color.Black : $r('app.color.custom_photo_picker_color_66ffffff'))
            .enabled(this.hasSelectedMedia)
            .textAlign(TextAlign.Center)
            .borderRadius($r('app.integer.custom_photo_picker_size_6'))
            .backgroundColor(this.hasSelectedMedia ? Color.White : $r('app.color.custom_photo_picker_color_39393B'))
            .layoutWeight(1)
            .height($r('app.string.custom_photo_picker_percent_100'))
            .onClick(() => {
              // TODO:进入富文本编辑器，并将选择图片列表传入编辑器进行编辑；可使用RichEditor组件开发富文本编辑器，对图片和文字进行编辑
              promptAction.showToast({ message: "功能开发中", showMode: promptAction.ToastShowMode.TOP_MOST });
            })
          Text('发送' + (this.selectedMediaList.length > 0 ? `(${this.selectedMediaList.length})` : ""))
            .border({
              radius: $r('app.integer.custom_photo_picker_size_6')
            })
            .fontColor(this.hasSelectedMedia ? Color.White : $r('app.color.custom_photo_picker_color_718FB3'))
            .backgroundColor(this.hasSelectedMedia ? $r('app.color.custom_photo_picker_color_377DF6') :
            $r('app.color.custom_photo_picker_color_204885'))
            .layoutWeight(1)
            .margin({
              left: $r('app.integer.custom_photo_picker_size_6')
            })
            .textAlign(TextAlign.Center)
            .height($r('app.string.custom_photo_picker_percent_100'))
            .onClick(() => {
              // 隐藏媒体列表，并将选中的媒体列表返回给前一个页面
              this.showMedia = false;
              this.selectMediaListResultListener(this.getSelectedMedia());
            })
            .enabled(this.hasSelectedMedia)
        }
        .height($r('app.integer.custom_photo_picker_size_40'))
        .padding({
          left: $r('app.integer.custom_photo_picker_size_10'),
          right: $r('app.integer.custom_photo_picker_size_10')
        })
      }
      .padding({
        bottom: $r('app.integer.custom_photo_picker_size_32')
      })
      .height($r('app.string.custom_photo_picker_percent_15'))
      .alignRules({
        bottom: { anchor: "__container__", align: VerticalAlign.Bottom },
        left: { anchor: "__container__", align: HorizontalAlign.Start },
        right: { anchor: "__container__", align: HorizontalAlign.End }
      })
      .id('id_column_bottom')

      Grid(this.scroller) {
        ForEach(this.mediaList, (item: MediaInfo, index: number) => {
          GridItem() {
            MediaViewItem({
              mediaItem: item, onSelectedChange: (selected: boolean) => {
                // 当媒体被选中/取消选中时，更新选中状态以及被选中时的序号
                // 被选中时，序号就是当前被选中列表的数量
                // 取消选中时，当前item的序号重置，大于当前item的序号-1，小于当前item的序号不变
                if (selected) {
                  this.selectedMediaList.push(item);
                  item.selectedNumber = this.selectedMediaList.length;
                } else {
                  this.selectedMediaList.splice(this.selectedMediaList.lastIndexOf(item), 1);
                  let selectedIndex: number = item.selectedNumber;
                  this.selectedMediaList.forEach((mediaInfo: MediaInfo) => {
                    if (mediaInfo.selectedNumber > selectedIndex) {
                      mediaInfo.selectedNumber--;
                    }
                  })
                  item.selectedNumber = -1;
                }
                // 当前是否有选中的媒体，用于判断页面下方的发送、预览、原图等按钮是否可以用
                this.hasSelectedMedia = this.selectedMediaList.length > 0;
              }
            })
          }.height(this.itemWidth)
        }, (item: MediaInfo, index: number) => item.info?.displayName + '_' + index)
      }
      .columnsGap(GridColumnGap)
      .rowsGap(GridRowGap)
      .columnsTemplate('1fr '.repeat(GridColumnCount))
      .backgroundColor(Color.Black)
      .alignRules({
        top: { anchor: "id_text_albums", align: VerticalAlign.Bottom },
        left: { anchor: "__container__", align: HorizontalAlign.Start },
        right: { anchor: "__container__", align: HorizontalAlign.End },
        bottom: { anchor: "id_column_bottom", align: VerticalAlign.Top }
      })
      .id('id_grid_media')

      if (this.showAlbum) {
        Column() {
          AlbumListView({
            albumList: this.albumList, albumItemClick: async (album: AlbumInfo) => {
              this.selectedAlbumName = album.title;
              this.selectedMediaList.forEach((mediaInfo: MediaInfo) => {
                // 当切换相册时，重置所有媒体的选中状态
                mediaInfo.selectedNumber = -1;
                mediaInfo.isSelected = false;
              })
              this.selectedMediaList = [];
              this.mediaList = [];
              // 更新当前相册下的媒体列表
              this.mediaList = await MediaUtils.getMediaList(album.info);
              this.showAlbum = false;
            }
          })
        }
        .transition(TransitionEffect.move(TransitionEdge.BOTTOM).animation({ duration: ANIMATION_DURATION }))
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
        .backgroundColor(Color.Black)
        .width($r('app.string.custom_photo_picker_percent_100'))
        .alignRules({
          top: { anchor: "id_text_albums", align: VerticalAlign.Bottom },
          left: { anchor: "__container__", align: HorizontalAlign.Start },
          right: { anchor: "__container__", align: HorizontalAlign.End },
          bottom: { anchor: "__container__", align: VerticalAlign.Bottom }
        })
        .id('id_column_album')
      }

    }
    .backgroundColor($r('app.color.custom_photo_picker_color_474447'))
    .transition(TransitionEffect.move(TransitionEdge.BOTTOM).animation({ duration: ANIMATION_DURATION }))
    // 设置顶部绘制延伸到状态栏
    .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.KEYBOARD], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .height($r('app.string.custom_photo_picker_percent_100'))
    .width($r('app.string.custom_photo_picker_percent_100'))

  }

  getSelectedMedia(): Array<MediaInfo> {
    return this.selectedMediaList;
  }
}

@Component
export struct MediaViewItem {
  @ObjectLink mediaItem: MediaInfo;
  @State imagePixelMap: image.PixelMap | undefined = undefined;
  @State time: string = "";
  onSelectedChange: (isSelected: boolean, mediaItem: MediaInfo) => void =
    (isSelected: boolean, mediaItem: MediaInfo) => {
    };

  async aboutToAppear(): Promise<void> {
    // 获取当前媒体的缩略图
    this.imagePixelMap = await this.mediaItem.info?.getThumbnail();
    if (this.mediaItem.info?.photoType === photoAccessHelper.PhotoType.VIDEO) {
      // 如果是视频类型，需要将时间转换为hh:mm:ss格式
      this.time =
        this.formatTime(Math.floor((this.mediaItem.info?.get(photoAccessHelper.PhotoKeys.DURATION) as number) /
          1000));
    }
  }

  /**
   * 进行时间格式转换
   * @param seconds 需要转换的时间，单位：秒
   * @returns 返回转换后的时间字符串
   */
  formatTime(seconds: number): string {
    const hours = Math.floor(seconds / 3600);
    const minutes = Math.floor((seconds % 3600) / 60);
    const secs = seconds % 60;
    if (hours > 0) {
      return `${String(hours).padStart(2, '0')}:${String(minutes).padStart(2, '0')}:${String(secs).padStart(2, '0')}`;
    } else {
      return `${String(minutes).padStart(2, '0')}:${String(secs).padStart(2, '0')}`;
    }
  }

  async build() {
    RelativeContainer() {
      Image(this.imagePixelMap)
        .alignRules({
          top: { anchor: "__container__", align: VerticalAlign.Top },
          left: { anchor: "__container__", align: HorizontalAlign.Start },
          right: { anchor: "__container__", align: HorizontalAlign.End }
        })
        .onClick(() => {
          // TODO：点击媒体时进行预览，可使用ImageView案例进行图片预览，视频预览可添加Video组件进行预览
          promptAction.showToast({ message: $r('app.string.custom_photo_picker_preview_image') })
        })
        .id('id_media_image')
      Text(this.mediaItem.isSelected ? this.mediaItem.selectedNumber.toString() : "")
        .borderWidth(this.mediaItem.isSelected ? 0 : 1)
        .borderColor(Color.White)
        .backgroundColor(this.mediaItem.isSelected ? $r('app.color.custom_photo_picker_color_377DF6') :
        $r('app.color.custom_photo_picker_color_44000000'))
        .height($r('app.integer.custom_photo_picker_size_20'))
        .width($r('app.integer.custom_photo_picker_size_20'))
        .textAlign(TextAlign.Center)
        .fontColor(Color.White)
        .borderRadius($r('app.integer.custom_photo_picker_size_12'))
        .margin({
          top: $r('app.integer.custom_photo_picker_size_4'),
          right: $r('app.integer.custom_photo_picker_size_4')
        })
        .alignRules({
          right: { anchor: "__container__", align: HorizontalAlign.End },
          top: { anchor: "__container__", align: VerticalAlign.Top }
        })
        .onClick(() => {
          // 更新媒体选中状态
          this.mediaItem.isSelected = !this.mediaItem.isSelected;
          this.onSelectedChange(this.mediaItem.isSelected, this.mediaItem);
        })
        .id('id_media_select')

      if (this.mediaItem.info?.photoType === photoAccessHelper.PhotoType.VIDEO ||
      this.mediaItem.info?.displayName.toLowerCase().endsWith(".gif")) {
        Line()
          .alignRules({
            bottom: { anchor: "__container__", align: VerticalAlign.Bottom },
            right: { anchor: "__container__", align: HorizontalAlign.End },
            left: { anchor: "__container__", align: HorizontalAlign.Start }
          })
          .backgroundColor(Color.Black)
          .opacity(0.7)
          .height($r('app.integer.custom_photo_picker_size_26'))
          .margin({
            bottom: $r('app.integer.custom_photo_picker_size_1')
          })
          .id('id_media_line')

        Image(this.mediaItem.info?.photoType === photoAccessHelper.PhotoType.VIDEO ? $r('app.media.video_fill') :
        $r('app.media.icon_gif'))
          .alignRules({
            bottom: { anchor: "id_media_line", align: VerticalAlign.Bottom },
            top: { anchor: "id_media_line", align: VerticalAlign.Top },
            left: { anchor: "id_media_line", align: HorizontalAlign.Start }
          })
          .objectFit(ImageFit.Auto)
          .alignSelf(ItemAlign.Start)
          .height($r('app.integer.custom_photo_picker_size_20'))
          .width($r('app.integer.custom_photo_picker_size_20'))
          .margin({
            left: $r('app.integer.custom_photo_picker_size_6')
          })
          .id('id_media_icon')
        Text(this.time)
          .alignRules({
            bottom: { anchor: "id_media_line", align: VerticalAlign.Bottom },
            top: { anchor: "id_media_line", align: VerticalAlign.Top },
            right: { anchor: "id_media_line", align: HorizontalAlign.End }
          })
          .fontColor(Color.White)
          .fontSize($r('app.integer.custom_photo_picker_size_12'))
          .textAlign(TextAlign.End)
          .margin({
            right: $r('app.integer.custom_photo_picker_size_6')
          })
          .id('id_media_time')
      }
    }
  }
}
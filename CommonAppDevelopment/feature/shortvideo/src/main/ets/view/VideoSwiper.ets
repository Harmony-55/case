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

import { Side } from './Side';
import { Namenew } from './Side';
import { BasicDataSource } from '../model/BasicDataSource';
import { VideoData } from '../model/DataModel';

let videoIndex: number = 0;

@Component
export struct VideoSwiper {
  private swiperController: SwiperController = new SwiperController();
  controller: VideoController = new VideoController();
  @State playBoo: boolean = true; // 是否为播放状态
  @State ind: number = 0;
  @State videoUpdata: number = 0;
  private data: VideoNew = new VideoNew();
  videoData: Array<VideoData> = [
    {
      video: $r('app.media.video1'),
      name: '@北大是只猫',
      des: '欢迎来到霍格莫德村',
      time: '2024-1-3 14:52',
      controller: this.controller,
      auto: true,
      head: $r('app.media.photo33'),
      likeCount: '1234',
      commentCount: '2234',
      favoriteCount : '3234',
      shareCount: '4234',
      mus: '猫长藓要多晒太阳',
      play: true,
      start: true,
      idx: 0,
      duration: 3
    },
    {
      video: $r('app.media.video2'),
      name: '@谭 雪',
      des: '#栈桥',
      time: '2024-1-2 10:52',
      controller: this.controller,
      auto: true,
      head: $r('app.media.photo35'),
      likeCount: '7890',
      commentCount: '8890',
      favoriteCount : '9990',
      shareCount: '9991',
      mus: '栈桥海鸥',
      play: true,
      start: true,
      idx: 1,
      duration: 3
    },
    {
      video: $r('app.media.video3'),
      name: '@刘格格',
      des: '生活不止眼前的苟且，还有诗和远方',
      time: '2024-1-2 16:03',
      controller: this.controller,
      auto: true,
      head: $r('app.media.photo37'),
      likeCount: '4567',
      commentCount: '5567',
      favoriteCount : '6667',
      shareCount: '7667',
      mus: '社恐',
      play: true,
      start: true,
      idx: 2,
      duration: 3
    }
  ]

  onPageShow() {
    this.data.getData(this.ind).controller.start();
  }

  onPageHide() {
    this.data.getData(this.ind).controller.pause();
  }

  aboutToAppear() {
    if (videoIndex) {
      this.ind = videoIndex;
    }
    for (let i = 0; i < this.videoData.length; i++) {
      this.data.pushData(this.videoData[i]);
    }
  }

  build() {
    Column() {
      Swiper(this.swiperController) {
        LazyForEach(this.data, (item: VideoData, index: number) => {
          Stack({ alignContent: Alignment.Center }) {
            Stack({ alignContent: Alignment.BottomStart }) {
              Stack({ alignContent: Alignment.BottomEnd }) {
                Video({
                  src: item.video,
                  controller: item.controller
                })
                  .width('100%')
                  .height('100%')
                  .objectFit(ImageFit.Contain)
                  .loop(true)
                  .autoPlay(item.auto)
                  .controls(false) // 控制视频播放的控制栏是否显示
                  .onPrepared((e) => {
                    item.controller.start();
                  })
                  .onStart(() => {
                    item.play = true;
                    this.playBoo = this.data.getData(this.ind).play;
                  })
                  .onPause(() => {
                    item.play = false;
                    this.playBoo = this.data.getData(this.ind).play;
                  })
                  .onUpdate((e) => {
                    this.videoUpdata = e.time;
                  })
                  .onClick(() => {
                    if (item.play) {
                      item.controller.pause();
                    } else {
                      item.controller.start();
                    }
                  })
                  .onVisibleAreaChange([0.0, 1.0], (isVisisble: boolean, currentRatio: number) => {
                    if (isVisisble && currentRatio >= 1.0) {
                      item.controller.start()
                    }
                  })
                Side({
                  head: item.head,
                  likeCount: item.likeCount,
                  commentCount: item.commentCount,
                  favoriteCount : item.favoriteCount ,
                  shareCount: item.shareCount,
                  idx: item.idx
                })

              }.width('100%').height('100%').padding($r('app.integer.stack_padding'))

              Namenew({ nam: item.name, new: item.des, mus: item.mus, time: item.time })
                .margin({bottom:$r('app.integer.namenew_margin_bottom')})
              Row() {
                Row() {
                  Image($r('app.media.ic_public_upgrade_filled'))
                    .height($r('app.integer.upgrade_icon_size'))
                    .width($r('app.integer.upgrade_icon_size'))
                  Text($r('app.string.upgrade_hot'))
                    .fontSize($r('app.integer.upgrade_text_font_size'))
                    .fontColor($r('app.color.up_color'))
                  Text(' · ' + item.mus)
                    .fontSize($r('app.integer.mus_font_size'))
                    .maxLines(1)
                    .width(item.mus.length * 12)
                    .fontColor(Color.White)
                    .height($r('app.integer.mus_height'))
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .layoutWeight(1)
                }
                .width('66%')

                Row() {
                  Divider()
                    .vertical(true)
                    .color(Color.White)
                    .strokeWidth(1)
                    .height($r('app.integer.upgrade_text_font_size'))
                    .margin({ left: $r('app.integer.upgrade_margin'), right: $r('app.integer.upgrade_margin') })
                  Text($r('app.string.online_people'))
                    .fontSize($r('app.integer.mus_font_size'))
                    .fontColor(Color.White)
                  Image($r('app.media.ic_arrow_right'))
                    .width($r('app.integer.upgrade_text_font_size'))
                }
                .layoutWeight(1)
                .justifyContent(FlexAlign.End)
              }
              .width('100%')
              .height($r('app.integer.upgrade_height'))
              .backgroundColor(Color.Gray)
              .opacity($r('app.float.fabulous_opacity'))
              .padding({ left: $r('app.integer.upgrade_padding'), right: $r('app.integer.upgrade_padding') })
              .justifyContent(FlexAlign.Start)

              Progress({ value: this.videoUpdata, style: ProgressStyle.Linear, total: item.duration })
                .width('100%')
                .color(Color.White)
                .height($r('app.integer.progress_height'))
                .margin({ bottom: $r('app.integer.progress_margin_bottom') })
                .backgroundColor(Color.Gray)

            }.width('100%').height('100%').padding(0)

            if (!this.playBoo) {
              Image($r('app.media.pau')).height($r('app.integer.play_icon_size')).width($r('app.integer.play_icon_size'))
                .onClick(() => {
                  item.controller.start();
                  item.play = true;
                  this.playBoo = true;
                })
            }
          }.width('100%').height('100%').padding($r('app.integer.stack_padding'))

        }, (item: VideoData) => JSON.stringify(item))
      }
      .index(videoIndex)
      .width('100%')
      .height('100%')
      .autoPlay(false)
      .indicator(false)
      .loop(true)
      .duration(200)
      .cachedCount(0)
      .vertical(true)
      .itemSpace(0)
      .curve(Curve.Linear)
      .onChange((index) => {
        this.ind = index;
        this.playBoo = true;
        videoIndex = index;
      })
    }
    .width('100%')
    .height('100%')
  }
}

class VideoNew extends BasicDataSource {
  videoNew: Array<VideoData> = [];

  // // 获取数组长度
  public totalCount(): number {
    return this.videoNew.length;
  }

  // 获取指定索引数据
  public getData(index: number): VideoData {
    return this.videoNew[index];
  }

  // 改变单个数据
  public addData(index: number, data: VideoData): void {
    this.videoNew.splice(index, 0, data);
    this.notifyDataAdd(index);
  }

  // 添加数据
  public pushData(data: VideoData): void {
    this.videoNew.push(data);
    this.notifyDataAdd(this.videoNew.length - 1);
  }
}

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

import Constants from '../model/Constants';
import { AnimationInfo } from '../model/AnimationInfo';
import { AnimatorResult } from '@ohos.animator';

// tabBar信息类
class TabBarInfo {
  imageUri: Resource; // tabBar未被选中时显示的图片资源
  selectedImageUri: Resource; // tabBar被选中时显示的图片资源
  name: Resource; // tabBar页签名

  constructor(imageUri: Resource, selectedImageUri: Resource, name: Resource) {
    this.imageUri = imageUri;
    this.selectedImageUri = selectedImageUri;
    this.name = name;
  }
}

// tabBar数据
const TAB_BAR_DATA: Array<TabBarInfo> = [
  new TabBarInfo($r('app.media.miniplayeranimation_home'), $r('app.media.miniplayeranimation_home_selected'), $r('app.string.mini_player_animation_home')),
  new TabBarInfo($r('app.media.miniplayeranimation_rank'), $r('app.media.miniplayeranimation_rank_selected'), $r('app.string.mini_player_animation_rank')),
  new TabBarInfo($r('app.media.miniplayeranimation_user'), $r('app.media.miniplayeranimation_user_selected'), $r('app.string.mini_player_animation_user'))
];

// 首页
@Component
export struct HomePage {
  private controller: TabsController = new TabsController();
  // Tabs当前页index
  @State currentIndex: number = 0;
  // 动画相关参数类
  @ObjectLink animationInfo: AnimationInfo;
  // 动画对象
  @Link animatorObject: AnimatorResult;

  // 获取tabBar选中和未选中时的图片
  getTabBarImage(index: number): Resource {
    if (this.currentIndex === index) {
      return TAB_BAR_DATA[index].selectedImageUri;
    }
    return TAB_BAR_DATA[index].imageUri;
  }

  // 自定义TabBar
  @Builder
  tabBarBuilder(index: number) {
    Column() {
      Image(this.getTabBarImage(index))
        .width($r('app.float.mini_player_animation_image_size'))
        .height($r('app.float.mini_player_animation_image_size'))
        .objectFit(ImageFit.Contain)
      Text(TAB_BAR_DATA[index].name)
        .fontSize($r('app.float.mini_player_animation_tab_bar_font_size'))
        .opacity(this.currentIndex === index ? $r('app.float.mini_player_animation_select_tab_bar_opacity') : $r('app.float.mini_player_animation_not_select_tab_bar_opacity'))
        .fontWeight(this.currentIndex === index ? Constants.SELECTED_FONT_WEIGHT : Constants.NOT_SELECTED_FONT_WEIGHT)
        .fontColor(this.currentIndex === index ? Color.Red : Color.Black)
    }
    .justifyContent(FlexAlign.Center)
    .width($r('app.string.mini_player_animation_full_size'))
    .height($r('app.string.mini_player_animation_full_size'))
  }

  // 自定义Mini条
  @Builder
  miniPlayer() {
    Row() {
      // 下面Image为实际显示的Mini歌曲封面图。而Mini条上歌曲封面一镜到底动画用的是另一张图，只在Mini条展开动画开始时显示，动画结束后隐藏。
      Image($r('app.media.miniplayeranimation_music_cover'))
        .height(Constants.MINI_IMG_SIZE)
        .width(Constants.MINI_IMG_SIZE)
        .borderRadius(Constants.MINI_IMG_RADIUS)
        .opacity(this.animationInfo.miniImgOpacity)
        .margin({
          left: Constants.MINI_IMG_MARGIN_LEFT,
          right: $r('app.float.mini_player_animation_offset')
        })
      Column() {
        Text($r('app.string.mini_player_animation_song_name'))
          .fontSize($r('app.float.mini_player_animation_singer_font_size'))
        Text($r('app.string.mini_player_animation_singer'))
          .fontSize($r('app.float.mini_player_animation_font_size'))
          .opacity($r('app.float.mini_player_animation_song_opacity'))
      }

      Blank()
      Image($r('app.media.miniplayeranimation_pause'))
        .width($r('app.float.mini_player_animation_pause_image_size'))
        .height($r('app.float.mini_player_animation_pause_image_size'))
        .margin({ right: $r('app.float.mini_player_animation_margin_right') })
        .onClick(() => {
          AlertDialog.show({
            message: $r('app.string.mini_player_animation_prompt_info'),
            alignment: DialogAlignment.Center
          });
        })
      Image($r('app.media.miniplayeranimation_next'))
        .width($r('app.float.mini_player_animation_image_size'))
        .height($r('app.float.mini_player_animation_image_size'))
        .margin({ right: $r('app.float.mini_player_animation_margin_right') })
        .onClick(() => {
          AlertDialog.show({
            message: $r('app.string.mini_player_animation_prompt_info'),
            alignment: DialogAlignment.Center
          });
        })
      Image($r('app.media.miniplayeranimation_music_list'))
        .width($r('app.float.mini_player_animation_image_size'))
        .height($r('app.float.mini_player_animation_image_size'))
        .onClick(() => {
          AlertDialog.show({
            message: $r('app.string.mini_player_animation_prompt_info'),
            alignment: DialogAlignment.Center
          });
        })
    }
    .width($r('app.string.mini_player_animation_full_size'))
    .height(Constants.MINI_HEIGHT + this.animationInfo.miniChangeHeight)
    .backgroundColor($r('app.color.mini_player_animation_bg'))
    .opacity(this.animationInfo.miniPlayerOpacity)
    .padding({
      right: $r('app.float.mini_player_animation_offset')
    })
    // Mini条Y轴位置=屏幕高度-Mini条高度-TabBar高度-底部非安全区域高度-顶部非安全区域高度-Mini条一镜到底动画过程中实时偏移的距离
    .position({
      y: this.animationInfo.screenHeight - Constants.MINI_HEIGHT - Constants.BAR_HEIGHT - this.animationInfo.bottomUnsafeHeight - this.animationInfo.topUnsafeHeight - this.animationInfo.miniImgOffsetY
    })
    .onClick(() => {
      if (this.animatorObject) {
        // 计算Mini条距离屏幕底部的高度（Mini条高度+TabBar高度+底部非安全区域高度（导航栏高度））
        this.animationInfo.miniDistanceToBottom = Constants.MINI_HEIGHT + Constants.BAR_HEIGHT + this.animationInfo.bottomUnsafeHeight;
        // Mini条实际歌曲封面的透明度
        this.animationInfo.miniImgOpacity = 0;
        // 用于动画的Mini条歌曲封面的透明度
        this.animationInfo.miniImgAnimateOpacity = 1;
        // TODO 知识点：通过play()启动动画。
        // 启动动画。这里为展开动画。
        this.animatorObject.play();
        this.animationInfo.isAnimating = true;
      }
    })
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, index: this.currentIndex, controller: this.controller }) {
        TabContent() {
          Column() {
            // 首页背景图
            Image($r('app.media.miniplayeranimation_bg'))
              .layoutWeight(Constants.LAYOUT_WEIGHT)
              .width($r('app.string.mini_player_animation_full_size'))
              .height($r('app.string.mini_player_animation_full_size'))
            // Mini条
            this.miniPlayer()
          }
          .width($r('app.string.mini_player_animation_full_size'))
          .height($r('app.string.mini_player_animation_full_size'))
        }
        .tabBar(this.tabBarBuilder(Constants.TAB_BAR_HOME_INDEX))

        TabContent() {
          Text($r('app.string.mini_player_animation_prompt_info'))
            .width($r('app.string.mini_player_animation_full_size'))
            .height($r('app.string.mini_player_animation_full_size'))
            .textAlign(TextAlign.Center)
        }
        .tabBar(this.tabBarBuilder(Constants.TAB_BAR_RANK_INDEX))

        TabContent() {
          Text($r('app.string.mini_player_animation_prompt_info'))
            .width($r('app.string.mini_player_animation_full_size'))
            .height($r('app.string.mini_player_animation_full_size'))
            .textAlign(TextAlign.Center)
        }
        .tabBar(this.tabBarBuilder(Constants.TAB_BAR_USER_INDEX))
      }
      .vertical(false)
      .scrollable(false)
      .barHeight(Constants.BAR_HEIGHT)
      .height($r('app.string.mini_player_animation_full_size'))
      .onChange((index: number) => {
        this.currentIndex = index; // Tab页签切换后更新currentIndex
      })
    }
    .width($r('app.string.mini_player_animation_full_size'))
    .height($r('app.string.mini_player_animation_full_size'))
  }
}
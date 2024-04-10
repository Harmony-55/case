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
import { CONFIGURATION, STRINGCONFIGURATION } from '../common/Constants';
import { promptAction } from '@kit.ArkUI';

// 展示视频播放界面右侧用户头像、视频评论数量、收藏数量、分享数量、作者是否被用户关注等信息
@Component
export struct Side {
  private head: Resource = $r("app.media.tabcontentoverflow_head_image"); // 头像
  @State likeCount: number = 1234; // 点赞数量
  @State commentCount: number = 2234; // 评论数量
  @State favoriteCount: number = 3234; // 收藏数量
  @State isFocus: boolean = false; // 是否关注
  @State isLike: boolean = false; // 是否点赞
  @State isFavorite: boolean = false; // 是否收藏

  // 点击点赞按钮的回调函数
  private changeLikeCount() {
    if (!this.isLike) {
      this.likeCount++;
    } else {
      this.likeCount--;
    }
    animateTo({ duration: CONFIGURATION.TABCONTENTOVERFLOWDURATION, curve: Curve.EaseInOut }, () => {
      this.isLike = !this.isLike;
    })
  }

  // 点击收藏按钮的回调函数
  private changeFavoriteCount() {
    if (!this.isFavorite) {
      this.favoriteCount++;
    } else {
      this.favoriteCount--;
    }
    animateTo({ duration: CONFIGURATION.TABCONTENTOVERFLOWDURATION, curve: Curve.EaseInOut }, () => {
      this.isFavorite = !this.isFavorite;
    })
  }

  // 点击未开发功能按钮弹出提示函数
  private showPromptAction() {
    promptAction.showToast({
      message: $r('app.string.tabcontentoverflow_toast_message'),
      duration: CONFIGURATION.TABCONTENTOVERFLOWDURATION
    });
  }

  /**
   * TODO: 高性能知识点: 界面嵌套带来了渲染和计算的大量开销，造成性能的衰退。使用扁平化布局优化嵌套层级，建议采用相对布局RelativeContainer进行扁平化布局，有效减少容器的嵌套层级，减少组件的创建时间。
   * 优化布局性能:https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/reduce-view-nesting-levels.md#%E4%BC%98%E5%8C%96%E5%B8%83%E5%B1%80%E6%80%A7%E8%83%BD
   */
  build() {
    RelativeContainer() {
      Image(this.head)
        .width($r('app.integer.tabcontentoverflow_head_image_width'))
        .height($r('app.integer.tabcontentoverflow_head_image_height'))
        .borderRadius(CONFIGURATION.TABCONTENTOVERFLOWHEADIMAGEBORDERRADIUS)
        .border({
          width: $r('app.integer.tabcontentoverflow_head_image_border_width'),
          color: Color.White
        })
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWHEADIMAGE)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: VerticalAlign.Top },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.Start },
        })
        .margin({ left: CONFIGURATION.TABCONTENTOVERFLOWHEADIMAGEMARGINLEFT })
        .onClick(() => {
          this.showPromptAction();
        })
      Image(this.isFocus ? $r("app.media.tabcontentoverflow_follow") : $r('app.media.tabcontentoverflow_foucs_add'))
        .width($r('app.integer.tabcontentoverflow_focus_image_width'))
        .height($r('app.integer.tabcontentoverflow_focus_image_height'))
        .borderRadius($r('app.integer.tabcontentoverflow_focus_image_border_radius'))
        .margin({
          top: $r('app.integer.tabcontentoverflow_focus_image_margin'),
          left: $r('app.integer.tabcontentoverflow_focus_image_margin')
        })
        .onClick(() => {
          animateTo({ duration: CONFIGURATION.TABCONTENTOVERFLOWDURATION, curve: Curve.EaseInOut }, () => {
            this.isFocus = !this.isFocus;
          })
        })
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWFOCUSIMAGE)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWHEADIMAGE, align: VerticalAlign.Bottom },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWHEADIMAGE, align: HorizontalAlign.Center },
        })
      Image(this.isLike ? $r('app.media.tabcontentoverflow_fabulo') : $r('app.media.tabcontentoverflow_fabulous'))
        .width($r('app.integer.tabcontentoverflow_like_image_width'))
        .height($r('app.integer.tabcontentoverflow_like_image_height'))
        .objectFit(ImageFit.ScaleDown)
        .onClick(() => {
          this.changeLikeCount();
        })
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWLIKEIMAGE)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWFOCUSIMAGE, align: VerticalAlign.Bottom },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.Start },
          right: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.End },
        })
        .margin({ top: $r('app.integer.tabcontentoverflow_like_image_margin_top') })
      Text(this.likeCount.toString())
        .fontSize($r('app.integer.tabcontentoverflow_like_text_font_size'))
        .fontColor(Color.White)
        .opacity(CONFIGURATION.TABCONTENTOVERFLOWTEXTOPACITY)
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWLIKETEXT)
        .textAlign(TextAlign.Center)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWLIKEIMAGE, align: VerticalAlign.Bottom },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.Start },
          right: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.End },
        })
        .margin({ top: $r('app.integer.tabcontentoverflow_like_text_margin_top') })
      Image($r('app.media.tabcontentoverflow_comment'))
        .width($r('app.integer.tabcontentoverflow_like_image_width'))
        .height($r('app.integer.tabcontentoverflow_like_image_height'))
        .objectFit(ImageFit.ScaleDown)
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWCOMMENTIMAGE)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWLIKETEXT, align: VerticalAlign.Bottom },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.Start },
          right: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.End },
        })
        .margin({ top: $r('app.integer.tabcontentoverflow_like_image_margin_top') })
        .onClick(() => {
          this.showPromptAction();
        })
      Text(this.commentCount.toString())
        .fontSize($r('app.integer.tabcontentoverflow_like_text_font_size'))
        .fontColor(Color.White)
        .opacity(CONFIGURATION.TABCONTENTOVERFLOWTEXTOPACITY)
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWCOMMENTTEXT)
        .textAlign(TextAlign.Center)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCOMMENTIMAGE, align: VerticalAlign.Bottom },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.Start },
          right: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.End },
        })
        .margin({ top: $r('app.integer.tabcontentoverflow_like_text_margin_top') })
      Image(this.isFavorite ? $r('app.media.tabcontentoverflow_highlightsed_yellow') : $r('app.media.tabcontentoverflow_highlightsed_white'))
        .width($r('app.integer.tabcontentoverflow_like_image_width'))
        .height($r('app.integer.tabcontentoverflow_like_image_height'))
        .onClick(() => {
          this.changeFavoriteCount();
        })
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWFAVORITEIMAGE)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCOMMENTTEXT, align: VerticalAlign.Bottom },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.Start },
          right: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.End },
        })
        .margin({ top: $r('app.integer.tabcontentoverflow_like_image_margin_top') })
      Text(this.favoriteCount.toString())
        .fontSize($r('app.integer.tabcontentoverflow_like_text_font_size'))
        .fontColor(Color.White)
        .opacity(CONFIGURATION.TABCONTENTOVERFLOWTEXTOPACITY)
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWFAVORITETEXT)
        .textAlign(TextAlign.Center)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWFAVORITEIMAGE, align: VerticalAlign.Bottom },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.Start },
          right: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.End },
        })
        .margin({ top: $r('app.integer.tabcontentoverflow_like_text_margin_top') })
      Image($r('app.media.tabcontentoverflow_share'))
        .width($r('app.integer.tabcontentoverflow_like_image_width'))
        .height($r('app.integer.tabcontentoverflow_like_image_height'))
        .objectFit(ImageFit.ScaleDown)
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWSHAREIMAGE)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWFAVORITETEXT, align: VerticalAlign.Bottom },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.Start },
          right: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.End },
        })
        .margin({ top: $r('app.integer.tabcontentoverflow_like_image_margin_top') })
        .onClick(() => {
          this.showPromptAction();
        })
      Text($r('app.string.tabcontentoverflow_share'))
        .fontSize($r('app.integer.tabcontentoverflow_like_text_font_size'))
        .fontColor(Color.White)
        .opacity(CONFIGURATION.TABCONTENTOVERFLOWTEXTOPACITY)
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWSHARETEXT)
        .textAlign(TextAlign.Center)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWSHAREIMAGE, align: VerticalAlign.Bottom },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.Start },
          right: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.End },
        })
        .margin({ top: $r('app.integer.tabcontentoverflow_like_text_margin_top') })
    }
    .height($r('app.integer.tabcontentoverflow_relativecontainer_height'))
    .width($r('app.integer.tabcontentoverflow_relativecontainer_width'))
  }
}

// 展示视频相关信息，比如视频作者的昵称、视频文案、搭配的音乐以及发布时间
@Component
export struct VideoDes {
  @State name: string = '@北大是只猫'; // 昵称
  @State description: string = '今天天气是阴天。'; // 文案
  @State hotspot: string = ' · 猫长藓要多晒太阳'; // 上升热点
  @State time: string = '2024-1-3 14:52'; // 发布时间

  // 点击未开发功能按钮弹出提示函数
  private showPromptAction() {
    promptAction.showToast({
      message: $r('app.string.tabcontentoverflow_toast_message'),
      duration: CONFIGURATION.TABCONTENTOVERFLOWDURATION
    });
  }

  build() {
    RelativeContainer() {
      Text(this.name)
        .fontSize($r('app.integer.tabcontentoverflow_name_text_font_size'))
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWNAMETEXT)
        .padding({ left: $r('app.integer.tabcontentoverflow_name_text_margin_left') })
      Text(this.description)
        .fontSize($r('app.integer.tabcontentoverflow_des_text_font_size'))
        .fontColor(Color.White)
        .maxLines(CONFIGURATION.TABCONTENTOVERFLOWMAXLINE)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWDESCRIPTIONTEXT)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWNAMETEXT, align: VerticalAlign.Bottom },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWNAMETEXT, align: HorizontalAlign.Start },
        })
        .margin({ top: $r('app.integer.tabcontentoverflow_des_text_margin_top') })
        .padding({ left: $r('app.integer.tabcontentoverflow_des_text_padding_left') })
      Text(this.time)
        .fontSize($r('app.integer.tabcontentoverflow_time_text_font_size'))
        .fontColor($r('app.color.tabcontentoverflow_time_text_font_color'))
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWTIMETEXT)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWDESCRIPTIONTEXT, align: VerticalAlign.Bottom },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWDESCRIPTIONTEXT, align: HorizontalAlign.Start },
        })
        .padding({ left: $r('app.integer.tabcontentoverflow_des_text_padding_left') })
      Text()
        .width($r('app.string.tabcontentoverflow_full_size'))
        .height($r('app.integer.tabcontentoverflow_upgrade_height'))
        .backgroundColor($r('app.color.tabcontentoverflow_gray_background_color'))
        .opacity(CONFIGURATION.TABCONTENTOVERFLOWOPACITY)
        .padding({
          left: $r('app.integer.tabcontentoverflow_upgrade_padding'),
          right: $r('app.integer.tabcontentoverflow_upgrade_padding')
        })
        .margin({ top: $r('app.integer.tabcontentoverflow_gray_background_margin_top') })
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWGRAYBACKGROUND)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWTIMETEXT, align: VerticalAlign.Bottom },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWTIMETEXT, align: HorizontalAlign.Start },
        })
        .onClick(() => {
          this.showPromptAction();
        })
      Image($r('app.media.tabcontentoverflow_upgrade_filled'))
        .height($r('app.integer.tabcontentoverflow_upgrade_icon_size'))
        .width($r('app.integer.tabcontentoverflow_upgrade_icon_size'))
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWHOTIMAGE)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWGRAYBACKGROUND, align: VerticalAlign.Top },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWGRAYBACKGROUND, align: HorizontalAlign.Start },
        })
        .margin({
          top: $r('app.integer.tabcontentoverflow_upgrade_filled_margin_top'),
          left: $r('app.integer.tabcontentoverflow_des_text_padding_left')
        })
        .onClick(() => {
          this.showPromptAction();
        })
      Text($r('app.string.tabcontentoverflow_upgrade_hot'))
        .fontSize($r('app.integer.tabcontentoverflow_upgrade_text_font_size'))
        .fontColor($r('app.color.tabcontentoverflow_up_color'))
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWHOTTEXT)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWHOTIMAGE, align: VerticalAlign.Top },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWHOTIMAGE, align: HorizontalAlign.End },
        })
        .onClick(() => {
          this.showPromptAction();
        })
      Text(this.hotspot)
        .fontSize($r('app.integer.tabcontentoverflow_mus_font_size'))
        .fontColor(Color.White)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWHOTSPOT)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWHOTTEXT, align: VerticalAlign.Top },
          bottom: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWHOTTEXT, align: VerticalAlign.Bottom },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWHOTTEXT, align: HorizontalAlign.End },
        })
        .onClick(() => {
          this.showPromptAction();
        })
      Image($r("app.media.tabcontentoverflow_arrow_right"))
        .height($r('app.integer.tabcontentoverflow_upgrade_icon_size'))
        .width($r('app.integer.tabcontentoverflow_upgrade_icon_size'))
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWPEOPLENUMARROW)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWHOTTEXT, align: VerticalAlign.Top },
          bottom: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWHOTTEXT, align: VerticalAlign.Bottom },
          right: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.End },
        })
        .margin({ right: $r('app.integer.tabcontentoverflow_arrow_right_margin_right') })
        .onClick(() => {
          this.showPromptAction();
        })
      Text($r('app.string.tabcontentoverflow_online_people'))
        .fontSize($r('app.integer.tabcontentoverflow_mus_font_size'))
        .fontColor(Color.White)
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWPEOPLENUM)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWPEOPLENUMARROW, align: VerticalAlign.Top },
          bottom: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWPEOPLENUMARROW, align: VerticalAlign.Bottom },
          right: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWPEOPLENUMARROW, align: HorizontalAlign.Start },
        })
        .onClick(() => {
          this.showPromptAction();
        })
      Divider()
        .vertical(true)
        .color(Color.White)
        .strokeWidth(CONFIGURATION.TABCONTENTOVERFLOWONE)
        .height($r('app.integer.tabcontentoverflow_upgrade_text_font_size'))
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWDIVIDER)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWPEOPLENUMARROW, align: VerticalAlign.Top },
          bottom: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWPEOPLENUMARROW, align: VerticalAlign.Bottom },
          right: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWPEOPLENUM, align: HorizontalAlign.Start },
        })
        .margin({ right: $r('app.integer.tabcontentoverflow_divider_margin_right') })
        .onClick(() => {
          this.showPromptAction();
        })
    }
    .height($r('app.integer.tabcontentoverflow_video_des_relativecontainer_height'))
  }
}

// 顶部视图
@Component
export struct TopView {
  // 点击未开发功能按钮弹出提示函数
  private showPromptAction() {
    promptAction.showToast({
      message: $r('app.string.tabcontentoverflow_toast_message'),
      duration: CONFIGURATION.TABCONTENTOVERFLOWDURATION
    });
  }

  build() {
    RelativeContainer() {
      Image($r("app.media.tabcontentoverflow_search_icon"))
        .width($r('app.integer.tabcontentoverflow_search_icon_width'))
        .height($r('app.integer.tabcontentoverflow_search_icon_height'))
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWSEARCHIMAGE)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: VerticalAlign.Top },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.Start },
        })
        .margin({
          top: $r('app.integer.tabcontentoverflow_search_image_margin'),
          left: $r('app.integer.tabcontentoverflow_search_image_margin')
        })
        .onClick(() => {
          this.showPromptAction();
        })
      Text($r('app.string.tabcontentoverflow_focus'))
        .fontColor($r('app.color.tabcontentoverflow_font_color'))
        .fontSize($r('app.integer.tabcontentoverflow_tab_font_size'))
        .width($r('app.string.tabcontentoverflow_focus_width'))
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWFOLLOWTEXT)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWSEARCHIMAGE, align: VerticalAlign.Top },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWSEARCHIMAGE, align: HorizontalAlign.End },
        })
        .textAlign(TextAlign.Center)
        .margin({ left: $r('app.integer.tabcontentoverflow_search_image_margin') })
        .onClick(() => {
          this.showPromptAction();
        })
      Text($r('app.string.tabcontentoverflow_selected'))
        .fontColor(Color.White)
        .fontSize($r('app.integer.tabcontentoverflow_tab_font_size'))
        .width($r('app.string.tabcontentoverflow_focus_width'))
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWSELECTEDTEXT)
        .textAlign(TextAlign.Center)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWFOLLOWTEXT, align: VerticalAlign.Top },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWFOLLOWTEXT, align: HorizontalAlign.End },
        })
        .onClick(() => {
          this.showPromptAction();
        })
      Text($r('app.string.tabcontentoverflow_recommendation'))
        .fontColor($r('app.color.tabcontentoverflow_font_color'))
        .fontSize($r('app.integer.tabcontentoverflow_tab_font_size'))
        .width($r('app.string.tabcontentoverflow_focus_width'))
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWRECOMMENDATIONTEXT)
        .textAlign(TextAlign.Center)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWSELECTEDTEXT, align: VerticalAlign.Top },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWSELECTEDTEXT, align: HorizontalAlign.End },
        })
        .onClick(() => {
          this.showPromptAction();
        })
      Text($r('app.string.tabcontentoverflow_screeninghall'))
        .fontColor($r('app.color.tabcontentoverflow_font_color'))
        .fontSize($r('app.integer.tabcontentoverflow_tab_font_size'))
        .width($r('app.string.tabcontentoverflow_focus_width'))
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWSCREENINGHALLTEXT)
        .textAlign(TextAlign.Center)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWRECOMMENDATIONTEXT, align: VerticalAlign.Top },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWRECOMMENDATIONTEXT, align: HorizontalAlign.End },
        })
        .margin({ right: $r('app.integer.tabcontentoverflow_search_image_margin') })
        .onClick(() => {
          this.showPromptAction();
        })
      Divider()
        .width($r('app.integer.tabcontentoverflow_tab_divider_width'))
        .strokeWidth(CONFIGURATION.TABCONTENTOVERFLOWTWO)
        .color(Color.White)
        .margin({
          top: $r('app.integer.tabcontentoverflow_divider_margin_top')
        })
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWTOPVIEWDIVIDER)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWSELECTEDTEXT, align: VerticalAlign.Bottom },
          left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWSELECTEDTEXT, align: HorizontalAlign.Center },
        })
        .margin({
          top: $r('app.integer.tabcontentoverflow_top_view_divider_margin_top'),
          left: $r('app.integer.tabcontentoverflow_top_view_divider_margin_left')
        })
      Image($r("app.media.tabcontentoverflow_add"))
        .width($r('app.integer.tabcontentoverflow_search_icon_width'))
        .height($r('app.integer.tabcontentoverflow_search_icon_height'))
        .id(STRINGCONFIGURATION.TABCONTENTOVERFLOWADDIMAGE)
        .alignRules({
          top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: VerticalAlign.Top },
          right: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.End },
        })
        .margin({
          top: $r('app.integer.tabcontentoverflow_search_image_margin'),
          right: $r('app.integer.tabcontentoverflow_search_image_margin')
        })
        .onClick(() => {
          this.showPromptAction();
        })
    }
    .height($r('app.integer.tabcontentoverflow_top_view_relativecontainer_height'))
  }
}

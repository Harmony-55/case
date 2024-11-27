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
import { promptAction } from '@kit.ArkUI';
// import { GlobalStateDialogManager } from '@ohos/base';
import { GlobalStateDialogManagerOfModule } from '../components/GlobalStateDialog';
import { Dialog } from '../components/Dialog';
import { CommentDataSource } from '../model/DataModel';
import { CommentComponent } from './CommentView';
import { RedEnvelopeSubWindow } from './RedEnvelopeSubWindow';

/**
 * 功能描述：展示视频播放界面右侧红包、用户头像、视频评论、收藏、分享、作者是否被用户关注等信息；通过点击不同组件展示不同子窗。
 *
 * 实现原理：通过侧边栏不同点击事件触发不同弹窗，弹窗详细描述见VideoSwiper.ets。
 */
@Component
export struct Side {
  @State head: Resource = $r("app.media.shortvideo_app_icon"); // 头像
  @State likeCount: string = ''; // 点赞数量
  @State commentCount: string = ''; // 评论数量
  @State favoriteCount: string = ''; // 收藏数量
  @State shareCount: string = ''; // 分享数量
  @State isFocus: boolean = true; // 是否关注
  @State isLike: boolean = false; // 是否点赞
  @State isFavorite: boolean = true; // 是否收藏
  @State index: number = 0; // 用户下标
  @ObjectLink @Watch('changeCommentData') commentData: CommentDataSource; // 当评论内容更改时刷新全局弹窗
  // TODO: 知识点：使用自定义弹窗
  @State visible: boolean = false; // 自定义弹窗封装组件显隐控制

  changeCommentData() {
    /**
     * TODO: 知识点：使用全局状态保留能力弹窗
     * operateGlobalStateDialog控制全局弹窗的显隐及内容布局
     * GlobalStateDialogConfigOfModule: 配置全局弹窗
     */
    GlobalStateDialogManagerOfModule.operateGlobalStateDialog({
      wrapBuilder: wrapBuilder(commentBuilder),
      params: this.commentData
    });
  }

  aboutToAppear(): void {
    this.changeCommentData();
  }

  build() {
    Column() {
      RedEnvelopeSubWindow()
        .margin({ bottom: $r("app.integer.custom_dialog_shortvideo_side_red_package_bottom") })

      Stack({ alignContent: Alignment.Bottom }) {
        Image(this.head)
          .width($r("app.integer.custom_dialog_shortvideo_avatar_size"))
          .height($r("app.integer.custom_dialog_shortvideo_avatar_size"))
          .borderRadius($r("app.float.custom_dialog_shortvideo_avatar_borderRadius"))
          .border({
            width: 1,
            color: Color.White
          })
          .onClick(() => {
            // 调用Toast显示提示：此样式仅为案例演示
            promptAction.showToast({ message: $r("app.string.custom_dialog_shortvideo_demo_toast_tips") });
          })
        Image($r("app.media.shortvideo_img"))
          .width($r("app.integer.custom_dialog_shortvideo_concern_size"))
          .height($r("app.integer.custom_dialog_shortvideo_concern_size"))
          .borderRadius($r("app.integer.custom_dialog_shortvideo_concern_border_radius"))
          .margin({ bottom: $r("app.integer.custom_dialog_shortvideo_concern_margin_bottom") })
          .onClick(() => {
            // TODO: 知识点：使用自定义弹窗
            this.visible = !this.visible;
          })
      }
      .width('100%')
      .height($r("app.integer.custom_dialog_shortvideo_avatar_height"))
      .padding({ bottom: $r("app.integer.custom_dialog_shortvideo_avatar_padding_bottom") })

      Column() {
        Image($r("app.media.shortvideo_fabulous"))
          .height($r("app.integer.custom_dialog_shortvideo_fabulous_height"))
          .width($r("app.integer.custom_dialog_shortvideo_fabulous_width"))
          .objectFit(ImageFit.ScaleDown)
          .onClick(() => {
            // TODO: 知识点：使用自定义弹窗
            this.visible = !this.visible;
          })
          .margin({ bottom: $r("app.integer.custom_dialog_shortvideo_fabulous_margin_bottom") })
        Text(this.likeCount)
          .fontSize($r("app.integer.custom_dialog_shortvideo_fabulous_font_size"))
          .fontColor(Color.White)
          .opacity($r("app.float.custom_dialog_shortvideo_fabulous_opacity"))
      }.width('60%')
      .height($r("app.integer.custom_dialog_shortvideo_all_fabulous_height"))

      Column() {
        Image($r("app.media.shortvideo_new_icon"))
          .height($r("app.integer.custom_dialog_shortvideo_fabulous_height"))
          .width($r("app.integer.custom_dialog_shortvideo_fabulous_width"))
          .objectFit(ImageFit.ScaleDown)
          .margin({ bottom: $r("app.integer.custom_dialog_shortvideo_fabulous_margin_bottom") })
        Text(this.commentCount)
          .fontSize($r("app.integer.custom_dialog_shortvideo_fabulous_font_size"))
          .fontColor(Color.White)
          .opacity($r("app.float.custom_dialog_shortvideo_fabulous_opacity"))
      }.width('60%')
      .height($r("app.integer.custom_dialog_shortvideo_all_fabulous_height"))
      .onClick(() => {
        // TODO: 知识点：使用全局状态保留能力弹窗
        // 开启全局弹窗
        GlobalStateDialogManagerOfModule.operateGlobalStateDialog({ isShowGlobalStateDialogOfModule: true });
      })

      Column() {
        Image($r("app.media.shortvideo_ic_public_highlightsed_white"))
          .height($r("app.integer.custom_dialog_shortvideo_fabulous_height"))
          .width($r("app.integer.custom_dialog_shortvideo_fabulous_width"))
          .onClick(() => {
            // TODO: 知识点：使用自定义弹窗
            this.visible = !this.visible;
          })
          .margin({ bottom: $r("app.integer.custom_dialog_shortvideo_fabulous_margin_bottom") })
        Text(this.favoriteCount)
          .fontSize($r("app.integer.custom_dialog_shortvideo_fabulous_font_size"))
          .fontColor(Color.White)
          .opacity($r("app.float.custom_dialog_shortvideo_fabulous_opacity"))
      }.width('60%')
      .height($r("app.integer.custom_dialog_shortvideo_all_fabulous_height"))

      Column() {
        Image($r("app.media.shortvideo_share1"))
          .height($r("app.integer.custom_dialog_shortvideo_share_height"))
          .width($r("app.integer.custom_dialog_shortvideo_share_height"))
          .objectFit(ImageFit.ScaleDown)
          .onClick(() => {
            // TODO: 知识点：使用自定义弹窗
            this.visible = !this.visible;
          })
        Text($r("app.string.custom_dialog_shortvideo_share"))
          .fontSize($r("app.integer.custom_dialog_shortvideo_fabulous_font_size"))
          .fontColor(Color.White)
          .opacity($r("app.float.custom_dialog_shortvideo_fabulous_opacity"))
          .onClick(() => {
            // TODO: 知识点：使用自定义弹窗
            this.visible = !this.visible;
          })
      }.width('60%')
      .height($r("app.integer.custom_dialog_shortvideo_share_all_width"))

      // TODO: 知识点：使用自定义弹窗
      /**
       * 通过双向绑定visible变量，开启自定义弹窗封装组件
       * visible: 弹窗是否展示
       */
      Dialog({
        visible: $visible
      })
    }
    .margin({ top: $r("app.integer.custom_dialog_shortvideo_side_to_bottom") })
    .height('60%')
    .width($r("app.integer.custom_dialog_shortvideo_side_width"))
    .justifyContent(FlexAlign.End)
  }
}

/**
 * TODO: 知识点：使用全局状态保留能力弹窗
 * 获取评论组件
 * @param commentData - 全局状态保留能力弹窗评论数据源
 */
@Builder
function commentBuilder(commentData: CommentDataSource): void {
  CommentComponent({ commentData: commentData })
}

/**
 * 展示的媒体信息，含昵称、视频文案、搭配的音乐以及发布时间
 */
@Component
export struct MediaDes {
  @State name: string = ''; // 昵称
  @State description: string = ''; // 文案
  @State hotspot: string = ''; // 上升热点
  @State time: string = ''; // 发布时间

  build() {
    Column() {
      Text(this.name)
        .fontSize($r("app.integer.custom_dialog_shortvideo_name_font_size"))
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .margin({ bottom: $r("app.integer.custom_dialog_shortvideo_name_margin_bottom") })
        .onClick(() => {
          // 调用Toast显示提示：此样式仅为案例演示
          promptAction.showToast({ message: $r("app.string.custom_dialog_shortvideo_demo_toast_tips") });
        })

      Text(this.description)
        .fontSize($r("app.integer.custom_dialog_shortvideo_new_font_size"))
        .fontColor(Color.White)
        .width('70%')
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .onClick(() => {
          // 调用Toast显示提示：此样式仅为案例演示
          promptAction.showToast({ message: $r("app.string.custom_dialog_shortvideo_demo_toast_tips") });
        })

      Row() {
        Text(this.time)
          .fontSize($r("app.integer.custom_dialog_shortvideo_time_font_size"))
          .fontColor($r("app.color.custom_dialog_shortvideo_time_color"))
      }
    }
    .padding({ left: $r("app.integer.custom_dialog_shortvideo_name_padding_left") })
    .alignItems(HorizontalAlign.Start)
    .width('80%')
  }
}

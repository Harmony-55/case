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

import { DynamicsRouter } from '@ohos/dynamicsrouter/Index';
import { logger } from '@ohos/base/Index';
import { Constants } from '../common/Constants';
import { RedEnvelopeSubWindow } from './RedEnvelopeSubWindow';
import { promptAction } from '@kit.ArkUI';
import { Dialog } from '../components/Dialog';
import { MediaDes } from './Side';
import { GraphData } from '../model/DataModel';

const TAG: string = Constants.GRAPH_PAGE_TAG;

/**
 * 功能描述：展示图文主页、右侧红包、用户头像、视频评论、收藏、分享、作者是否被用户关注等信息；通过点击不同组件展示不同子窗。
 *
 * 推荐场景：不同类型子窗口按需使用
 *
 * 核心组件：
 * 1. Dialog 自定义弹窗封装弹窗组件，实现点击后弹出登录提示
 * 2. SubWindowApi 子窗口方式弹窗，实现详见RedEnvelopeSubWindow组件
 * 3. NavDialogComment NavDestinationDialog方式弹窗，实现点击展示评论，与主界面内容联动
 *
 * 实现步骤：
 * 1. 自定义弹窗封装弹窗组件使用：详见Side.ets
 *
 * 2. 子窗口方式弹窗使用：详见Side.ets
 *
 * 3. NavDestinationDialog方式弹窗使用：
 * (1) NavDialogComment组件配置路由，组件使用NavDestination组件作为评论区子页面的根容器（需实现想要跳转弹窗的组件）
 * @example
 * @AppRouter({ name: "customdialog/NavDialogComment" })
 * @Component
 * export struct NavDialogComment{
 * ...
 * }
 * @example
 * // 配置全局pageMap：../product/entry/src/main/ets/pages/EntryView.ets
 * pageMap(name: string, param: ESObject) {
 *  ...
 *  } else if (this.customdialog === name) {
 *  // customdialog需要设置成dialog
 *  NavDestination() {
 *    // 根据模块名，获取WrappedBuilder对象，通过builder接口创建页面
 *    DynamicsRouter.getBuilder(name).builder(param);
 *  }
 *   // 需要背景透明，设置为DIALOG
 *  .mode(NavDestinationMode.DIALOG)
 *  ...
 * }
 *
 * (2) 图文页面使用点击评论button时回调：跟手动画及动态路由
 * @example
 * this.sideBar(() => {
 *  animateTo({ duration: Constants.COMMENT_DIALOG_TRANS_DURATION, curve: Curve.Ease }, () => {
 *    this.ndDialogHeight = this.ndPageHeight * Constants.COMMENT_DIALOG_SCALE;
 *   })
 *  DynamicsRouter.pushUri("customdialog/NavDialogComment")
 * })
 * @example
 * @Builder
 * shopBar(callback: () => void) {
 * ...
 * // 实现跳转的按钮
 * Image($r("app.media.nd_comment"))
 *  .onClick(callback)
 * }
 *
 * (3) 关联主页面和弹窗页面的尺寸关联，通过@LocalStorageLink装饰器配置的状态变量实现联动，并添加相应的手势
 * @example
 * @LocalStorageLink('ndDialogHeight') ndDialogHeight: number = 0;
 * @LocalStorageLink('ndPageHeight') ndPageHeight: number = 0;
 */
@Component
export struct GraphView {
  // TODO: 知识点：使用NavDialog弹窗
  @LocalStorageLink('ndDialogHeight') ndDialogHeight: number = 0; // NavDestinationDialog子窗口评论高度
  @LocalStorageLink('ndPageHeight') ndPageHeight: number = 0; // NavDestinationDialog子窗口高度
  @StorageProp('screenHeight') screenHeight: number = 0; // 屏幕高度
  @StorageProp('statusHeight') statusHeight: number = 0; // 底部状态栏高度
  @StorageProp('bottomHeight') bottomHeight: number = 0; // 底部高度
  @State visible: boolean = false; // 自定义弹窗封装组件显隐控制

  // 图文信息数据结构
  graphData: GraphData = {
    graph: $r("app.media.nd_graph_1"),
    name: '@爱花花的刘格格',
    description: '分享超喜欢的大熊猫壁纸一张',
    time: '2024-1-2 16:03',
    head: $r("app.media.shortvideo_photo37"),
    likeCount: '4567',
    commentCount: '5567',
    favoriteCount: '6667',
    shareCount: '7667',
    hotspot: '熊猫',
    index: 2
  }

  aboutToAppear() {
    // 计算窗口高度
    this.ndPageHeight = px2vp(this.screenHeight - this.statusHeight - this.bottomHeight) - Constants.BOTTOM_STATUS_HEIGHT;
    logger.debug(TAG, `window's height: ${this.ndPageHeight}vp`);
  }

  build() {
    Column() {
      this.graphItem()
    }
    .width($r('app.string.custom_dialog_navdialog_full_size'))
  }

  @Builder
  graphItem() {
    Column() {
      Stack({ alignContent: Alignment.BottomStart }) { // 展示图文信息
        Stack({ alignContent: Alignment.TopEnd }) { // 图文内容组件
          Image(this.graphData.graph)
            .width($r('app.string.custom_dialog_navdialog_full_size'))
            .height($r('app.string.custom_dialog_navdialog_full_size'))
            .objectFit(ImageFit.Contain)
          // TODO: 知识点：使用NavDialog弹窗
          // 侧边栏
          this.sideBar(() => {
            animateTo({ duration: Constants.COMMENT_DIALOG_TRANS_DURATION, curve: Curve.Ease }, () => {
              this.ndDialogHeight = this.ndPageHeight * Constants.COMMENT_DIALOG_SCALE;
            })
            DynamicsRouter.pushUri("customdialog/NavDialogComment") // TODO: 新路由没有push方法
            logger.info(TAG, `open dialog`);
          })
        }
        // 底部信息栏：作者、主题、发布时间
        MediaDes({
          name: this.graphData.name,
          description: this.graphData.description,
          hotspot: this.graphData.hotspot,
          time: this.graphData.time
        })
          .margin({ bottom: $r("app.integer.custom_dialog_shortvideo_video_des_margin_bottom") })
        // 底部热点栏
        Row() {
          Row() { // 箭头图标
            Image($r("app.media.shortvideo_ic_public_upgrade_filled"))
              .height($r("app.integer.custom_dialog_shortvideo_upgrade_icon_size"))
              .width($r("app.integer.custom_dialog_shortvideo_upgrade_icon_size"))
            Text($r("app.string.custom_dialog_shortvideo_upgrade_hot"))
              .fontSize($r("app.integer.custom_dialog_shortvideo_upgrade_text_font_size"))
              .fontColor($r("app.color.custom_dialog_shortvideo_up_color"))
            Text(' · ' + this.graphData.hotspot)
              .fontSize($r("app.integer.custom_dialog_shortvideo_mus_font_size"))
              .maxLines(1)
              .width(this.graphData.hotspot.length * 12)
              .fontColor(Color.White)
              .height($r("app.integer.custom_dialog_shortvideo_mus_height"))
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)
          }
          .width('66%')
          Row() {  // 上升热点
            Divider()
              .vertical(true)
              .color(Color.White)
              .strokeWidth(1)
              .height($r("app.integer.custom_dialog_shortvideo_upgrade_text_font_size"))
              .margin({
                left: $r("app.integer.custom_dialog_shortvideo_upgrade_margin"),
                right: $r("app.integer.custom_dialog_shortvideo_upgrade_margin")
              })
            Text($r("app.string.custom_dialog_shortvideo_online_people"))
              .fontSize($r("app.integer.custom_dialog_shortvideo_mus_font_size"))
              .fontColor(Color.White)
            Image($r("app.media.shortvideo_ic_arrow_right"))
              .width($r("app.integer.custom_dialog_shortvideo_upgrade_text_font_size"))
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.End)
        }
        .width('100%')
        .height($r("app.integer.custom_dialog_shortvideo_upgrade_height"))
        .backgroundColor(Color.Gray)
        .opacity($r("app.float.custom_dialog_shortvideo_fabulous_opacity"))
        .padding({
          left: $r("app.integer.custom_dialog_shortvideo_upgrade_padding"),
          right: $r("app.integer.custom_dialog_shortvideo_upgrade_padding")
        })
        .justifyContent(FlexAlign.Start)
        .onClick(() => {
          // 调用Toast显示提示：此样式仅为案例演示
          promptAction.showToast({ message: $r("app.string.custom_dialog_shortvideo_demo_toast_tips") });
        })
      }
      .width('100%').height('100%').padding($r("app.integer.custom_dialog_shortvideo_stack_padding"))
    }
    .padding({ bottom: $r("app.integer.custom_dialog_graphview_bottom_padding") })
    .width($r('app.string.custom_dialog_navdialog_full_size'))
    .height(this.ndPageHeight - this.ndDialogHeight) // 跟随navDialog动作
    .backgroundColor($r('app.color.ohos_id_color_foreground'))
    .justifyContent(FlexAlign.SpaceBetween)
  }

  @Builder
  sideBar(callback: () => void) {
    Column() {
      RedEnvelopeSubWindow()
        .margin({ bottom: $r("app.integer.custom_dialog_shortvideo_side_red_package_bottom") })

      Stack({ alignContent: Alignment.Bottom }) {
        Image(this.graphData.head)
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
            this.visible = !this.visible;
          })
          .margin({ bottom: $r("app.integer.custom_dialog_shortvideo_fabulous_margin_bottom") })
        Text(this.graphData.likeCount)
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
        Text(this.graphData.commentCount)
          .fontSize($r("app.integer.custom_dialog_shortvideo_fabulous_font_size"))
          .fontColor(Color.White)
          .opacity($r("app.float.custom_dialog_shortvideo_fabulous_opacity"))
      }.width('60%')
      .height($r("app.integer.custom_dialog_shortvideo_all_fabulous_height"))
      // TODO: 知识点：使用NavDialog弹窗
      .onClick(callback) // 开启navDialog

      Column() {
        Image($r("app.media.shortvideo_ic_public_highlightsed_white"))
          .height($r("app.integer.custom_dialog_shortvideo_fabulous_height"))
          .width($r("app.integer.custom_dialog_shortvideo_fabulous_width"))
          .onClick(() => {
            this.visible = !this.visible;
          })
          .margin({ bottom: $r("app.integer.custom_dialog_shortvideo_fabulous_margin_bottom") })
        Text(this.graphData.favoriteCount)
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
            this.visible = !this.visible;
          })
        Text($r("app.string.custom_dialog_shortvideo_share"))
          .fontSize($r("app.integer.custom_dialog_shortvideo_fabulous_font_size"))
          .fontColor(Color.White)
          .opacity($r("app.float.custom_dialog_shortvideo_fabulous_opacity"))
          .onClick(() => {
            this.visible = !this.visible;
          })
      }.width('60%')
      .height($r("app.integer.custom_dialog_shortvideo_share_all_width"))

      // 自定义弹窗封装组件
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

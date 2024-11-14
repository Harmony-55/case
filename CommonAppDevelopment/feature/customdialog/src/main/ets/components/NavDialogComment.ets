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
import { AppRouter, DynamicsRouter } from '@ohos/dynamicsrouter/Index';
import { logger } from '@ohos/base/Index';
import { NavComment } from './NavComment';
import { Constants } from '../common/Constants';

const TAG: string = Constants.DIALOG_PAGE_TAG;

/**
 * 功能描述：
 * 1. NavDestinationDialog子窗口，也可简称为NavDialog子窗口
 * 2. 页面通过NavDestination实现跳转，需配置路由
 *
 * 实现方式：
 * 1. 评论页面使用NavDestination组件作为评论区子页面的根容器
 * 2. 设置mode属性为NavDestinationMode.DIALOG，此模式默认透明，进出页面栈不影响下层NavDestination的生命周期，不支持系统转场动画，所以可以实现评论区和商品页面同时展现
 * 3. 定义弹窗的转场动画，联动设置商品页面缩小的动画（在GraphView中实现），设置弹窗高度覆盖信息栏
 * 4. 图文主页和弹窗页面的尺寸需要联动修改，通过@LocalStorageLink装饰器配置的状态变量，即可实现二者高度的联动，
 * 5. 设置手势属性实现实时跟手联动效果，通过onActionUpdate实时修改弹窗的高度，在抬手时通过onActionEnd回调实现关闭弹窗或者恢复弹窗以及相应的动画效果。
 */
@AppRouter({ name: "customdialog/NavDialogComment" })
@Component
export struct NavDialogComment{
  /** 关联GraphView子窗高度 */
  @LocalStorageProp('ndPageHeight') ndPageHeight: number = 0;
  /** 关联GraphView子窗评论高度 */
  @LocalStorageLink('ndDialogHeight') ndDialogHeight: number = 0;
  /** 初始（默认）的评论弹窗高度 */
  private initDialogHeight: number = 0;
  /** 是否允许手势滑动，当评论列表滑动时，不允许手势滑动 */
  @State isGesture: boolean = true;
  @State listScrollAble: boolean = true;

  aboutToAppear(): void {
    this.initDialogHeight = this.ndPageHeight * Constants.COMMENT_DIALOG_SCALE;
    logger.info(TAG, `ndDialogHeight = ${this.ndDialogHeight}`);
  }

  build() {
    Column() {
      // 评论弹窗上部的蒙版，用于附加手势和确定评论弹窗高度
      Column()
        .width($r('app.string.custom_dialog_navdialog_full_size'))
        .height(this.ndPageHeight - this.ndDialogHeight - Constants.INFO_BAR_HEIGHT)
        .backgroundColor(Color.Transparent)
        .gesture(PanGesture({
          direction: PanDirection.Vertical,
          distance: Constants.COMMENT_PAN_GESTURE_DISTANCE
        })
          .onActionUpdate((event) => {
            if (this.ndDialogHeight <= 0) {
              return;
            }
            const curDialogHeight = this.initDialogHeight - event.offsetY;
            if (curDialogHeight < 0) {
              this.ndDialogHeight = 0;
            } else if (curDialogHeight <= this.initDialogHeight) {
              this.ndDialogHeight = curDialogHeight;
            }
          })
          .onActionEnd(() => {
            if (this.ndDialogHeight < Constants.COMMENT_DIALOG_MIN_HEIGHT) {
              this.closeDialog();
            } else {
              this.recoveryDialog();
            }
          }))

      Column() {
        NavComment({
          isGesture: this.isGesture,
          listScrollAble: this.listScrollAble,
          close: () => {
            this.closeDialog();
          }
        })
      }
      .width($r('app.string.custom_dialog_navdialog_full_size'))
      .height(this.ndDialogHeight + Constants.INFO_BAR_HEIGHT) // 提高弹窗的高度，用以覆盖底部信息栏
      .backgroundColor(Color.White)
      .transition(
        TransitionEffect
          .move(TransitionEdge.BOTTOM)// 动画时间要比上一个页面的动画快一点，避免出现空白衔接
          .animation({ duration: Constants.COMMENT_DIALOG_TRANS_DURATION, curve: Curve.FastOutSlowIn }))
      .borderRadius({
        topLeft: $r('app.integer.custom_dialog_navdialog_comment_dialog_radius'),
        topRight: $r('app.integer.custom_dialog_navdialog_comment_dialog_radius')
      })
      .parallelGesture(PanGesture({ direction: PanDirection.Vertical })
        .onActionUpdate((event) => {
          if (!this.isGesture || this.ndDialogHeight <= 0) {
            return;
          }
          // 计算当前弹窗的高度
          const curDialogHeight = this.initDialogHeight - event.offsetY;
          if (curDialogHeight < 0) {
            this.ndDialogHeight = 0;
          } else if (curDialogHeight <= this.initDialogHeight) {
            this.ndDialogHeight = curDialogHeight;
          }
        })
        .onActionEnd(() => {
          if (!this.isGesture && this.ndDialogHeight === this.initDialogHeight) {
            return;
          }
          if (this.ndDialogHeight < Constants.COMMENT_DIALOG_MIN_HEIGHT) {
            this.closeDialog();
          } else {
            this.recoveryDialog();
          }
          // 手势结束后，重新允许列表滚动
          this.listScrollAble = true;
        }), GestureMask.Normal)
    }
    .width($r('app.string.custom_dialog_navdialog_full_size'))
    .height($r('app.string.custom_dialog_navdialog_full_size'))
  }

  /**
   * 关闭评论弹窗的回调
   */
  closeDialog() {
    logger.info(TAG, `close this dialog.`);
    animateTo({
      duration: Constants.COMMENT_DIALOG_CLOSE_DURATION,
      curve: Curve.FastOutLinearIn,
      onFinish: () => {
        DynamicsRouter.popAppRouter();
      } }, () => {
      this.ndDialogHeight = 0;
    });
  }

  /**
   * 恢复评论弹窗的回调
   */
  recoveryDialog() {
    animateTo({
      duration: Constants.COMMENT_DIALOG_RECOVERY_TIME,
      curve: Curve.Ease
    }, () => {
      this.ndDialogHeight = this.initDialogHeight;
    })
  }
}
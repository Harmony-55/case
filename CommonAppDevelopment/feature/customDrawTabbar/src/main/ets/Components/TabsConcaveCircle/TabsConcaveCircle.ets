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

import animator, { AnimatorResult } from '@ohos.animator';
import componentUtils from '@ohos.arkui.componentUtils';
import inspector from '@ohos.arkui.inspector';
import { CanvasClipGroove, CanvasCreateRectangle, getImageUrl } from '../../Utils/Functions';
import { TabMenusInterfaceIRequired } from '../../Types/TabMenusInterface';
import { ConcaveCircle } from '../../Utils/CircleClass';

@Component
export struct TabsConcaveCircle {
  /**
   * 当前选中项
   */
  @Link selectIndex: number;
  /**
   * Tabs 高度
   */
  @Prop tabHeight: number = 60;
  /**
   * 选项数据集合
   */
  @Link tabsMenu: TabMenusInterfaceIRequired[];
  /**
   * 背景色
   */
  @Prop tabsBgColor: string | number | CanvasGradient | CanvasPattern = Color.White;
  /**
   * 选中球填充色
   */
  @Prop tabsSelectBgColor: Color | number | string | Resource = "rgba(92, 187, 183,1)";
  /**
   * 字体颜色
   */
  @Prop tabsFontColor: Color | number | string | Resource = Color.Black;
  /**
   * 选中时字体颜色
   */
  @Prop tabsSelectFontColor: Color | number | string | Resource = Color.Black;
  /**
   * canvas 数据
   */
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)
  /**
   * 凹陷出凸起的悬浮球半径
   */
  @State circleInfo: ConcaveCircle | undefined = undefined;
  /**
   * 动画
   */
  private canvasAnimator: AnimatorResult | undefined = undefined
  /**
   * 当前凹槽位置
   */
  @State animationPositionX: number = 0
  /**
   * 图片选中偏移量
   */
  @State imageOffsetY: number = 0

  /**
   * 图片宽高
   */
  @State imageWH: number = 0;
  /**
   * 获取第一份
   */
  listener: inspector.ComponentObserver | undefined = undefined;
  @State concaveCircleId: string = `nu_concaveCircle_image_${new Date().getTime()}_`;
  /**
   * 创建移动动画
   */
  createAnimation() {
    let _this = this
    if (!this.circleInfo) {
      return;
    }
    this.canvasAnimator = animator.create({
      duration: 1000,
      easing: "ease",
      delay: 0,
      fill: "forwards",
      direction: "normal",
      iterations: 1,
      begin: _this.animationPositionX,
      end: _this.circleInfo?.getMenuCenterX(_this.selectIndex)
    })
    this.canvasAnimator.onFrame = (value: number) => {
      _this.animationPositionX = value;
      _this.circleInfo?.setPositionXY({ x: value - _this.circleInfo.circleRadius })
      _this.createCanvas()
    }
    this.canvasAnimator.play()
  }
  /**
   * 创建canvas 背景 和 凹槽
   */
  createCanvas() {
    if (this.circleInfo) {
      this.context.reset()
      CanvasCreateRectangle({
        context: this.context,
        tabsBgColor: this.tabsBgColor
      })
      CanvasClipGroove({
        context: this.context,
        menuLength: this.tabsMenu.length,
        center: this.animationPositionX,
      })
    }
  }
  /***
   * 初始化 canvas 数据
   */
  initCanvas() {
    this.circleInfo = new ConcaveCircle(this.context, this.tabsMenu.length);
    this.imageWH = this.circleInfo.circleRadius * 2 * 0.7;
    this.createAnimation()
  }
  /**
   * 初始化获取 选中图片偏移量
   */
  getImageOffsetY() {
    let onLayoutComplete: () => void = (): void => {
      let modePosition = componentUtils.getRectangleById(`${this.concaveCircleId}0`)
      if (modePosition.localOffset) {
        this.imageOffsetY = px2vp(modePosition.localOffset.y) + px2vp(modePosition.size.height) / 2;
        this.listener?.off('draw')
      }
    }
    let FuncDraw = onLayoutComplete;
    this.listener?.on('draw', FuncDraw)
  }
  aboutToAppear(): void {
    this.listener = inspector.createComponentObserver(`${this.concaveCircleId}0`)
    this.getImageOffsetY()
  }
  @Builder
  TabItem(item: TabMenusInterfaceIRequired, index: number) {
    Column() {
      /**
       * 当具有图片时才显示图片
       */
      if (item.image) {
        Image(getImageUrl(item as TabMenusInterfaceIRequired, index, this.selectIndex))
          .size({
            width: this.imageWH,
            height: this.imageWH,
          })
          .interpolation(ImageInterpolation.High)
          .offset({
            y: this.selectIndex === index ? -this.imageOffsetY : 0,
          })
          .id(`${this.concaveCircleId}${index}`)
      }
      /**
       * 菜单文字
       */
      Text(`${item.text}`)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .textAlign(TextAlign.Center)
        .width("100%")
        .fontColor(this.selectIndex === index ? (item.tabsFontColor || this.tabsFontColor) :
          (item.tabsSelectFontColor || this.tabsSelectFontColor))
    }
    .onClick(() => {
      animateTo({
        duration: 1000
      }, () => {
        this.selectIndex = index;
      })
      this.createAnimation()
    })
    .layoutWeight(1)
    .height("100%")
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Stack() {
      /**
       * TODO: 背景 - 实现 凹槽 部分
       */
      Canvas(this.context)
        .width('100%')
        .height('100%')
        .onReady(() => this.initCanvas())
      /**
       * 凹槽 上方球体部分
       */
      if (this.circleInfo) {
        Column()
          .width(this.circleInfo.circleRadius * 2)
          .height(this.circleInfo.circleRadius * 2)
          .borderRadius(this.circleInfo.circleRadius)
          .backgroundColor(this.tabsSelectBgColor)
          .position({
            x: this.circleInfo.positionX,
            y: this.circleInfo.positionY
          })
      }
      /**
       * 菜单选项
       */
      Row() {
        ForEach(this.tabsMenu || [], (item: TabMenusInterfaceIRequired, index: number) => {
          this.TabItem(item, index)
        })
      }
      .width("100%")
      .height("100%")
    }
    .width("100%")
    .height(this.tabHeight)
  }
}

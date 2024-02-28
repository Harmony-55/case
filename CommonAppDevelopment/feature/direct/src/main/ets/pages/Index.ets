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
import {
  Controller,
  GuidePage,
  HighLightGuideBuilder,
  HighLightGuideComponent,
  HighLightOptionsBuilder,
  HighLightShape,
  OnGuideChangedListener,
  OnHighLightDrewListener,
  OnPageChangedListener,
  RectF
} from '@ohos/high_light_guide';
import { AnimatorOptions } from '@ohos.animator';
import hilog from '@ohos.hilog';
import { Tab } from '../model/Tabs'

@Component
export struct Index {
  private builder: HighLightGuideBuilder | null = null;
  private controller: Controller | null = null;
  // 设定进入动画参数
  private enterAnimatorParam: AnimatorOptions = {
    duration: 600,
    easing: 'friction',
    delay: 0,
    fill: 'forwards',
    direction: 'normal',
    iterations: 1,
    begin: 0.0,
    end: 1.0
  }
  // 设定退出动画参数
  private exitAnimatorParam: AnimatorOptions = {
    duration: 600,
    easing: 'friction',
    delay: 0,
    fill: 'forwards',
    direction: 'normal',
    iterations: 1,
    begin: 1.0,
    end: 0.0
  }
  private visibleChangeListener: OnGuideChangedListener = {
    onShowed: (controller: Controller) => {
      hilog.info(0x0000, 'HighLightGuide', '%{public}s', 'HighLightGuide onShowed');
    },
    onRemoved: (controller: Controller) => {
      hilog.info(0x0000, 'HighLightGuide', '%{public}s', 'HighLightGuide onRemoved');
    }
  }
  private pageChangeListener: OnPageChangedListener = {
    onPageChanged: (pageIndex: number) => {
      // 此处可添加监听逻辑;
    }
  }

  aboutToAppear() {
    // 自定义高光形状
    let onDrewListener: OnHighLightDrewListener = {
      onHighLightDrew(context2d: CanvasRenderingContext2D, rectF: RectF) {
        context2d.strokeStyle = '#ffffff';
        let radius = Math.max(rectF.getWidth(), rectF.getHeight()) / 2 + 10;
        context2d.arc(rectF.getCenterX(), rectF.getCenterY(), radius - 35, 0, 360, false);
        context2d.fill();
        context2d.lineWidth = 2;
        context2d.setLineDash([30, 30]);
        context2d.arc(rectF.getCenterX(), rectF.getCenterY(), radius - 30, 0, 360, false);
        context2d.stroke();
      }
    }
    let options = new HighLightOptionsBuilder().setOnHighLightDrewListener(onDrewListener).build();
    // 设定高光组件
    this.builder = new HighLightGuideBuilder()
      .setLabel('guide6')
      .alwaysShow(true)// 总是显示，调试时可以打开
      .setOnGuideChangedListener(this.visibleChangeListener)
      .setOnPageChangedListener(this.pageChangeListener)
      .addGuidePage(GuidePage.newInstance()// 设定第一处提示
        .setEverywhereCancelable(false)// 不允许点击任意处关闭
        .setHighLightIndicator(this.FirstIndicator)
        .setEnterAnimation(this.enterAnimatorParam)
        .setExitAnimation(this.exitAnimatorParam))
      .addGuidePage(GuidePage.newInstance()// 设定第二处提示
        .addHighLightWithOptions('test', HighLightShape.CIRCLE, options)
        .setHighLightIndicator(this.SecondIndicator)
        .setEnterAnimation(this.enterAnimatorParam)
        .setExitAnimation(this.exitAnimatorParam))
      .addGuidePage(GuidePage.newInstance()// 设定第三处提示
        .setEverywhereCancelable(false)
        .setHighLightIndicator(this.ThirdIndicator));
  }

  build() {
    Column() {
      Stack() {
        HighLightGuideComponent({
          highLightContainer: this.HighLightComponent,
          currentHLIndicator: null,
          builder: this.builder,
          onReady: (controllerParam: Controller) => {
            this.controller = controllerParam;
            this.controller.show();
          }
        })
      }
    }
    .height('100%')
    .width('100%')
  }

  @Builder
  private HighLightComponent() {
    //布局页面
    Column() {
      Tab()
    }
    .alignItems(HorizontalAlign.Center)
  }

  // 功能引导部分布局
  @Builder
  private FirstIndicator() {
    Column() {
      Row() {
      }
      .backgroundColor(Color.Gray)
      .width($r('app.integer.first_indicator_width'))
      .height($r('app.integer.first_indicator_height'))
      .borderRadius($r('app.integer.border_radius'))

      Text('此处为对应提示')
        .fontColor(Color.White)
        .margin(20)
      Button('我知道了')
        .fontColor(Color.White)
        .fontSize($r('app.integer.access_font_size'))
        .backgroundColor($r('app.color.first_direct_background'))
        .border({ width: 1, color: Color.White })
        .width(120)
        .onClick(() => {
          console.log('foo')
          if (this.controller) {
            this.controller.showPage(1);
          }
        })
    }
    .width('100%')
    .height('100%')
    .position({ y: '30%' })
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  private SecondIndicator() {
    Column() {
      Text('移步至这里')
        .textAlign(TextAlign.Center)
        .fontColor(Color.White)
        .width('70%')
        .onClick(() => {
          if (this.controller) {
            this.controller.showPage(2);
          }
        })
      Image($r('app.media.ic_gallery_sort_order'))
        .width($r('app.integer.sort_order_width'))
        .height($r('app.integer.sort_order_width'))
        .margin({ top: 5 })
        .onClick(() => {
          if (this.controller) {
            this.controller.showPage(2);
          }
        })
    }
    .width('100%')
    .position({ x: '38%', y: '85%' })
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  private ThirdIndicator() {
    Column() {
      Text('恭喜您已完成指导!')
        .height('50%')
      Button('OK')
        .fontSize($r('app.integer.access_font_size'))
        .backgroundColor($r('app.color.access_button_background'))
        .width($r('app.integer.access_width'))
        .onClick(() => {
          if (this.controller) {
            this.controller.remove();
          }
        })
    }
    .width('70%')
    .height('20%')
    .align(Alignment.TopStart)
    .backgroundColor($r('app.color.access_background'))
    .borderRadius($r('app.integer.border_radius'))
    .position({ x: '15%', y: '35%' })
  }
}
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

import { display, router, window } from '@kit.ArkUI';
import { waterFlowData } from '../data/WaterFlowData';
import { logger } from '@ohos/base';
import { PrivacyAgreementDialog } from '../view/PrivacyAgreementDialog';
import { common } from '@kit.AbilityKit';

// 持久化存储是否同意隐私弹窗
PersistentStorage.persistProp('isConfirmPrivacyAgreement', false);

const OFFSET_RIGHT_LEN = 320; // 按键靠近右侧屏幕距离

@Entry
@Component
struct TransitionsAnimation {
  @State pageCountDown: number = 6; // 进场动画总用时6s
  @StorageProp('windowSize') windowSize: window.Size = {
    width: display.getDefaultDisplaySync().width,
    height: display.getDefaultDisplaySync().height
  };
  @StorageLink('isConfirmPrivacyAgreement') @Watch('isConfirm') isConfirmPrivacyAgreement: boolean = false; // 是否同意隐私弹窗
  private timer: number = 0;
  dialogController: CustomDialogController | null = new CustomDialogController({
    builder: PrivacyAgreementDialog(),
    autoCancel: false,
    width: 340,
    height: 372,
    customStyle: true,
    backgroundColor: Color.White,
    alignment: DialogAlignment.Center,
    cornerRadius: 11
  })

  isConfirm() {
    if (this.isConfirmPrivacyAgreement) {
      this.timer = setInterval(() => {
        this.pageCountDown--;
        if (this.pageCountDown === 0) {
          clearInterval(this.timer); // 关闭定时器
          router.replaceUrl({ url: 'pages/EntryView' });
        }
      }, 1000)
    }
  }

  async getWindowAvoidArea() {
    let context = getContext() as common.UIAbilityContext
    const mainWindow = await window.getLastWindow(context);
    const avoidAreaSys = mainWindow.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM);
    const avoidAreaBottom = mainWindow.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR);
    AppStorage.setOrCreate('avoidAreaTop', avoidAreaSys.topRect.height);
    AppStorage.setOrCreate('avoidAreaBottom', avoidAreaBottom.bottomRect.height);
    AppStorage.setOrCreate('avoidAreaTopToModule', avoidAreaSys.topRect.height);
    AppStorage.setOrCreate('avoidAreaBottomToModule', avoidAreaBottom.bottomRect.height);
  }

  // 页面显示时打开定时器
  onPageShow() {
    this.getWindowAvoidArea()
    if (!this.isConfirmPrivacyAgreement) {
      this.dialogController?.open();
    } else {
      this.timer = setInterval(() => {
        this.pageCountDown--;
        if (this.pageCountDown === 0) {
          clearInterval(this.timer); // 关闭定时器
          router.replaceUrl({ url: 'pages/EntryView' });
        }
      }, 1000)
    }
    // 列表数据提前排序
    waterFlowData.sort((a, b) => b.serialNumber - a.serialNumber)
    this.changeFullScreen(true);
  }

  /**
   * 页面显示打开沉浸式，页面销毁关闭
   * @param isFull是否需要打开沉浸式
   */
  changeFullScreen(isFull: boolean) {
    let context = getContext();
    window.getLastWindow(context, (err, window) => {
      if (err.code) {
        logger.warn("changeFullScreen error, code:", err.code.toString());
        return;
      }
      window.setWindowLayoutFullScreen(isFull);
    })
  }

  build() {
    Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.Center }) {
      // 广告页动图和描述
      Column() {
        Row() {
          Image($r('app.media.enter_app_animation'))
            .objectFit(ImageFit.Contain)
            .width('100%')
            .aspectRatio(1.4)
        }
        .margin({ top: $r('app.integer.advertising_page_gif_margin') })

        Column() {
          Text($r('app.string.advertising_page'))
            .fontSize($r('app.integer.advertising_page_font_size'))
          Text($r('app.string.advertising_description'))
            .margin({ top: $r('app.integer.advertising_description_text_margin') })
            .fontSize($r('app.integer.advertising_description_font_size'))
            .opacity(0.6)
        }
        .margin({ top: $r('app.integer.advertising_description_margin') })
      }
      .width('100%')

      // 跳过按钮和倒计时
      Flex({ justifyContent: FlexAlign.Center, alignItems: ItemAlign.Center }) {
        Text($r('app.string.skip'))
          .fontSize($r('app.integer.advertising_description_skip_font_size'))
          .textAlign(TextAlign.Center)
          .fontColor(Color.White)
        Text(`${this.pageCountDown}`)
          .fontSize($r('app.integer.advertising_description_skip_font_size'))
          .textAlign(TextAlign.Center)
          .fontColor(Color.White)
          .margin({ left: $r('app.integer.advertising_description_pageCountDown_margin') })
      }
      .position({
        x: px2vp(this.windowSize.width - OFFSET_RIGHT_LEN),
        y: $r('app.integer.advertising_description_skip_position_y')
      })
      .width($r('app.integer.advertising_description_skip_width'))
      .aspectRatio(2.4)
      .backgroundColor($r('app.string.advertising_description_backgroundColor'))
      .borderRadius($r('app.integer.advertising_description_skip_borderRadius'))
      .onClick(() => {
        this.pageCountDown = 0;
        clearInterval(this.timer); // 手动跳过时关闭定时器
        router.replaceUrl({ url: 'pages/EntryView' });
      })
    }
    .width('100%')
    .backgroundColor($r('app.color.advertising_backgroundColor'))
  }
}
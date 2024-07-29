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
import { PanPositionModel } from '../model/PanPositionModel';
import { connection } from '@kit.NetworkKit';
import { promptAction, window } from '@kit.ArkUI';
import { clearHelperWeb, createNWeb, getNWeb } from '../common/utils/NWebUtils';
import { BusinessError } from '@kit.BasicServicesKit';
import { HelperConstants } from '../constants/HelperConstants';
import { waterFlowData } from '../data/WaterFlowData';
import { SceneModuleInfo } from '@ohos/functionalscenes';

const MPCHARTS_HEALTH: string = 'barchart/MpCharts';

@Component
export struct HelperView {
  windowSize: window.Size = { width: 0, height: 0 };
  @State isShowReadMe: boolean = false;
  @Consume('pageStack') @Watch("onPageStackChange") pageStack: NavPathStack;
  @State @Watch("onHelperUrlChange") helperUrl: string = HelperConstants.HELPER_URL_HOME;
  @State helperIconOffset: PanPositionModel = new PanPositionModel();
  private name: string = '';
  private currentSceneModuleInfo: SceneModuleInfo | undefined;

  onPageStackChange(): void {
    if (!this.pageStack.size()) {
      this.helperUrl = HelperConstants.HELPER_URL_HOME;
    } else {
      this.changeHelpUrl();
    }
  }

  onHelperUrlChange(): void {
    createNWeb(this.helperUrl, this.getUIContext());
    console.debug(`[onHelperUrlChange]${this.helperUrl}`);
  }

  changeHelpUrl(): void {
    const size: number = this.pageStack.size();
    let moduleName: string = this.pageStack.getAllPathName()[size-1].split('/')[0];
    if (this.currentSceneModuleInfo?.category.includes('性能示例')) {
      this.helperUrl = HelperConstants.HELPER_URL_PROTOTYPE_PERFERMANCE.replace("{placeholder}", moduleName);
    } else if(this.pageStack.getAllPathName()[size-1] === MPCHARTS_HEALTH){
      this.helperUrl = HelperConstants.HELPER_URL_MPCHARTS_HEALTH;
    } else {
      this.helperUrl = HelperConstants.HELPER_URL_PROTOTYPE.replace("{placeholder}", moduleName);
    }
  }

  aboutToAppear(): void {
    createNWeb(this.helperUrl, this.getUIContext());
    window.getLastWindow(getContext(this), (err: BusinessError, data: window.Window) => {
      let rect: window.Rect = data.getWindowProperties().windowRect;
      this.windowSize.width = px2vp(rect.width);
      this.windowSize.height = px2vp(rect.height);
    })
    this.currentSceneModuleInfo = this.getModuleInfo(this.name)
  }

  aboutToDisappear(): void {
    clearHelperWeb();
  }

  build() {
    Column() {
      Image($r("app.media.ic_public_help"))
        .width($r('app.integer.helper_help_image_size'))
        .backgroundColor($r('app.color.nav_destination_title_image_background_color'))
        .offset({ x: this.helperIconOffset.currentX, y: this.helperIconOffset.currentY })
        .gesture(
          GestureGroup(
            GestureMode.Exclusive,
            TapGesture({ fingers: 1, count: 1 })
              .onAction(() => {
                if (connection.hasDefaultNetSync()) {
                  this.isShowReadMe = !this.isShowReadMe;
                } else {
                  promptAction.showToast({ message: $r("app.string.no_network_prompt_msg") });
                }
              })
          )
        )
        .margin($r("sys.float.ohos_id_card_margin_start"))
        .bindSheet($$this.isShowReadMe, this.buildReadMeSheet(), {
          detents: [SheetSize.MEDIUM, SheetSize.LARGE],
          showClose: false,
          dragBar: true,
          backgroundColor: $r("app.color.helper_bindsheet_bgc"),
          preferType: SheetType.CENTER,
          enableOutsideInteractive: true,
          // 设置半模态高度变化过程中持续更新内容
          scrollSizeMode: ScrollSizeMode.CONTINUOUS
        })
    }
    .width($r('app.integer.helper_width'))
    .backgroundColor('#E5E7E9')
    .borderRadius($r('app.integer.helper_border_radius'))
  }

  getModuleInfo(name: string): SceneModuleInfo | undefined {
    for (let index = 0; index < waterFlowData.length; index++) {
      if (waterFlowData[index].appUri === name) {
        return waterFlowData[index];
      }
    }
    return undefined;
  }

  // 帮助功能：半模态弹窗显示对应案例README
  @Builder
  buildReadMeSheet(): void {
    Column() {
      Row() {
        Row() {
          Text(this.currentSceneModuleInfo?.name)
            .textOverflow({ overflow: TextOverflow.Clip })
            .fontColor(Color.White)
            .fontWeight(700)
            .fontSize($r('app.integer.nav_destination_title_text_size'))
        }
        .width($r('app.integer.readme_sheet_text_size'))

        Column() {
          Stack() {
            Column() {
            }
            .width($r('app.integer.readme_sheet_size'))
            .height($r('app.integer.readme_sheet_size'))
            .borderRadius($r('app.integer.nav_destination_title_image_border_radius'))
            .backgroundColor(Color.White)
            .opacity(0.05)

            Image($r('app.media.ic_public_cancel'))
              .fillColor(Color.White)
              .width($r('app.integer.readme_sheet_cancel_image_width'))
          }
        }
        .onClick(() => {
          this.isShowReadMe = false;
        })
        .justifyContent(FlexAlign.Center)
        .width($r('app.integer.readme_sheet_size'))
        .height($r('app.integer.readme_sheet_size'))
        .borderRadius($r('app.integer.nav_destination_title_image_border_radius'))
      }
      .padding({ left: $r('app.integer.readme_sheet_padding'), right: $r('app.integer.readme_sheet_padding') })
      .margin({ top: $r('app.integer.readme_sheet_margin'), })
      .justifyContent(FlexAlign.SpaceBetween)
      .width('100%')

      NodeContainer(getNWeb(this.helperUrl))
        .width('100%')
        .height('100%')
        .onAppear(() => {
          this.changeHelpUrl();
        })
    }
    .width('100%')
    .height('100%')
  }
}
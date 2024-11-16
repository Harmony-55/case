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

import { webview } from "@kit.ArkWeb";

const privacyAgreementUri: string =
  'https://agreement-drcn.hispace.dbankcloud.cn/index.html?lang=zh&agreementId=1543545320858760832'

@Component
export struct PrivacyAgreement {
  @State isShow: boolean = false;
  webController: WebviewController = new webview.WebviewController();

  @Builder
  privacyAgreement() {
    Column() {
      Web({ src: privacyAgreementUri, controller: this.webController })
        .width('100%')
        .height('100%')
    }
    .width('100%')
    .height('100%')
  }

  build() {
    Column() {
      Button($r('app.string.privacy_agreement'))
        .width('100%')
        .backgroundColor(Color.White)
        .fontColor(Color.Black)
        .bindSheet($$this.isShow, this.privacyAgreement(), {
          height: '100%',
          shouldDismiss: () => {
            this.isShow = false
          }
        })
        .onClick(() => {
          this.isShow = true
        })
    }
    .padding($r('app.integer.privacy_agreement_padding'))
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .height('100%')
  }
}

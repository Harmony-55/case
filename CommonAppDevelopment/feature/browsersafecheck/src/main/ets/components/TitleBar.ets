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
import { Browser, LoadingStatus, WebObject } from './Browser';
import promptAction from '@ohos.promptAction';

const BUTTON_WIDTH: number = 22;
const BUTTON_RADIUS: number = 4;
const DOWN_COLOR: string = '#e4e4e4';
const UP_COLOR: string = '#00000000';

interface WebButton {
  imageSrc: Resource,
  id: number
}

enum ThreatType {
  UNKNOWN = -1,
  THREAT_ILLEGAL = 0,
  THREAT_FRAUD = 1,
  THREAT_RISK = 2,
  THREAT_WARNING = 3,
}

class OnSafeBrowsingCheckResultCallback {
  threatType: ThreatType = ThreatType.UNKNOWN;
}

@Component
export struct TabletTitle {
  @Link browser: Browser;
  @State inputValue: string = '';
  @State arrayIndex: number = 0;
  private addr: string = '';
  private navigationButton: Array<WebButton> = [
    {
      imageSrc: $r('app.media.ic_public_back'),
      id: 1
    },
    {
      imageSrc: $r('app.media.ic_public_advance'),
      id: 2
    },
    {
      imageSrc: $r('app.media.ic_public_refresh'),
      id: 3
    },
    {
      imageSrc: $r('app.media.ic_public_home'),
      id: 4
    },
  ];
  private actionButton: WebButton =
    {
      imageSrc: $r('app.media.submit'),
      id: 5
    };

  build() {
    Row() {
      ForEach(this.navigationButton, (item: WebButton, index) => {
        Button({ type: ButtonType.Normal }) {
          Image(item.imageSrc)
        }
        .margin(8)
        .id(`navigationButton${index}`)
        .width(BUTTON_WIDTH)
        .height(BUTTON_WIDTH)
        .backgroundColor(this.arrayIndex === item.id ? DOWN_COLOR : UP_COLOR)
        .borderRadius(BUTTON_RADIUS)
        .flexShrink(0)
        .onTouch((event: TouchEvent) => {
          if (event.type === TouchType.Down) {
            this.arrayIndex = item.id;
          }
          if (event.type === TouchType.Up) {
            this.arrayIndex = 0;
          }
        })
        .onClick((event: ClickEvent) => {
          switch (item.id) {
            case 1:
              this.browser.Back();
              break;
            case 2:
              this.browser.Forward();
              break;
            case 3:
              this.browser.Refresh();
              break;
            case 4:
              this.browser.webController.controller.loadUrl($rawfile('pad.html'));
              break;
          }
        })
      }, (item: WebButton) => item.id.toString())

      TextInput({ placeholder: '输入网址...', text: this.browser.inputValue })
        .enableKeyboardOnFocus(false)
        .selectAll(true)
        .placeholderFont({ size: 18, weight: 500 })
        .fontSize(18)
        .margin(2)
        .id('inputUrl')
        .width('51%')
        .layoutWeight(1)
        .onChange((value: string) => {
          this.addr = value;
        })
        .onSubmit((enterKey: EnterKeyType) => {
          if (this.addr.length !== 0) {
            this.browser.webController.controller.loadUrl(`${this.addr}`);
            this.addr = '';
          }
        })

      Button({ type: ButtonType.Normal }) {
        Image(this.actionButton.imageSrc)
      }
      .margin(8)
      .id('actionButton')
      .width(BUTTON_WIDTH)
      .height(BUTTON_WIDTH)
      .backgroundColor(this.arrayIndex === this.actionButton.id ? DOWN_COLOR : UP_COLOR)
      .borderRadius(BUTTON_RADIUS)
      .flexShrink(0)
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down) {
          this.arrayIndex = this.actionButton.id;
        }
        if (event.type === TouchType.Up) {
          this.arrayIndex = 0;
        }
      })
      .onClick((event: ClickEvent) => {
        if (this.actionButton.id === 5) {
          this.browser.loadUrl(this.addr);
          this.addr = '';
        }
      })
    }
    .width('100%')
    .padding({ right: 5 })
  }
}

interface TestObj {
  test: (addr: string | number) => void,
  searchWord: (word: string) => void
}

@CustomDialog
struct WarningDialog {
  @Link browser: Browser;
  dialogController: CustomDialogController;

  build() {
    Column() {
      Image($r('app.media.ic_public_error'))
        .width(60)
        .height(60)
      Column() {
        Text('此网页疑似含有风险内容')
          .font({ size: 20 })
          .margin({ bottom: 10 })
        Text('您访问的网页疑似含有不良/违规内容，请谨慎访问')
          .textAlign(TextAlign.Center)
          .opacity(0.6)
          .font({ size: 14 })
      }
      .alignItems(HorizontalAlign.Center)

      Row() {
        Button('返回')
          .width('33%')
          .buttonStyle(ButtonStyleMode.TEXTUAL)
          .onClick(() => {
            const res = this.browser.Back();
            if (!res) {
              this.browser.webController.controller.loadUrl($rawfile('pad.html'));
            }
            this.dialogController.close();
          })
        Divider()
          .width('33%')
          .vertical(true)
          .height(30)
        Button('继续访问')
          .width('33%')
          .buttonStyle(ButtonStyleMode.TEXTUAL)
          .onClick(() => {
            this.dialogController.close();
          })
      }
      .width('100%')
    }
    .padding({ top: 20, bottom: 20 })
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.SpaceBetween)
    .height('40%')
    .width('80%')
  }
}

@Component
export struct WebTab {
  @Link browser: Browser;
  @Link isPhone: boolean;
  dialogController: CustomDialogController | null = new CustomDialogController({
    builder: WarningDialog({ browser: this.browser }),
    autoCancel: false
  });
  isRegistered: boolean = false;
  testObj: TestObj = {
    test: (addr: string | number) => {
      this.browser.webController.controller.loadUrl(`${addr}`);
    },
    searchWord: (word: string) => {
      let code = encodeURI(word);
      this.browser.webController.controller.loadUrl(`https://www.bing.com/search?q=${code}`);
    }
  };

  build() {
    Web({
      src: this.isPhone ? $rawfile('phone.html') : $rawfile('pad.html'),
      controller: this.browser.webController.controller
    })
      .layoutWeight(1)
      .domStorageAccess(true)
      .onControllerAttached(() => {
        // this.browser.webController.controller.enableSafeBrowsing(true);
        this.browser.webController.controller.loadUrl('https://www.0001cp.vip');
      })
      .onSafeBrowsingCheckResult((callback) => {
        let jsonData = JSON.stringify(callback);
        promptAction.showToast({ message: 'onSafeBrowsingCheckResult' });
        console.log("onSafeBrowsingCheckResult", jsonData);
        let json: OnSafeBrowsingCheckResultCallback = JSON.parse(jsonData);
        console.log("onSafeBrowsingCheckResult: [threatType]= " + json.threatType);
        if (json.threatType !== 3) {
          this.dialogController?.open();
        }
      })
      .onPageBegin((event) => {
        this.browser.loadingStatus = LoadingStatus.LOADING;
      })
      .onPageEnd((event) => {
        this.browser.webController.controller.runJavaScript('adapterDevice()');
        this.browser.loadingStatus = LoadingStatus.END;
        this.registerFunc(this.browser.webController);
        if (event && event.url.startsWith('http')) {
          this.browser.inputValue = event.url;
        } else {
          this.browser.inputValue = '';
        }
      })
      .onProgressChange((event) => {
        if (!event) {
          return;
        }
        this.browser.progress = event.newProgress;
        if (this.browser.progress === 100) {
          this.browser.hideProgress = true;
        } else {
          this.browser.hideProgress = false;
        }
      })

  }

  registerFunc(webObject: WebObject) {
    if (!webObject.isRegistered) {
      webObject.controller.registerJavaScriptProxy(this.testObj, 'etsObj', ['test', 'searchWord']);
      webObject.isRegistered = true;
      webObject.controller.refresh();
    }
  }
}
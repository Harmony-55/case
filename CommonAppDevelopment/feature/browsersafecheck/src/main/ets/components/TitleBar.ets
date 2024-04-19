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
import { Browser, WebObject } from './Browser';

const BUTTON_WIDTH: number = 22;
const BUTTON_RADIUS: number = 4;
const DOWN_COLOR: string = '#e4e4e4';
const UP_COLOR: string = '#00000000';
const BROWSER_PROGRESS: number = 100;

// 工具栏按钮对象
interface WebButton {
  imageSrc: Resource,
  id: number
}

// 安全检测风险类型
enum ThreatType {
  UNKNOWN = -1,
  THREAT_ILLEGAL = 0,
  THREAT_FRAUD = 1,
  THREAT_RISK = 2,
  THREAT_WARNING = 3,
}

// 收到网站安全风险检查结果时触发的回调
class OnSafeBrowsingCheckResultCallback {
  threatType: ThreatType = ThreatType.UNKNOWN;
}

@Component
export struct TabletTitle {
  @Link browser: Browser;
  @State inputValue: string = ''; // 网址输入框内容
  @State arrayIndex: number = 0; // 工具栏按钮索引
  private addr: string = ''; // 地址栏地址
  // 工具栏按钮列表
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
      // 性能知识点: 使用ForEach组件循环渲染数据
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
              this.browser.loadUrl($rawfile('pad.html'));
              break;
          }
        })
      }, (item: WebButton) => item.id.toString())

      TextInput({ placeholder: $r('app.string.input_url'), text: this.browser.inputValue })
        .enableKeyboardOnFocus(false)
        .selectAll(true)
        .placeholderFont({ size: $r('app.integer.text_input_place_holder_size'), weight: 500 })
        .fontSize($r('app.integer.text_input_size'))
        .margin($r('app.integer.text_input_margin'))
        .id('inputUrl')
        .width('51%')
        .layoutWeight(1)
        .onChange((value: string) => {
          this.addr = value;
        })
        .onSubmit((enterKey: EnterKeyType) => {
          // 网址跳转
          if (this.addr.length !== 0) {
            this.browser.loadUrl(`${this.addr}`);
            this.addr = '';
          }
        })

      Button({ type: ButtonType.Normal }) {
        Image(this.actionButton.imageSrc)
      }
      .margin($r('app.integer.title_bar_button_margin'))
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
        // 网址跳转
        if (this.actionButton.id === 5) {
          this.browser.loadUrl(this.addr);
          this.addr = '';
        }
      })
    }
    .width($r('app.string.layout_100'))
    .padding({ right: $r('app.integer.title_bar_row_padding') })
  }
}

// 注入web的方法对象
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
        .width($r('app.integer.warning_icon_width'))
        .height($r('app.integer.warning_icon_height'))
      Column() {
        Text($r('app.string.risky_content'))
          .font({ size: $r('app.integer.warning_text_size') })
          .margin({ bottom: $r('app.integer.warning_text_margin') })
        Text($r('app.string.risky_url'))
          .textAlign(TextAlign.Center)
          .opacity(0.6)
          .font({ size: $r('app.integer.warning_text_font') })
      }
      .alignItems(HorizontalAlign.Center)

      Row() {
        Button($r('app.string.button_back'))
          .width($r('app.string.layout_33'))
          .buttonStyle(ButtonStyleMode.TEXTUAL)
          .onClick(() => {
            // 返回操作
            const res = this.browser.Back();
            if (!res) {
              this.browser.loadUrl($rawfile('pad.html'));
            }
            this.dialogController.close();
          })
        Divider()
          .width($r('app.string.layout_33'))
          .vertical(true)
          .height($r('app.integer.warning_divider_height'))
        Button($r('app.string.keep_visit'))
          .width($r('app.string.layout_33'))
          .buttonStyle(ButtonStyleMode.TEXTUAL)
          .onClick(() => {
            this.dialogController.close();
          })
      }
      .width($r('app.string.layout_100'))
    }
    .padding({ top: $r('app.integer.warning_dialog_padding'), bottom: $r('app.integer.warning_dialog_padding') })
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.SpaceBetween)
    .height($r('app.string.layout_40'))
    .width($r('app.string.layout_80'))
  }
}

@Component
export struct WebTab {
  @Link browser: Browser;
  @Link isPhone: boolean;
  // 风险弹窗的Controller
  dialogController: CustomDialogController | null = new CustomDialogController({
    builder: WarningDialog({ browser: this.browser }),
    autoCancel: false
  });
  isRegistered: boolean = false;
  testObj: TestObj = {
    test: (addr: string | number) => {
      this.browser.loadUrl(`${addr}`);
    },
    searchWord: (word: string) => {
      let code = encodeURI(word);
      this.browser.loadUrl(`https://www.bing.com/search?q=${code}`);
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
        // 开启浏览器安全检测
        this.browser.webController.controller.enableSafeBrowsing(true);
      })
      .onSafeBrowsingCheckResult((callback) => {
        // 处理风险提示
        let jsonData = JSON.stringify(callback);
        let json: OnSafeBrowsingCheckResultCallback = JSON.parse(jsonData);
        if (json.threatType === ThreatType.THREAT_WARNING) {
          this.dialogController?.open();
        }
      })
      .onPageEnd((event) => {
        // 页面生成后调用JS脚本
        this.browser.webController.controller.runJavaScript('adapterDevice()');
        this.registerFunc(this.browser.webController);
        if (event && event.url.startsWith('http')) {
          this.browser.inputValue = event.url;
        } else {
          this.browser.inputValue = '';
        }
      })
      .onProgressChange((event) => {
        // 进度条进度处理
        if (!event) {
          return;
        }
        this.browser.progress = event.newProgress;
        if (this.browser.progress === BROWSER_PROGRESS) {
          this.browser.hideProgress = true;
        } else {
          this.browser.hideProgress = false;
        }
      })

  }

  // 执行JS脚本
  registerFunc(webObject: WebObject) {
    if (!webObject.isRegistered) {
      webObject.controller.registerJavaScriptProxy(this.testObj, 'etsObj', ['test', 'searchWord']);
      webObject.isRegistered = true;
      webObject.controller.refresh();
    }
  }
}
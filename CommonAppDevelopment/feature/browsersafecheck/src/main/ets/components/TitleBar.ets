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
import { Browser } from './Browser';

const BROWSER_PROGRESS: number = 100;
const HOME_PAGE: string = 'https://www.baidu.com';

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
      imageSrc: $r("app.media.browser_safe_check_ic_public_back"),
      id: 1
    },
    {
      imageSrc: $r("app.media.browser_safe_check_ic_public_advance"),
      id: 2
    },
    {
      imageSrc: $r("app.media.browser_safe_check_ic_public_refresh"),
      id: 3
    },
    {
      imageSrc: $r("app.media.browser_safe_check_ic_public_home"),
      id: 4
    },
  ];
  private actionButton: WebButton =
    {
      imageSrc: $r("app.media.browser_safe_check_submit"),
      id: 5
    };

  build() {
    Row() {
      // TODO: 高性能知识点: 使用ForEach组件循环渲染数据
      ForEach(this.navigationButton, (item: WebButton, index) => {
        Button({ type: ButtonType.Normal }) {
          Image(item.imageSrc)
        }
        .margin($r('app.integer.browser_safe_check_title_bar_button_margin'))
        .id(`navigationButton${index}`)
        .width($r('app.integer.browser_safe_check_button_width'))
        .height($r('app.integer.browser_safe_check_button_height'))
        .backgroundColor(this.arrayIndex === item.id ? $r('app.color.browser_safe_check_down_color') : $r('app.color.browser_safe_check_up_color'))
        .borderRadius($r('app.integer.browser_safe_check_button_radius'))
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
              this.browser.back();
              break;
            case 2:
              this.browser.forward();
              break;
            case 3:
              this.browser.refresh();
              break;
            case 4:
              this.browser.loadUrl(HOME_PAGE);
              break;
          }
        })
      }, (item: WebButton) => item.id.toString())

      TextInput({ placeholder: $r('app.string.browser_safe_check_input_url'), text: this.browser.inputValue })
        .enableKeyboardOnFocus(false)
        .selectAll(true)
        .placeholderFont({ size: $r('app.integer.browser_safe_check_text_input_place_holder_size'), weight: 500 })
        .fontSize($r('app.integer.browser_safe_check_text_input_size'))
        .margin($r('app.integer.browser_safe_check_text_input_margin'))
        .id('inputUrl')
        .width($r('app.string.browser_safe_check_layout_50'))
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
      .margin($r('app.integer.browser_safe_check_title_bar_button_margin'))
      .id('actionButton')
      .width($r('app.integer.browser_safe_check_button_width'))
      .height($r('app.integer.browser_safe_check_button_height'))
      .backgroundColor(this.arrayIndex === this.actionButton.id ? $r('app.color.browser_safe_check_down_color') : $r('app.color.browser_safe_check_up_color'))
      .borderRadius($r('app.integer.browser_safe_check_button_radius'))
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
    .width($r('app.string.browser_safe_check_layout_100'))
    .padding({ right: $r('app.integer.browser_safe_check_title_bar_row_padding') })
  }
}

@CustomDialog
struct WarningDialog {
  @Link browser: Browser;
  dialogController: CustomDialogController;

  build() {
    Column() {
      Image($r("app.media.browser_safe_check_ic_public_errors"))
        .width($r('app.integer.browser_safe_check_warning_icon_width'))
        .height($r('app.integer.browser_safe_check_warning_icon_height'))
      Column() {
        Text($r('app.string.browser_safe_check_risky_content'))
          .font({ size: $r('app.integer.browser_safe_check_warning_text_size') })
          .margin({ bottom: $r('app.integer.browser_safe_check_warning_text_margin') })
        Text($r('app.string.browser_safe_check_risky_url'))
          .textAlign(TextAlign.Center)
          .opacity(0.6)
          .font({ size: $r('app.integer.browser_safe_check_warning_text_font') })
      }
      .alignItems(HorizontalAlign.Center)

      Row() {
        Button($r('app.string.browser_safe_check_button_back'))
          .width($r('app.string.browser_safe_check_layout_33'))
          .buttonStyle(ButtonStyleMode.TEXTUAL)
          .onClick(() => {
            // 返回操作
            const res = this.browser.back();
            if (!res) {
              this.browser.loadUrl(HOME_PAGE);
            }
            this.dialogController.close();
          })
        Divider()
          .width($r('app.string.browser_safe_check_layout_33'))
          .vertical(true)
          .height($r('app.integer.browser_safe_check_warning_divider_height'))
        Button($r('app.string.browser_safe_check_keep_visit'))
          .width($r('app.string.browser_safe_check_layout_33'))
          .buttonStyle(ButtonStyleMode.TEXTUAL)
          .onClick(() => {
            this.dialogController.close();
          })
      }
      .width($r('app.string.browser_safe_check_layout_100'))
    }
    .padding({
      top: $r('app.integer.browser_safe_check_warning_dialog_padding'),
      bottom: $r('app.integer.browser_safe_check_warning_dialog_padding')
    })
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.SpaceBetween)
    .height($r('app.string.browser_safe_check_layout_40'))
    .width($r('app.string.browser_safe_check_layout_80'))
  }
}

@Component
export struct WebTab {
  @Link browser: Browser;
  // 风险弹窗的Controller
  dialogController: CustomDialogController | null = new CustomDialogController({
    builder: WarningDialog({ browser: this.browser }),
    autoCancel: false
  });

  build() {
    Web({
      src: HOME_PAGE,
      controller: this.browser.webController
    })
      .layoutWeight(1)
      .domStorageAccess(true)
      .onControllerAttached(() => {
        // 开启浏览器安全检测
        this.browser.webController.enableSafeBrowsing(true);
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
        // 进度条进度处理
        this.browser.progress = event.newProgress;
        if (this.browser.progress === BROWSER_PROGRESS) {
          this.browser.hideProgress = true;
        } else {
          this.browser.hideProgress = false;
        }
      })
  }
}
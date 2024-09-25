/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
import { loginComponentManager } from '@kit.AccountKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { AvoidRepeatClick } from '../common/AvoidRepeatClick';
import { UserAgreement } from '../components/UserAgreement';

const logTag: string = 'OtherLoginPage';
const domainId: number = 0x0000;

@Component
export struct OtherLoginPage {
  // 是否勾选协议
  @State isSelected: boolean = false;
  // 按钮是否可点击状态控制
  @State allowClick: boolean = false;
  private inputContent: string = '';
  @Consume('pageInfos') pageInfos?: NavPathStack;
  @LocalStorageLink('isLogin') isLogin: boolean = false;
  params?: Record<string, Object>;
  private backPage: string = '';
  privacyText: loginComponentManager.PrivacyText[] = [{
    text: $r('app.string.agree'),
    type: loginComponentManager.TextType.PLAIN_TEXT
  }, {
    text: $r('app.string.shopping_user_agreement'),
    type: loginComponentManager.TextType.RICH_TEXT,
    // 请开发者修改为自己的隐私协议链接
    // ...
    tag: ''
  }, {
    text: $r('app.string.protocol_separator'),
    type: loginComponentManager.TextType.PLAIN_TEXT
  }, {
    text: $r('app.string.shopping_privacy_policy'),
    type: loginComponentManager.TextType.RICH_TEXT,
    // 请开发者修改为自己的隐私协议链接
    // ...
    tag: ''
  }, {
    text: $r('app.string.end'),
    type: loginComponentManager.TextType.PLAIN_TEXT
  }];
  @LocalStorageProp('isLandScape') isLandScape: boolean = false;
  @LocalStorageProp('isPhone') isPhone: boolean = true;
  @LocalStorageProp('isBigDisplay') isBigDisplay: boolean = false;
  @LocalStorageProp('isDevice2in1') isDevice2in1: boolean = false;

  aboutToAppear() {
    hilog.info(domainId, logTag, 'OtherLoginPage aboutToAppear');
    // 获取传递过来的参数对象
    if (this.params !== undefined && this.params !== null) {
      this.backPage = (this.params['backPage'] ?? '') as string;
    }
    hilog.info(domainId, logTag, `OtherLoginPage backPage: ${this.backPage}`);
  }

  jumpToPrivacyWebView(isFromDialog: boolean, protocolUrl?: string) {
    const params: Record<string, Object> = {
      'isFromDialog': isFromDialog,
      'protocolUrl': protocolUrl ?? ''
    };
    this.pageInfos?.pushPathByName('ProtocolWebView', params, true);
  }

  @Builder
  Star() {
    Row() {
      Image($r('app.media.ic_collected'))
        .fillColor($r('sys.color.ohos_id_color_tertiary'))
        .width(20)
        .height(20)
    }
    .alignItems(VerticalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .width(36)
    .height(36)
    .backgroundColor(Color.White)
    .borderRadius(20)
  }

  build() {
    NavDestination() {
      Scroll() {
        Column() {
          // 返回键
          Row() {
            Button({ type: ButtonType.Normal }) {
              Image($r('app.media.hwid_next_ic_appback'))
                .backgroundColor(Color.Transparent)
                .borderRadius(20)
                .width(40)
                .height(40)
                .draggable(false)
                .autoResize(false)
                .focusable(true)
                .fillColor($r('sys.color.ohos_id_color_titlebar_icon'))
                .matchTextDirection(true)
            }
            .alignSelf(ItemAlign.Start)
            .backgroundColor($r('sys.color.ohos_id_color_button_normal'))
            .borderRadius(20)
            .width(40)
            .height(40)
            .onClick(() => {
              AvoidRepeatClick.avoidRepeatClick(() => {
                this.backToLastPage();
              });
            })
          }
          .height(56)
          .padding({ top: 8, bottom: 8 })
          .width('100%')
          .margin({
            top: (this.isPhone && this.isLandScape || this.isDevice2in1) ? 0 : 36,
            left: this.isPhone && this.isLandScape ? -16 : 0,
          })
          .zIndex(2024);

          Flex({
            direction: FlexDirection.Column,
            wrap: this.isPhone && this.isLandScape ? FlexWrap.Wrap : FlexWrap.NoWrap,
            alignItems: ItemAlign.Center
          }) {
            Column() {
              // 应用图标
              Row() {
                Image($r('app.media.appmarket'))
                  .width(this.isPhone ? 80 : 96)
                  .height(this.isPhone ? 80 : 96)

                  .draggable(false)
                  .copyOption(CopyOptions.None)
                  .borderRadius(20)
                  .onComplete(() => {
                    hilog.info(domainId, logTag, 'Succeed in loading appIcon.');
                  })
                  .onError(() => {
                    hilog.error(domainId, logTag, 'Failed to load appIcon.');
                  })
              }
              .height(this.isPhone && this.isLandScape ? 80 : '100%');

              // 手机号输入框
              Row() {
                Column() {
                  Stack({ alignContent: Alignment.End }) {
                    // 手机号输入框
                    TextInput({
                      placeholder: $r('app.string.phone'),
                    })
                      .id('inp_hwid_bind_phone')
                      .type(InputType.PhoneNumber)
                      .enterKeyType(EnterKeyType.Next)
                      .enableKeyboardOnFocus(true)
                      .defaultFocus(true)
                      .backgroundColor($r('sys.color.ohos_id_color_card_bg'))
                      .placeholderColor($r('sys.color.ohos_id_color_text_hint'))
                      .placeholderFont({ size: $r('sys.float.ohos_id_text_size_body1') })
                      .fontSize($r('sys.float.ohos_id_text_size_body1'))
                      .maxLength(24)
                      .constraintSize({ minHeight: 56 })
                      .padding({
                        left: 82
                      }
                      )
                      .borderRadius($r('sys.float.ohos_id_corner_radius_notification'))
                      .borderColor($r('sys.color.ohos_id_color_warning'))
                      .inputFilter('^[0-9*]+$')
                      .onChange((value: string) => {
                        this.inputContent = value;
                        this.allowClick = (this.inputContent.length === 11 ? true : false);
                      })

                    // 前缀
                    Row() {
                      Text('+' + 86)
                        .fontColor($r('sys.color.ohos_id_color_text_primary'))
                        .fontSize($r('sys.float.ohos_id_text_size_body1'))
                        .fontFamily($r('sys.string.ohos_id_text_font_family_regular'))
                        .margin({
                          left: 12,
                          right: $r('sys.float.ohos_id_elements_margin_horizontal_m')
                        })
                        .id('text_hwid_bind_phone_area_code')
                        .direction(Direction.Ltr)
                      // 下拉箭头
                      Image($r('app.media.hwid_ic_public_spinner'))
                        .width(12)
                        .margin({
                          right: 12
                        })
                      // 分割线
                      Divider()
                        .vertical(true)
                        .height(22)
                        .color($r('sys.color.ohos_id_color_list_separator'))
                    }.width('100%')
                    .enabled(false)
                    .constraintSize({
                      minHeight: 56
                    })

                  }.width('100%')
                }.width('100%')
              }
              .id('row_hwid_bind_phone')
              .padding({
                top: 8,
                bottom: 8
              })
              .width('100%')
              .height(72)
              .constraintSize({
                maxWidth: 448
              })
              .margin({
                top: this.isPhone && this.isLandScape ? 32 : -36
              })
            }
            .width(this.isPhone && this.isLandScape ? '50%' : '100%')
            .height(this.isPhone && this.isLandScape ? '100%' : this.isBigDisplay ? '50%' : '40%')
            .justifyContent(this.isPhone && this.isLandScape ? FlexAlign.Center : FlexAlign.SpaceBetween)

            Column() {
              Column() {
                // 下一步
                Column() {
                  Button({ type: ButtonType.Capsule, stateEffect: true }) {
                    Text($r('app.string.next_step'))
                      .fontColor(Color.White)
                      .fontFamily($r('sys.string.ohos_id_text_font_family_medium'))
                      .fontWeight(FontWeight.Medium)
                      .fontSize(16)
                      .focusable(true)
                      .focusOnTouch(true)
                      .id('loginPanel_huawei_id_login_btn_text')
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .maxLines(1)
                      .padding({ left: 4, right: 4 })
                      .textAlign(TextAlign.Center)
                  }
                  .enabled(this.allowClick)
                  .focusable(true)
                  .focusOnTouch(true)
                  .backgroundColor('#CE0E2D')
                  .constraintSize({ minHeight: 40 })
                  .width('100%')
                  .onClick(() => {
                    this.isLogin = true;
                    // 返回PrepareLoginPage
                    this.pageInfos?.popToName('PrepareLoginPage', true);
                  })
                }
                .height(40)
                .width('100%')
                .constraintSize({ maxWidth: 448 })

                // 密码登录
                Column() {
                  LoginButton($r('app.string.pwd_login'), $r('sys.color.ohos_id_color_button_normal'),
                    $r('sys.color.ohos_id_color_text_primary'))
                }.margin({ top: 16 });

                Text($r('app.string.other_login_models'))
                  .fontSize($r('sys.float.ohos_id_text_size_body2'))
                  .fontColor($r('sys.color.ohos_id_color_text_secondary'))
                  .fontFamily($r('sys.string.ohos_id_text_font_family_regular'))
                  .fontWeight(FontWeight.Regular)
                  .textAlign(TextAlign.Center)
                  .constraintSize({ maxWidth: '100%' })
                  .textAlign(TextAlign.Center)
                  .margin({
                    top: 24,
                    bottom: 12
                  })

                Row() {
                  ForEach([1, 2, 3, 4, 5], () => {
                    this.Star();
                  })
                }.alignItems(VerticalAlign.Center)
                .justifyContent(FlexAlign.SpaceBetween)
                .width(324)
                .padding({
                  left: 16,
                  right: 16
                })
              }
              .margin({
                top: this.isPhone && this.isLandScape ? 40 : 68,
              })

              Row() {
                UserAgreement({
                  isSelected: this.isSelected,
                  privacyText: this.privacyText,
                  enableStatus: true
                })
              }
              .margin({
                top: 24,
                bottom: this.isPhone && this.isLandScape ? 0 : (this.isDevice2in1 ? 16 : 44)
              })
            }
            .height(this.isPhone && this.isLandScape ? '100%' : (this.isBigDisplay ? '50%' : '60%'))
            .width(this.isPhone && this.isLandScape ? '42%' : '100%')
            .margin({
              left: this.isPhone && this.isLandScape ? 40 : 0,
            })
            .justifyContent(this.isPhone && this.isLandScape ? FlexAlign.Center : FlexAlign.SpaceBetween)
          }
          .width('100%')
          .height('100%')
          .margin({ top: (this.isPhone && this.isLandScape || this.isDevice2in1) ? -56 : -92 });
        }
        .justifyContent(FlexAlign.SpaceBetween)
        .constraintSize({ minHeight: '100%' })
        .padding({
          left: this.isPhone && this.isLandScape ? 40 : 16,
          right: this.isPhone && this.isLandScape ? 40 : 16
        })
      }.backgroundColor('#F1F3F5')
      .width('100%')
      .height('100%')
    }
    .hideTitleBar(true)
    .backgroundColor($r('sys.color.ohos_id_color_panel_bg'))
    .onBackPressed(() => {
      this.backToLastPage();
      return true;
    })
  }

  backToLastPage(): void {
    if (this.backPage !== '') {
      // 返回PrepareLoginPage
      this.pageInfos?.popToName(this.backPage, true);
    } else {
      if (this.pageInfos && this.pageInfos.size() > 0) {
        this.pageInfos.pop();
      }
    }
  }
}

@Builder
function LoginButton(text: Resource, bgColor: ResourceColor, fontsColor: ResourceColor, allowClick?: boolean) {
  Button({ type: ButtonType.Capsule, stateEffect: true }) {
    Text(text)
      .fontColor(fontsColor)
      .fontFamily($r('sys.string.ohos_id_text_font_family_medium'))
      .fontWeight(FontWeight.Medium)
      .fontSize(16)
      .focusable(true)
      .focusOnTouch(true)
      .id('loginPanel_huawei_id_login_btn_text')
      .textOverflow({ overflow: TextOverflow.Ellipsis })
      .textAlign(TextAlign.Center)
      .maxLines(1)
      .padding({ left: 4, right: 4 })
  }
  .enabled(allowClick ?? true)
  .focusable(true)
  .focusOnTouch(true)
  .backgroundColor(bgColor)
  .constraintSize({ minHeight: 40, maxWidth: 448 })
  .width('100%')
}

/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
import { authentication, loginComponentManager, LoginWithHuaweiIDButton } from '@kit.AccountKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';
import promptAction from '@ohos.promptAction'
import { buffer } from '@kit.ArkTS';
import { ErrorCode } from '../common/ErrorCodeEntity';
import { UserInfo } from '../common/UserInfo';
import { AvoidRepeatClick } from '../common/AvoidRepeatClick';
import { AgreementDialog } from '../components/AgreementDialog';
import { UserAgreement } from '../components/UserAgreement';

const logTag: string = 'QuickLoginPage';
const domainId: number = 0x0000;

const storage: LocalStorage = LocalStorage.getShared();

const PRIVACY_URL = 'privacy_url'; // 华为账号用户认证协议链接 key 值

let onUserChange: Function = () => {
}; // 自定义事件“用户更换”的回调方法

@Component
export struct QuickLoginPage {
  @LocalStorageLink('isLogin') isLogin: boolean = false;
  @StorageProp('silentLoginMap') silentLoginMap: Map<string, UserInfo> = new Map<string, UserInfo>();
  @LocalStorageLink('isQuickLoginPage') isQuickLoginPage: boolean = false; // 当前路由是否在一键登录页面
  @State isSelected: boolean = false; // 是否勾选协议
  @LocalStorageLink('quickLoginAnonymousPhone') quickLoginAnonymousPhone?: string = undefined;
  private readonly srcPath = 'data.json'; // 配置华为账号用户认证协议链接的文件
  error?: BusinessError;
  response: loginComponentManager.HuaweiIDCredential = {} as loginComponentManager.HuaweiIDCredential;
  @State enableStatus: boolean = true; // 控制登录中不可点击协议和复选框的状态变量
  @Consume('pageInfos') pageInfos?: NavPathStack;
  params?: Record<string, Object>;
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
    text: $r('app.string.protocol_separator'),
    type: loginComponentManager.TextType.PLAIN_TEXT
  }, {
    text: $r('app.string.and'),
    type: loginComponentManager.TextType.PLAIN_TEXT
  }, {
    text: $r('app.string.huaweiId_user_authentication_protocol'),
    type: loginComponentManager.TextType.RICH_TEXT,
    tag: this.getProtocolUrl(PRIVACY_URL)
  }, {
    text: $r('app.string.end'),
    type: loginComponentManager.TextType.PLAIN_TEXT
  }];
  controller: loginComponentManager.LoginWithHuaweiIDButtonController =
    new loginComponentManager.LoginWithHuaweiIDButtonController()
      // 需要用户同意协议才能完成华为账号登录，请先设置协议状态为NOT_ACCEPTED，当用户同意协议后设置协议状态为ACCEPTED，才可以完成华为账号登录
      .setAgreementStatus(loginComponentManager.AgreementStatus.NOT_ACCEPTED)
      .onClickLoginWithHuaweiIDButton((error: BusinessError, response: loginComponentManager.HuaweiIDCredential) => {
        // 处理用户点击一键登录按钮逻辑
        this.handleLoginWithHuaweiIDButton(error, response);
      })
      .onClickEvent(() => {
        // 点击之后让“其他登录按”、协议多选框、协议点击失效
        this.enableStatus = false
      })
  agreementDialog: CustomDialogController = new CustomDialogController({
    builder: AgreementDialog({
      privacyText: this.privacyText,
      cancel: () => {
        this.enableStatus = true;
        this.agreementDialog.close();
        // 设置协议状态为NOT_ACCEPTED
        this.controller.setAgreementStatus(loginComponentManager.AgreementStatus.NOT_ACCEPTED);
      },
      confirm: () => {
        this.enableStatus = false;
        this.agreementDialog.close();
        this.isSelected = true;
        // 设置协议状态为ACCEPTED
        this.controller.setAgreementStatus(loginComponentManager.AgreementStatus.ACCEPTED);
        // 调用此方法，同意协议与登录一并完成，无需再次点击登录按钮
        this.controller.continueLogin((error: BusinessError) => {
          if (error) {
            hilog.error(domainId, logTag,
              `Failed to click agreementDialog continueLogin. Code is ${error.code}, message is ${error.message}`);
          } else {
            hilog.info(domainId, logTag, 'Succeed in clicking agreementDialog continueLogin.');
            // 登录成功后服务端处理响应结果
          }
        });
      },
      openDialog: () => {
        this.agreementDialog.open();
      },
      closeDialog: () => {
        this.agreementDialog.close();
      }
    }),
    autoCancel: false,
    alignment: DialogAlignment.Center,
  });
  @LocalStorageProp('isLandScape') isLandScape: boolean = false;
  @LocalStorageProp('isPhone') isPhone: boolean = true;
  @LocalStorageProp('isBigDisplay') isBigDisplay: boolean = false;
  @LocalStorageProp('isDevice2in1') isDevice2in1: boolean = false;

  aboutToAppear() {
    hilog.info(domainId, logTag, 'QuickLoginPage onShown');
    // 获取传递过来的匿名手机号
    if (this.params !== undefined && this.params !== null) {
      this.quickLoginAnonymousPhone = (this.params['quickLoginAnonymousPhone'] ?? '') as string;
    }
  }

  // userChange事件回调方法
  private onUserChange() {
    return async (isLogout: boolean) => {
      if (isLogout) {
        // 用户退出了登录，跳转到其他登录页面
        this.jumpToOtherLoginPage('PrepareLoginPage');
      } else {
        // 更换了账号，重新获取用户匿名手机号
        this.quickLoginAnonymousPhone = await this.getQuickLoginAnonymousPhone();
        if (this.quickLoginAnonymousPhone === '') {
          // 新登录的账号没有绑定手机号，跳转到其他登录页面
          this.jumpToOtherLoginPage('PrepareLoginPage');
        }
      }
    }

  }

  // 获取匿名手机号
  async getQuickLoginAnonymousPhone(): Promise<string> {
    // 创建授权请求
    const authRequest = new authentication.HuaweiIDProvider().createAuthorizationWithHuaweiIDRequest();
    // 应用请求的用户信息
    authRequest.scopes = ['quickLoginAnonymousPhone'];
    // 一键登录场景下，forceAuthorization必须传false
    authRequest.forceAuthorization = false;
    const controller = new authentication.AuthenticationController();
    let quickLoginAnonymousPhone: string = '';
    let unionID: string = '';
    try {
      const response: authentication.AuthorizationWithHuaweiIDResponse = await controller.executeRequest(authRequest);
      unionID = response.data?.unionID as string;
      quickLoginAnonymousPhone = response.data?.extraInfo?.quickLoginAnonymousPhone as string ?? '';
      hilog.info(domainId, logTag,
        `Succeeded in authorize. unionID is ${unionID}, quickLoginAnonymousPhone is ${quickLoginAnonymousPhone}`);
      const userInfo = (this.silentLoginMap.get(unionID) ?? { isSilentLogin: false }) as UserInfo;
      if (quickLoginAnonymousPhone !== '') {
        // 保存匿名手机号到 LocalStorage
        storage.setOrCreate('quickLoginAnonymousPhone', quickLoginAnonymousPhone);
        userInfo.quickLoginAnonymousPhone = quickLoginAnonymousPhone;
      }
      // 更新持久化数据 silentLoginMap
      this.silentLoginMap.set(unionID, userInfo);
      return quickLoginAnonymousPhone
    } catch (error) {
      hilog.error(domainId, logTag,
        `Failed to authorize. Code is ${error.code}, message is ${error.message}`);
      return quickLoginAnonymousPhone
    }
  }

  // 用户修改协议选中状态
  checkboxChange(value: boolean) {
    if(value) {
      // 用户勾选协议
      this.controller.setAgreementStatus(loginComponentManager.AgreementStatus.ACCEPTED);
    } else {
      // 用户未勾选协议
      this.controller.setAgreementStatus(loginComponentManager.AgreementStatus.NOT_ACCEPTED);
    }
  }

  // 处理点击一键登录后的方法
  handleLoginWithHuaweiIDButton(error: BusinessError | undefined,
    response: loginComponentManager.HuaweiIDCredential) {
    this.enableStatus = false;
    if (error) {
      hilog.error(domainId, logTag,
        `Failed to click LoginWithHuaweiIDButton. errCode is ${error.code}, errMessage is ${error.message}`);
      this.error = error;
      if (error.code === authentication.AuthenticationErrorCode.NETWORK_ERROR) {
        // 提示网络未连接
        AlertDialog.show(
          {
            message: $r('app.string.hwid_no_internet_connect'),
            offset: { dx: 0, dy: -12 },
            alignment: DialogAlignment.Center,
            autoCancel: false,
            confirm: {
              value: $r('app.string.hwid_text_button_known'),
              action: () => {
              }
            }
          }
        );
      } else if (error.code === ErrorCode.ERROR_CODE_AGREEMENT_STATUS_NOT_ACCEPTED) {
        // 未同意协议，弹出协议弹框，推荐使用该回调方式
        this.agreementDialog.open();
      } else if (error.code === ErrorCode.ERROR_CODE_LOGIN_OUT) {
        // 提示华为账号未登录
        this.showToast($r('app.string.not_login_in'));
      } else if (error.code === ErrorCode.ERROR_CODE_NOT_SUPPORTED) {
        // 不支持该scopes或permissions提示
        this.showToast($r('app.string.scope_not_supported'));
      } else {
        // 当前提示系统或服务异常，可根据实际情况处理
        this.showToast($r('app.string.service_error'));
        // 其他错误码处理，请参考API中的错误码查看详细错误原因

      }
      this.enableStatus = true;
      return;
    }
    try {
      if (this.isSelected) {
        if (response) {
          hilog.info(domainId, logTag, 'Succeed in clicking LoginWithHuaweiIDButton.');
          if (this.response.unionID === undefined) {
            this.response = response;
          }
          const authCode = response.authorizationCode;
          const openID = response.openID;
          const unionID = response.unionID;
          const idToken = response.idToken;
          // 客户端登录成功后，请开发者在此处处理服务端登录执行逻辑
          // ...
          // 服务端登录成功后，返回主页要显示的数据
          // ...
          // 本示例直接修改登录状态，走回 PrepareLoginPage
          this.isLogin = true;
          this.pageInfos?.popToName('PrepareLoginPage', true);
        }
      } else {
        this.agreementDialog.open();
      }
    } catch (error) {
      hilog.info(domainId, logTag,
        `Failed to LoginWithHuaweiIDButton, errCode: ${error.code}, errMessage: ${error.message}`);
      AlertDialog.show(
        {
          message: $r('app.string.service_error'),
          offset: { dx: 0, dy: -12 },
          alignment: DialogAlignment.Center,
          autoCancel: false,
          confirm: {
            value: $r('app.string.hwid_text_button_known'),
            action: () => {
            }
          }
        }
      );
    } finally {
      this.enableStatus = true;
    }
  }

  // Toast提示
  showToast(resource: Resource) {
    try {
      promptAction.showToast({
        message: resource,
        duration: 2000
      });
    } catch (error) {
      const message = (error as BusinessError).message;
      const code = (error as BusinessError).code;
      hilog.error(domainId, logTag, `Failed to showToast, errCode is ${code}, errMessage is ${message}`);
    }
  }

  // 跳转到其他登录页面
  jumpToOtherLoginPage(backPage: string) {
    // 设置返回页面 backPage
    const params: Record<string, Object> = { 'backPage': backPage };
    // 跳转到其它登录页面
    this.pageInfos?.pushPathByName('OtherLoginPage', params, backPage === 'QuickLoginPage');
  }

  // 从 rawfile 中获取隐私协议地址
  getProtocolUrl(privacyUrl: string): string {
    try {
      // 从 /AppScope/resources/rawfile 下读取文件
      const value: Uint8Array = getContext().resourceManager.getRawFileContentSync(this.srcPath);
      // 返回华为账号用户认证协议链接
      return JSON.parse(buffer.from(value.buffer).toString())[privacyUrl] as string;
    } catch (error) {
      hilog.error(domainId, logTag, `getProtocolUrl Error, Code: ${error.code}, Message: ${error.message}`);
      return ''
    }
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
                if (this.pageInfos && this.pageInfos.size() > 0) {
                  this.pageInfos.pop();
                }
              })
            })
          }
          .height(56)
          .padding({ top: 8, bottom: 8 })
          .width('100%')
          .margin({
            top: (this.isPhone && this.isLandScape || this.isDevice2in1) ? 0 : 36,
            left: this.isPhone && this.isLandScape ? -16 : 0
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
              .height(this.isPhone && this.isLandScape ? 80 : '100%')

              // 手机号及提示
              Column() {
                Text(this.quickLoginAnonymousPhone)
                  .fontSize(36)
                  .fontColor($r('sys.color.ohos_id_color_text_primary'))
                  .fontFamily($r('sys.string.ohos_id_text_font_family_medium'))
                  .fontWeight(FontWeight.Bold)
                  .lineHeight(48)
                  .textAlign(TextAlign.Center)
                  .maxLines(1)
                  .constraintSize({ maxWidth: '100%', minHeight: 48 })

                Text($r('app.string.bind_huaweiId_number'))
                  .fontSize(12)
                  .fontColor($r('sys.color.ohos_id_color_text_secondary'))
                  .fontFamily($r('sys.string.ohos_id_text_font_family_regular'))
                  .fontWeight(FontWeight.Regular)
                  .lineHeight(16)
                  .textAlign(TextAlign.Center)
                  .maxLines(1)
                  .constraintSize({ maxWidth: '100%' })
                  .margin({
                    top: 8
                  })
              }
              .margin({
                top: this.isPhone && this.isLandScape ? 32 : -36
              })
            }
            .width(this.isPhone && this.isLandScape ? '50%' : '100%')
            .height(this.isPhone && this.isLandScape ? '100%' : this.isBigDisplay ? '50%' : '40%')
            .justifyContent(this.isPhone && this.isLandScape ? FlexAlign.Center : FlexAlign.SpaceBetween);

            Column() {
              // 登陆两按钮
              Column() {
                // 一键登录
                Column() {
                  LoginWithHuaweiIDButton({
                    params: {
                      // 可自定义按钮样式
                      style: loginComponentManager.Style.BUTTON_CUSTOM,
                      extraStyle: {
                        buttonStyle: new loginComponentManager.ButtonStyle().loadingStyle({
                          show: true
                        })
                      },
                      loginType: loginComponentManager.LoginType.QUICK_LOGIN,
                      supportDarkMode: true
                    },
                    controller: this.controller
                  }).id('login_with_huaweiId_button')
                }
                .height(40)
                .width('100%')
                .constraintSize({
                  minHeight: 40,
                  maxWidth: 448
                })

                // 其它方式登录
                Column() {
                  Button({
                    type: ButtonType.Capsule,
                    stateEffect: true
                  }) {
                    Text($r('app.string.other_login_models'))
                      .fontColor($r('sys.color.ohos_id_color_text_primary'))
                      .fontFamily($r('sys.string.ohos_id_text_font_family_medium'))
                      .fontWeight(FontWeight.Medium)
                      .fontSize($r('sys.float.ohos_id_text_size_button1'))
                      .focusable(true)
                      .focusOnTouch(true)
                      .id('loginPanel_huawei_id_other_login_btn_text')
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .maxLines(1)
                      .padding({ left: 8, right: 8 })
                  }
                  .id('loginPanel_other_login_btn')
                  .fontColor($r('sys.color.font_primary'))
                  .fontFamily($r('sys.string.ohos_id_text_font_family_medium'))
                  .fontWeight(FontWeight.Medium)
                  .backgroundColor($r('sys.color.ohos_id_color_button_normal'))
                  .focusable(true)
                  .opacity(this.enableStatus ? 1 : 0.6)
                  .focusOnTouch(true)
                  .enabled(this.enableStatus)
                  .width('100%')
                  .constraintSize({
                    minHeight: 40,
                    maxWidth: 448
                  })
                  .opacity(this.enableStatus ? 1 : 0.6)
                  .onClick(() => {
                    // 跳转其他登录页
                    AvoidRepeatClick.avoidRepeatClick(() => {
                      // 跳转应用自定义登录页
                      if (this.enableStatus) {
                        const params: Record<string, Object> = { 'isFromQuickLogin': true };
                        this.pageInfos?.pushPathByName('OtherLoginPage', params, (popInfo: PopInfo) => {
                          if (popInfo.result) {
                            // 接收登录成功后的数据
                            hilog.info(domainId, logTag,
                              `pop to PrepareLoginPage result: ${JSON.stringify(popInfo.result)}}`);
                            this.pageInfos?.popToName('PrepareLoginPage', popInfo.result, true);
                          }
                        }, true);
                      }
                    });
                  })
                }.margin({ top: 16 })
              }
              .margin({
                top: this.isPhone && this.isLandScape ? 0 : 92
              })

              // 协议
              Row() {
                UserAgreement({
                  isSelected: this.isSelected,
                  privacyText: this.privacyText,
                  enableStatus: this.enableStatus,
                  onChange: (value) => {
                    this.checkboxChange(value);
                  }
                })
              }
              .margin({
                top: 24,
                bottom: this.isPhone && this.isLandScape ? 0 : 44
              })
            }
            .height(this.isPhone && this.isLandScape ? '100%' : (this.isBigDisplay ? '50%' : '60%'))
            .width(this.isPhone && this.isLandScape ? '42%' : '100%')
            .margin({
              left: this.isPhone && this.isLandScape ? 40 : 0
            })
            .justifyContent(this.isPhone && this.isLandScape ? FlexAlign.Center : FlexAlign.SpaceBetween)
          }
          .width('100%')
          .height('100%')
          .margin({ top: (this.isPhone && this.isLandScape || this.isDevice2in1) ? -56 : -92 })
        }
        .padding({
          left: this.isPhone && this.isLandScape ? 40 : 16,
          right: this.isPhone && this.isLandScape ? 40 : 16
        })
        .justifyContent(FlexAlign.SpaceBetween)
      }
      .backgroundColor('#F1F3F5')
      .width('100%')
      .height('100%')
    }
    .hideTitleBar(true)
    .onShown(() => {
      // 设置 userChange 事件的回调函数，
      onUserChange = this.onUserChange();
      // 设置 isQuickLoginPage 为 true
      this.isQuickLoginPage = true;
      // 监听 userChange 事件
      getContext().eventHub.on('userChange', onUserChange);
    })
    .onHidden(() => {
      hilog.info(domainId, logTag, 'QuickLoginPage onHidden');
      // 设置 isQuickLoginPage 为 false
      this.isQuickLoginPage = false;
      // 取消监听 userChange 事件
      getContext().eventHub.off('userChange', onUserChange);
    })
  }
}

/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
import type abilityCommon from '@ohos.app.ability.common';
import { authentication } from '@kit.AccountKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { UserInfo } from '../common/UserInfo';
import { AvoidRepeatClick } from '../common/AvoidRepeatClick';
import { BusinessError } from '@kit.BasicServicesKit';
import { showErrorMessage } from '../common/Utils';

const storage: LocalStorage = LocalStorage.getShared();

const logTag: string = 'PrepareLoginPage';
const domainId: number = 0x0000;

@Component
export struct PrepareLoginPage {
  cards: number[] = [72, 144, 88, 192];
  @State show: Resource | string = $r('app.string.login'); // 登录/注册、亲爱的用户、昵称
  @State hint: Resource | string = $r('app.string.login_for_enjoy_service'); // 登录享受更多服务、亲爱的用户上午好
  @LocalStorageLink('isLogin') isLogin: boolean = false;
  @LocalStorageProp('avatar') avatar?: string = undefined;
  @LocalStorageProp('nickName') nickName?: string = undefined;
  @LocalStorageLink('quickLoginAnonymousPhone') quickLoginAnonymousPhone?: string = undefined;
  loginData?: Record<string, Object>;
  @Consume('pageInfos') pageInfos: NavPathStack;
  @StorageProp('silentLoginMap') silentLoginMap: Map<string, UserInfo> = new Map<string, UserInfo>();
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  loading: boolean = false; // 请求匿名手机号接口响应状态

  aboutToAppear() {
    hilog.info(domainId, logTag, 'aboutToAppear');
  }

  async getQuickLoginAnonymousPhone(): Promise<string> {
    // 创建授权请求
    const authRequest = new authentication.HuaweiIDProvider().createAuthorizationWithHuaweiIDRequest();
    // 应用请求的用户信息
    authRequest.scopes = ['quickLoginAnonymousPhone'];
    // 一键登录场景下，forceAuthorization必须传false
    authRequest.forceAuthorization = false;
    const controller = new authentication.AuthenticationController();
    // 发起请求前，设置 loading 为 true
    this.loading = true;
    return new Promise((resolve, reject) => {
      controller.executeRequest(authRequest).then((response: authentication.AuthorizationWithHuaweiIDResponse) => {
        const quickLoginAnonymousPhone = response.data?.extraInfo?.quickLoginAnonymousPhone as string ?? '';
        const unionID = response.data?.unionID!;
        resolve(quickLoginAnonymousPhone);
        hilog.info(domainId, logTag,
          `Succeeded in authorize. unionID is ${unionID}, quickLoginAnonymousPhone is ${quickLoginAnonymousPhone}`);
        // 更新与匿名手机相关的 storage
        this.updateStorage(unionID, quickLoginAnonymousPhone);
      }).catch((error: BusinessError) => {
        reject(error);
      }).finally(() => {
        // 接口响应后修改 loading 为 false
        this.loading = false;
      })
    })
  }

  private updateStorage(unionID: string, quickLoginAnonymousPhone?: string) {
    const userInfo = (this.silentLoginMap.get(unionID) ?? { isSilentLogin: false }) as UserInfo;
    if (quickLoginAnonymousPhone !== '') {
      // 保存匿名手机号到 LocalStorage
      storage.setOrCreate('quickLoginAnonymousPhone', quickLoginAnonymousPhone);
      userInfo.quickLoginAnonymousPhone = quickLoginAnonymousPhone;
    }
    // 更新持久化数据 silentLoginMap
    this.silentLoginMap.set(unionID, userInfo);
  }

  /**
   * 跳转登录页面
   * */
  private async jumpLoginPage() {
    // 防重复点击
    if(this.loading) {
      return;
    }
    try {
      // 先获取匿名手机号
      const quickLoginAnonymousPhone = await this.getQuickLoginAnonymousPhone();
      if (quickLoginAnonymousPhone !== '') {
        // 获取匿名手机号，跳转一键登录页面
        hilog.info(domainId, logTag, 'Go to QuickLoginPage');
        this.pageInfos?.pushPathByName('QuickLoginPage',
          { 'quickLoginAnonymousPhone': quickLoginAnonymousPhone } as Record<string, Object>, true);
      } else {
        // 未获取到匿名手机号，跳转其他方式登录页面
        hilog.info(domainId, logTag, 'Go to OtherLoginPage');
        this.pageInfos?.pushPathByName('OtherLoginPage', null, true);
      }
    } catch (error) {
      if(error.code === authentication.AuthenticationErrorCode.ACCOUNT_NOT_LOGGED_IN) {
        // 华为账号未登录，跳转其他登录页面
        this.pageInfos?.pushPathByName('OtherLoginPage', null, true);
      } else {
        // 其他错误弹窗提示
        showErrorMessage(error);
      }
    }
  }

  // 跳转到个人信息页面 PersonalInfoPage
  private jumpPersonalInfo() {
    hilog.info(domainId, logTag, 'Go to PersonalInfoPage');
    this.pageInfos?.pushPathByName('PersonalInfoPage', null, true);
  }

  @Builder
  NavBar() {
    Flex({
      direction: FlexDirection.Row
    }) {
      Unit()
      Unit()
      Unit()
      Unit($r('app.media.ic_me'), '#CE0E2D')
    }
    .shadow({
      type: ShadowType.COLOR,
      color: '#ff807b7b',
      offsetX: 0,
      offsetY: 0,
      fill: true
    } as ShadowOptions)
    .width('100%')
    .height(80)
    .alignSelf(ItemAlign.Center)
    .margin({
      top: 40
    })
  }

  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.Bottom }) {
        Column() {
          Row() {
            Image((this.isLogin ? this.avatar ?? $r('app.media.dear_user') : $r('app.media.avatar')))
              .borderRadius(28)
              .width(56)
              .height(56)
            Column() {
              Row() {
                Text(this.isLogin ? this.nickName ?? $r('app.string.dearUser') : $r('app.string.login'))
                  .fontFamily('HarmonyHeiTi')
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('sys.color.ohos_id_color_text_primary'))
                  .fontSize($r('sys.float.ohos_id_text_size_headline9'))
                  .height(24)
                  .padding({ left: 12 })
              }.width('100%')

              Row() {
                Text(this.isLogin ? $r('app.string.dear_user_good_morning') : $r('app.string.login_for_enjoy_service'))
                  .fontFamily('HarmonyHeiTi')
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('sys.color.ohos_id_color_text_primary'))
                  .fontSize(12)
                  .height(18)
                  .padding({ left: 12 })
              }.width('100%')
            }.alignItems(HorizontalAlign.Start)
          }
          .height(80)
          .width('100%')
          .margin({
            top: 12
          })
          .onClick(() => {
            AvoidRepeatClick.avoidRepeatClick(() => {
              if (this.isLogin) {
                // 跳转到个人信息页面 PersonalInfoPage
                this.jumpPersonalInfo();
              } else {
                // 跳转到登录页面
                this.jumpLoginPage();
              }
            })
          })

          Scroll() {
            Column() {
              ForEach(this.cards, (item: number) => {
                Card(item)
              })
            }
            .height('100%')
            .constraintSize({
              minHeight: this.cards.reduce((p: number, c: number) => p + c + 12, 2)
            })
          }
          .layoutWeight(1)

          this.NavBar()
        }
        .alignItems(HorizontalAlign.Start)
        .backgroundColor('#F1F3F5')
        .padding({ left: 16, right: 16, top: this.statusBarHeight })
        .width('100%')
        .height('100%')
      }
    }.hideTitleBar(true)
    .onBackPressed(() => {
      // 手势返回直接退出应用
      hilog.info(domainId, logTag, 'PrepareLoginPage onBackPressed');
      try {
        (getContext() as abilityCommon.UIAbilityContext).terminateSelf();
      } catch (error) {
        hilog.error(domainId, logTag,
          `Failed to terminateSelf. errCode: ${error.code}, errMessage: ${error.message}`);
      }
      return true;
    })
  }
}

@Builder
function Card(cardHeight: number) {
  Row() {
  }
  .margin({ top: 12 })
  .padding({ left: 16, right: 16 })
  .height(cardHeight)
  .backgroundColor(Color.White)
  .borderRadius(20)
  .width('100%')
}

@Builder
function Unit(res?: Resource, color?: ResourceColor) {
  Column() {
    Image(res ?? $r('app.media.ic_me_normal'))
      .width(21)
      .height(21)
      .borderRadius(12)
      .opacity(0.6)

    Text('Tab')
      .fontSize(10)
      .lineHeight(13)
      .fontWeight(FontWeight.Regular)
      .fontColor(color ?? undefined)
      .textAlign(TextAlign.Center)
  }
  .alignItems(HorizontalAlign.Center)
  .width('25%')
  .height(52)
  .padding({
    top: 5,
    bottom: 5
  })
  .backgroundColor(Color.Transparent)
}

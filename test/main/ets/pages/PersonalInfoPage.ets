/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
import { hilog } from '@kit.PerformanceAnalysisKit';
import { UserInfo } from '../common/UserInfo';
import { AvoidRepeatClick } from '../common/AvoidRepeatClick';
import { AvatarAndNickname } from '../components/AvatarAndNickname';
import { Phone } from '../components/Phone';
import { Address } from '../components/Address';
import { InvoiceTitle } from '../components/InvoiceTitle';
import { MinorsProtection } from '../components/MinorsProtection';
import { SilentlyLoginSwitch } from '../components/SilentlyLoginSwitch';
import { minorsProtection, shippingAddress } from '@kit.AccountKit';

const logTag: string = 'PersonalInfoPage';
const domainId: number = 0x0000;

const storage: LocalStorage = LocalStorage.getShared();
// 定义页面宽度、边距常量
const FIRST_DISPLAY_WIDTH: number = 400;
const SECOND_DISPLAY_WIDTH: number = 800;
const FIRST_PADDING: number = 16;
const SECOND_PADDING: number = 24;
const THIRD_PADDING: number = 32;

@Component
export struct PersonalInfoPage {
  @LocalStorageLink('quickLoginAnonymousPhone') quickLoginAnonymousPhone?: string = '';
  @LocalStorageLink('isLogin') isLogin: boolean = false;
  @LocalStorageLink('avatar') avatar?: string = '';
  @LocalStorageLink('nickName') nickName?: string = '';
  @LocalStorageLink('isSilentLogin') isSilentLogin: boolean = false;
  @State address?: shippingAddress.AddressInfo = undefined;
  @State invoiceTitle?: string = '';
  @StorageLink('minorsProtectionMode') minorsProtectionMode: boolean = false; // 未成年人模式状态
  @StorageLink('availableTimeMode') availableTimeMode: boolean = true; // 可用时常状态
  @Consume('pageInfos') pageInfos?: NavPathStack;
  @StorageLink('silentLoginMap') silentLoginMap: Map<string, UserInfo> = new Map<string, UserInfo>();
  @LocalStorageProp('isLandScape') isLandScape: boolean = false;
  @LocalStorageProp('isPhone') isPhone: boolean = true;
  @LocalStorageProp('isBigDisplay') isBigDisplay: boolean = false;
  @LocalStorageProp('isDevice2in1') isDevice2in1: boolean = false;
  @LocalStorageProp('displayWidth') displayWidth: number = 0;
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;

  aboutToAppear() {
    hilog.info(domainId, logTag, 'aboutToAppear');
    this.address = storage.get<shippingAddress.AddressInfo>('address');
    this.invoiceTitle = storage.get<string>('invoiceTitle') ?? '';
  }

  onBackPress(): boolean | void {
    if (this.pageInfos && this.pageInfos.size() > 0) {
      this.pageInfos?.popToName('PrepareLoginPage', null, true);
      return true;
    }
  }

  // 更新持久化数据 silentLoginMap
  updateSilentLoginMap(unionID: string) {
    const userInfo: UserInfo = {
      avatar: this.avatar,
      nickName: this.nickName,
      quickLoginAnonymousPhone: storage.get('quickLoginAnonymousPhone') as string,
      isSilentLogin: this.isSilentLogin
    }
    this.silentLoginMap.set(unionID, userInfo);
  }


  private getMainBoxPadding(): number {
    if (this.displayWidth <= FIRST_DISPLAY_WIDTH) {
      return FIRST_PADDING;
    } else if (this.displayWidth > FIRST_DISPLAY_WIDTH && this.displayWidth <= SECOND_DISPLAY_WIDTH) {
      return SECOND_PADDING;
    } else {
      return THIRD_PADDING;
    }
  }

  // 退出登录
  logout() {
    // 修改登录状态
    this.isLogin = false;
    // 删除 LocalStorage 中的个人信息
    this.quickLoginAnonymousPhone = undefined;
    this.avatar = undefined;
    this.nickName = undefined;
    // 返回 PrepareLoginPage
    this.pageInfos?.popToName('PrepareLoginPage', true);
  }

  build() {
    NavDestination() {
      Column() {
        Scroll() {
          Column() {
            // 页面标题和返回键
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
              .margin({
                top: 8
              })
              .onClick(() => {
                AvoidRepeatClick.avoidRepeatClick(() => {
                  this.onBackPress();
                });
              })

              Text($r('app.string.personalInfo'))
                .fontSize($r('sys.float.ohos_id_text_size_headline8'))
                .fontWeight(FontWeight.Medium)
                .padding({ left: 8 })
            }.alignSelf(ItemAlign.Start)
            .height(56)

            // 头像和昵称
            AvatarAndNickname({
              avatar: this.avatar,
              nickName: this.nickName,
              onChange: (unionID) => {
                this.updateSilentLoginMap(unionID);
              }
            })

            // 手机号
            Phone({
              quickLoginAnonymousPhone: this.quickLoginAnonymousPhone,
              onChange: (unionID) => {
                this.updateSilentLoginMap(unionID);
              }
            })

            // 收货地址
            Address({
              address: this.address
            })

            // 发票抬头
            InvoiceTitle({
              invoiceTitle: this.invoiceTitle
            })

            // 使用canIUse和supportMinorsMode接口判断，不支持的设备环境不展示入口
            if (canIUse('SystemCapability.AuthenticationServices.HuaweiID.MinorsProtection')) {
              if(minorsProtection.supportMinorsMode()) {
                // 未成年模式
                MinorsProtection({
                  minorsProtectionMode: this.minorsProtectionMode,
                  availableTimeMode: this.availableTimeMode
                })
              }
            }

            // 静默登录开关
            SilentlyLoginSwitch({
              isSilentLogin: this.isSilentLogin,
              onChange: (unionID) => {
                this.updateSilentLoginMap(unionID);
              }
            })

            Row().layoutWeight(1)

            // 退出登录
            Row() {
              Button() {
                Text($r('app.string.logout'))
                  .fontWeight(FontWeight.Medium)
              }
              .backgroundColor('#e7e8ea')
              .fontColor('#CE0E2D')
              .width('100%')
              .height(40)
              .constraintSize({
                maxWidth: 448
              })
              .onClick(() => {
                AvoidRepeatClick.avoidRepeatClick(() => {
                  this.logout();
                });
              })
            }
            .padding({
              bottom: this.isDevice2in1 ? 12 : 44,
              top: 24
            })
          }
        }
      }
      .padding({
        left: this.getMainBoxPadding(),
        right: this.getMainBoxPadding(),
        top: this.statusBarHeight
      })
      .alignItems(HorizontalAlign.Start)
      .backgroundColor('#F1F3F5')
      .height('100%')
    }.hideTitleBar(true)
    .backgroundColor($r('sys.color.ohos_id_color_panel_bg'))
  }
}

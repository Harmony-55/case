/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
import { hilog } from '@kit.PerformanceAnalysisKit';
import { display, promptAction } from '@kit.ArkUI';
import { authentication, minorsProtection } from '@kit.AccountKit';
import { util } from '@kit.ArkTS';
import { BusinessError } from '@kit.BasicServicesKit';
import { getUnionID } from '../common/Utils';
import { QuickLoginPage } from './QuickLoginPage';
import { OtherLoginPage } from './OtherLoginPage';
import { PersonalInfoPage } from './PersonalInfoPage';
import { ProtocolWebView } from './ProtocolWebView';
import { PrepareLoginPage } from './PrepareLoginPage';
import { UserInfo } from '../common/UserInfo';

const storage: LocalStorage = LocalStorage.getShared();
// 持久化存储当前数据,存储当前应用的未成年人模式开关状态
PersistentStorage.persistProp('minorsProtectionMode', false);
// 持久化存储当前数据,存储当前应用的可用时长开关状态
PersistentStorage.persistProp('availableTimeMode', true);
// 使用持久化数据模拟静默登录
PersistentStorage.persistProp('silentLoginMap', new Map<string, UserInfo>([]));
const logTag: string = 'HomePage';
const domainId: number = 0x0000;
const CHECK_PHONE: number = 600;
const CHECK_BIG_DISPLAY: number = 1000;
const CHECK_DEVICE2IN1: number = 1440;

@Entry(storage)
@Component
struct HomePage {
  @Provide('pageInfos') pageInfos: NavPathStack = new NavPathStack();
  @LocalStorageLink('isLandScape') isLandScape: boolean = false;
  @LocalStorageLink('isPhone') isPhone: boolean = true;
  @LocalStorageLink('isBigDisplay') isBigDisplay: boolean = false;
  @LocalStorageLink('isDevice2in1') isDevice2in1: boolean = false;
  @LocalStorageLink('displayWidth') displayWidth: number = 0;
  @LocalStorageProp('isQuickLoginPage') isQuickLoginPage: boolean = false; // 是否在一键登录页面
  @LocalStorageLink('isLogin') isLogin: boolean = false;
  @StorageProp('silentLoginMap') silentLoginMap: Map<string, UserInfo> = new Map<string, UserInfo>([]);
  @StorageLink('minorsProtectionMode') minorsProtectionMode: boolean = false; // 未成年人模式状态
  @StorageLink('availableTimeMode') availableTimeMode: boolean = true; // 可用时长状态
  unionID?: string = undefined;

  aboutToAppear() {
    hilog.info(domainId, logTag, 'HomePage aboutToAppear');
    // aboutToAppear生命周期调用未成年人模式接口getMinorsProtectionInfoSync查询未成年人模式状态
    this.getMinorsProtectionInfoSync();
  }

  /**
   * 获取未成年人模式相关信息
   */
  private getMinorsProtectionInfoSync() {
    if (canIUse('SystemCapability.AuthenticationServices.HuaweiID.MinorsProtection')) {
      // 判断当前设备环境是否支持未成年人模式
      if (!minorsProtection.supportMinorsMode()) {
        hilog.info(domainId, logTag,
          'The current device environment does not support the youth mode, please check the current device environment.');
        return;
      }

      // 调用getMinorsProtectionInfoSync查询未成年人模式状态
      const minorsProtectionInfo: minorsProtection.MinorsProtectionInfo =
        minorsProtection.getMinorsProtectionInfoSync();
      // 获取未成年人模式开启状态
      const minorsProtectionMode: boolean = minorsProtectionInfo.minorsProtectionMode;
      hilog.info(domainId, logTag, `Succeeded in getting minorsProtectionMode is: ${minorsProtectionMode}`);
      if (minorsProtectionInfo.minorsProtectionMode && !this.minorsProtectionMode) {
        promptAction.showToast({ message: $r("app.string.openMinorProtection") })
      }
      if (!minorsProtectionInfo.minorsProtectionMode && this.minorsProtectionMode) {
        promptAction.showToast({ message: $r("app.string.closeMinorProtection") })
      }
      this.minorsProtectionMode = minorsProtectionInfo.minorsProtectionMode;
      // 未成年人模式已开启，获取年龄段信息
      if (minorsProtectionMode) {
        const ageGroup: minorsProtection.AgeGroup | undefined = minorsProtectionInfo.ageGroup;
        if (ageGroup) {
          hilog.info(domainId, logTag, `Succeeded in getting lowerAge is: ${ageGroup.lowerAge}`);
          hilog.info(domainId, logTag, `Succeeded in getting upperAge is: ${ageGroup.upperAge}`);
        }
      } else {
        // 未成年人模式未开启，建议应用跟随系统未成年人模式,展示正常内容
      }
    } else {
      hilog.info(domainId, logTag,
        'The current device does not support the invoking of the getMinorsProtectionInfoSync interface.');
    }
  }

  onPageShow(): void {
    hilog.info(domainId, logTag, `onPageShow`);
    if (this.isQuickLoginPage) {
      // 若当前页面是一键登录页面，需要判断当前用户与之前登录的用户是否一致
      getUnionID().then(unionID => {
        if (this.unionID !== unionID) {
          // 用户切换了华为账号
          // 通知一键登录页面切换账号
          getContext().eventHub.emit('userChange', false);
          // 修改unionID
          this.unionID = unionID;
        }
      }).catch((error: BusinessError) => {
        if (error.code === authentication.AuthenticationErrorCode.ACCOUNT_NOT_LOGGED_IN) {
          // 华为账号未登录，通知一键登录页面跳转到其他登录页面
          getContext().eventHub.emit('userChange', true);
        }
      })
    }
  }

  onBackPress(): boolean | void {
    hilog.info(domainId, logTag, 'HomePage onBackPress');
    return true;
  }

  // 更新屏幕信息
  private setDeviceDisplayData() {
    const displayObj: display.Display = display.getDefaultDisplaySync();
    const orientation: display.Orientation = displayObj.orientation;
    const width: number = px2vp(displayObj.width);
    const height: number = px2vp(displayObj.height);
    this.displayWidth = width;
    this.isLandScape =
      orientation === display.Orientation.LANDSCAPE || orientation === display.Orientation.LANDSCAPE_INVERTED;
    this.isPhone = width < CHECK_PHONE || height < CHECK_PHONE;
    this.isBigDisplay = width > CHECK_BIG_DISPLAY;
    this.isDevice2in1 = width >= CHECK_DEVICE2IN1;
  }

  // 从持久化数据中读取用户信息，写入 localStorage 中
  private setUserInfo(unionID: string) {
    if (this.silentLoginMap.has(unionID)) {
      const userInfo = this.silentLoginMap.get(unionID) as UserInfo;
      storage.setOrCreate('isSilentLogin', userInfo.isSilentLogin);
      // 如果用户之前勾选了静默登录
      if (userInfo.isSilentLogin) {
        // 修改登录数据为已登录
        this.isLogin = true;
        // 读取持久化数据存入 LocalStorage
        storage.setOrCreate('avatar', userInfo.avatar);
        storage.setOrCreate('nickName', userInfo.nickName);
        storage.setOrCreate('quickLoginAnonymousPhone', userInfo.quickLoginAnonymousPhone);
      }
    }
  }

  // 静默登录
  silentLogin() {
    // 创建登录请求，并设置参数
    const loginRequest = new authentication.HuaweiIDProvider().createLoginWithHuaweiIDRequest();
    // false表示当用户未登录华为账号时，不会拉起华为账号登录界面；直接返回1001502001错误码。
    loginRequest.forceLogin = false;
    // 用于防跨站点请求伪造。
    loginRequest.state = util.generateRandomUUID();
    // 执行登录请求
    try {
      const controller = new authentication.AuthenticationController();
      controller.executeRequest(loginRequest).then((response: authentication.LoginWithHuaweiIDResponse) => {
        const loginWithHuaweiIDResponse = response as authentication.LoginWithHuaweiIDResponse;
        const state = loginWithHuaweiIDResponse.state;
        if (state != undefined && loginRequest.state != state) {
          hilog.error(domainId, logTag, `Failed to login. The state is different, response state: ${state}`);
          return;
        }
        hilog.info(domainId, logTag, 'Succeeded in logging in.');
        const loginWithHuaweiIDCredential = loginWithHuaweiIDResponse.data!;
        const code = loginWithHuaweiIDCredential.authorizationCode;
        const idToken = loginWithHuaweiIDCredential.idToken;
        const openID = loginWithHuaweiIDCredential.openID;
        const unionID = loginWithHuaweiIDCredential.unionID;
        // 开发者处理code, idToken, openID, unionID
        // ...
        // 保存 unionID
        this.unionID = unionID;
        // 使用持久化数据模拟静默登录
        this.setUserInfo(unionID);
      }).catch((error: BusinessError) => {
        this.dealAllError(error);
      }).finally(() => {
        this.pageInfos.pushPathByName('PrepareLoginPage', null, false);
      })
    } catch (error) {
      this.dealAllError(error);
    }
  }

  // 错误处理
  dealAllError(error: BusinessError): void {
    hilog.error(domainId, logTag, `Failed to login, errorCode: ${error.code}, errorMsg: ${error.message}`);
  }

  @Builder
  PageMap(name: string, params?: Record<string, Object>) {
    if (name === 'PrepareLoginPage') {
      PrepareLoginPage({
        loginData: params
      })
    } else if (name === 'QuickLoginPage') {
      QuickLoginPage({
        params: params
      })
    } else if (name === 'OtherLoginPage') {
      OtherLoginPage({
        params: params
      })
    } else if (name === 'PersonalInfoPage') {
      PersonalInfoPage()
    } else if (name === 'ProtocolWebView') {
      ProtocolWebView({
        params: params
      })
    }
  }

  build() {
    Navigation(this.pageInfos) {
    }
    .onSizeChange(() => {
      this.setDeviceDisplayData();
    })
    .onAppear(() => {
      this.silentLogin();
    })
    .titleMode(NavigationTitleMode.Full)
    .hideTitleBar(true)
    .hideToolBar(true)
    .mode(NavigationMode.Stack)
    .navDestination(this.PageMap)
  }
}

/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
import { hilog } from '@kit.PerformanceAnalysisKit';
import { AvoidRepeatClick } from '../common/AvoidRepeatClick';
import { authentication } from '@kit.AccountKit';
import { util } from '@kit.ArkTS';
import { BusinessError } from '@kit.BasicServicesKit';
import { cancelAuthorization, showErrorMessage } from '../common/Utils';

const storage: LocalStorage = LocalStorage.getShared();

const domainId: number = 0x0000;
const logTag: string = 'Phone';

@Component
export struct Phone {
  @Link quickLoginAnonymousPhone: string;
  onChange?: (unionID: string) => void; // 授权后更新用户信息的回调

  private getPhone() {
    // 创建授权请求，并设置参数
    const authRequest: authentication.AuthorizationWithHuaweiIDRequest =
      new authentication.HuaweiIDProvider().createAuthorizationWithHuaweiIDRequest();
    // 获取手机号需要传如下scope，传参数之前需要先申请对应scope权限,才能返回对应数据
    authRequest.scopes = ['phone'];
    // 获取code需传如下permission
    authRequest.permissions = ['serviceauthcode'];
    // forceAuthorization参数用来控制是否拉起授权页面
    authRequest.forceAuthorization = true;
    // 用于防跨站点请求伪造，推荐采用如下方式给state赋值
    authRequest.state = util.generateRandomUUID();

    try {
      const controller: authentication.AuthenticationController =
        new authentication.AuthenticationController(getContext(this));
      controller.executeRequest(authRequest)
        .then((data: authentication.AuthenticationResponse) => {
          const authorizationWithHuaweiIDResponse = data as authentication.AuthorizationWithHuaweiIDResponse;
          const state: string = authorizationWithHuaweiIDResponse.state!;
          if (state != undefined && authRequest.state != state) {
            hilog.error(domainId, logTag, 'Failed to authorize. The state is different');
            return;
          }
          const authorizationWithHuaweiIDCredential: authentication.AuthorizationWithHuaweiIDCredential =
            authorizationWithHuaweiIDResponse.data!;
          const code: string = authorizationWithHuaweiIDCredential.authorizationCode!;
          // 获取code后需要将code传给应用服务器，调用华为账号服务器接口换取Access Token，然后再获取用户手机号。
          // ...
          // 本示例仅展示授权后的效果，并非真正获取了手机号
          const quickLoginAnonymousPhone = storage.get('quickLoginAnonymousPhone') as string ?? '';
          this.quickLoginAnonymousPhone = quickLoginAnonymousPhone !== '' ? quickLoginAnonymousPhone : '180******00';
          // 更新持久化数据
          if(this.onChange) {
            this.onChange(authorizationWithHuaweiIDResponse.data?.unionID as string);
          }
        })
        .catch((error: BusinessError) => {
          showErrorMessage(error);
        })
    } catch (error) {
      hilog.error(domainId, logTag,
        `Failed to authorize. errCode: ${error.code}, errMessage: ${error.message}`);
    } finally {
      // 本示例为演示授权时的弹窗，需要授权后再取消授权，实际开发无需如此
      cancelAuthorization();
    }
  }

  build() {
    Row() {
      Text($r('app.string.phone'))
        .fontSize($r('sys.float.ohos_id_text_size_sub_title2'))
        .fontWeight(FontWeight.Medium)
        .height('100%')
      Row() {
        Text(this.quickLoginAnonymousPhone)
          .fontSize($r('sys.float.ohos_id_text_size_sub_title3'))
          .fontColor($r('sys.color.ohos_id_color_text_secondary'))
          .height(19)
          .width(100)
          .padding({ left: 20 })
        Image($r('app.media.ic_public_arrow_right'))
          .fillColor($r('sys.color.ohos_id_color_foreground'))
          .opacity(0.2)
          .width(12)
          .height(24)
          .margin({ left: 4 })
      }
      .width(115)
    }
    .width('100%')
    .height(56)
    .padding({
      left: 12,
      right: 12,
      top: 4,
      bottom: 4
    })
    .margin({ top: 16 })
    .backgroundColor(Color.White)
    .justifyContent(FlexAlign.SpaceBetween)
    .borderRadius(20)
    .onClick(() => {
      AvoidRepeatClick.avoidRepeatClick(() => {
        this.getPhone();
      });
    })
  }
}
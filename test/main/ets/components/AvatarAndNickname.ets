/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
import { hilog } from '@kit.PerformanceAnalysisKit';
import { AvoidRepeatClick } from '../common/AvoidRepeatClick';
import { authentication } from '@kit.AccountKit';
import { util } from '@kit.ArkTS';
import { BusinessError } from '@kit.BasicServicesKit';
import { cancelAuthorization, showErrorMessage } from '../common/Utils';


const domainId: number = 0x0000;
const logTag: string = 'AvatarAndNickname';

@Component
export struct AvatarAndNickname {
  @Link avatar: string;
  @Link nickName: string;
  onChange?: (unionID: string) => void; // 授权后更新用户信息的回调

  private getAvatarAndNickName(): void {
    // 创建授权请求，并设置参数
    const authRequest: authentication.AuthorizationWithHuaweiIDRequest =
      new authentication.HuaweiIDProvider().createAuthorizationWithHuaweiIDRequest();
    // 获取头像昵称需传如下scope
    authRequest.scopes = ['profile'];
    // forceAuthorization参数用来控制是否拉起授权页面
    authRequest.forceAuthorization = true;
    // 用于防跨站点请求伪造，推荐采用如下方式给state赋值
    authRequest.state = util.generateRandomUUID();

    // 执行授权请求
    try {
      const controller: authentication.AuthenticationController =
        new authentication.AuthenticationController(getContext(this));
      controller.executeRequest(authRequest)
        .then((data: authentication.AuthenticationResponse) => {
          const authorizationWithHuaweiIDResponse = data as authentication.AuthorizationWithHuaweiIDResponse;
          const state: string = authorizationWithHuaweiIDResponse.state!;
          if (authRequest.state != state) {
            hilog.error(domainId, logTag, 'Failed to authorize. The state is different');
            return;
          }
          const authorizationWithHuaweiIDCredential: authentication.AuthorizationWithHuaweiIDCredential =
            authorizationWithHuaweiIDResponse.data!;
          this.avatar = authorizationWithHuaweiIDCredential.avatarUri!;
          this.nickName = authorizationWithHuaweiIDCredential.nickName!;
          const unionID = authorizationWithHuaweiIDResponse.data?.unionID as string;
          if (this.onChange !== undefined) {
            this.onChange(unionID);
          }
        })
        .catch((error: BusinessError) => {
          showErrorMessage(error);
        });
    } catch (error) {
      hilog.error(domainId, logTag,
        `Failed to authorize. errCode: ${error.code}, errMessage: ${error.message}`);
    } finally {
      // 本示例为演示授权时的弹窗，需要授权后再取消授权，实际开发无需如此
      cancelAuthorization();
    }
  }

  build() {
    // 头像和昵称
    Row() {
      Row() {
        Image(this.avatar ? this.avatar : $r('app.media.dear_user'))
          .borderRadius(20)
          .height(40)
          .width(40)
          .margin({
            left: 12,
            right: $r('sys.float.ohos_id_elements_margin_horizontal_l')
          })

        Text(this.nickName ? this.nickName : $r('app.string.dearUser'))
          .fontSize($r('sys.float.ohos_id_text_size_sub_title2'))
          .fontWeight(FontWeight.Medium)
          .height('100%')
      }

      Image($r('app.media.ic_public_arrow_right'))
        .fillColor($r('sys.color.ohos_id_color_foreground'))
        .opacity(0.2)
        .width(12)
        .height(24)
    }
    .width('100%')
    .height(64)
    .padding({ left: 8, right: 12 })
    .margin({ top: 16 })
    .backgroundColor(Color.White)
    .justifyContent(FlexAlign.SpaceBetween)
    .borderRadius(20)
    .onClick(() => {
      AvoidRepeatClick.avoidRepeatClick(() => {
        this.getAvatarAndNickName();
      });
    })
  }
}
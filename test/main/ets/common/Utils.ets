/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { authentication } from '@kit.AccountKit';
import { promptAction } from '@kit.ArkUI';
import { util } from '@kit.ArkTS';
import { ErrorCode } from '../common/ErrorCodeEntity';

const domainId: number = 0x0000;
const logTag: string = 'Utils';

const userCanceled: number[] = [
  ErrorCode.SHIPPING_ADDRESS_USER_CANCELED, // 用户取消获取收货地址
  ErrorCode.INVOICE_ASSISTANT_USER_CANCELED, // 用户取消获取发票抬头
  ErrorCode.AUTHENTICATION_USER_CANCELED // 用户取消授权
];

const networkError: number[] = [
  ErrorCode.SHIPPING_ADDRESS_NETWORK_ERROR, // 获取收货地址接口网络异常
  ErrorCode.AUTHENTICATION_NETWORK_ERROR, // 授权接口网络异常
  ErrorCode.INVOICE_ASSISTANT_NETWORK_ERROR // 获取发票抬头接口网络异常
];

export function showErrorMessage(error: BusinessError): void {
  hilog.error(domainId, logTag,
    `Failed to authorize. BusinessError Code: ${error.code}, message: ${error.message}`);
  if (networkError.includes(error.code)) {
    // 网络异常用 AlertDialog 提示
    AlertDialog.show({
      message: $r('app.string.hwid_no_internet_connect'),
      offset: { dx: 0, dy: -12 },
      alignment: DialogAlignment.Center,
      autoCancel: false,
      confirm: {
        value: $r('app.string.hwid_text_button_known'),
        action: () => {
        }
      }
    })
  } else if (!userCanceled.includes(error.code)) {
    try {
      // 其他非用户取消操作的错误类型都用 showToast 提示
      promptAction.showToast({ message: error.message, duration: 2000 });
    } catch (error) {
      const message = (error as BusinessError).message;
      const code = (error as BusinessError).code;
      hilog.error(domainId, logTag, `Failed to showToast, errCode is ${code}, errMessage is ${message}`);
    }
  }
}

// 取消授权
export function cancelAuthorization(): void {
  // 创建取消授权请求，并设置参数
  let cancelRequest: authentication.CancelAuthorizationRequest =
    new authentication.HuaweiIDProvider().createCancelAuthorizationRequest();
  // 用于防跨站点请求伪造，推荐采用如下方式给state赋值
  cancelRequest.state = util.generateRandomUUID();
  // 执行请求
  try {
    let controller: authentication.AuthenticationController = new authentication.AuthenticationController();
    controller.executeRequest(cancelRequest).then((data: authentication.AuthenticationResponse) => {
      let cancelAuthorizationResponse = data as authentication.CancelAuthorizationResponse;
      let state: string = cancelAuthorizationResponse.state!;
      if (cancelRequest.state != state) {
        hilog.error(domainId, logTag, 'Failed to cancel. The state is different');
        return;
      }
    }).catch((err: BusinessError) => {
      hilog.error(domainId, logTag,
        `Failed to cancel. ErrCode is ${err.code}, errMessage is ${err.message}`);
    })
  } catch (err) {
    hilog.error(domainId, logTag, `Failed to cancel. ErrCode is ${err.code}, errMessage is ${err.message}`);
  }
}

// 通过授权接口获取当前登录华为账号的用户unionID
export function getUnionID(): Promise<string> {
  return new Promise((resolve, reject) => {
    const authRequest: authentication.AuthorizationWithHuaweiIDRequest =
      new authentication.HuaweiIDProvider().createAuthorizationWithHuaweiIDRequest();
    // 设置scope为openid，openid无需申请权限就可使用
    authRequest.scopes = ['openid'];
    // forceAuthorization 参数用来控制是否拉起授权页面
    authRequest.forceAuthorization = false;
    // 用于防跨站点请求伪造，推荐采用如下方式给state赋值
    authRequest.state = util.generateRandomUUID();

    // 执行授权请求
    new authentication.AuthenticationController(getContext()).executeRequest(authRequest)
      .then((data: authentication.AuthenticationResponse) => {
        const authorizationWithHuaweiIDResponse = data as authentication.AuthorizationWithHuaweiIDResponse;
        const state: string = authorizationWithHuaweiIDResponse.state!;
        if (authRequest.state !== state) {
          hilog.error(domainId, logTag, 'Failed to authorize. The state is different');
          reject({ message: 'The state is different', code: 0 } as BusinessError);
        } else {
          const unionID = authorizationWithHuaweiIDResponse.data?.unionID as string;
          resolve(unionID);
        }
      })
      .catch((error: BusinessError) => {
        hilog.error(domainId, logTag, `Failed to authorize. errCode: ${error.code}, errMessage: ${error.message}`);
        reject(error);
      });
  });
}

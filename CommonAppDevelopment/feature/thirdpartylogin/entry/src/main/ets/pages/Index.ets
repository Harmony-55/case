import { hilog } from '@kit.PerformanceAnalysisKit';
import { IQQOpenApi, AuthResponse, AuthResult, AuthResultType, ApiCallback, UserInfoJson } from '@tencent/qq-open-sdk';
import { QQOpenApiHolder } from '../util/QQOpenApiApiHolder';
import { AccessTokenJson, HttpUtils } from '../util/HttpUtils';
import promptAction from '@ohos.promptAction';

const TAG = "Demo.IndexPage"

@Entry
@Component
struct Index {
  @State headSrc: string | Resource = $r("app.media.app_icon")
  @State nick: string = "未登录"
  @State isLogin: boolean = false
  @State forceWebAuth: boolean = false // 强制使用web页面授权
  @State useQrcode: boolean = false // 使用扫码授权
  qqOpenApi: IQQOpenApi = QQOpenApiHolder.getInstance()
  accessToken: string = ""
  openId: string = ""
  // 获取互联用户信息回调
  iuListener: ApiCallback<string> = {
    onComplete: (response: string): void => {
      const json: UserInfoJson = JSON.parse(response)
      hilog.info(0x0000, TAG, "json %{public}s", JSON.stringify(json))

      if (json) {
        if (json.ret == 0 && json.nickname != null && json.figureurl_2 != null) {
          this.nick = json.nickname
          this.headSrc = json.figureurl_2
          this.isLogin = true
          return
        }
      }
    },
    onError: (msg: string | null): void => {
      if (msg == null || msg.length == 0) {
        msg = "登录失败"
      }
      this.reset()
      this.alert(msg)
    },
    onCancel: (msg: string | null): void => {
      if (msg == null || msg.length == 0) {
        msg = "用户取消登录"
      }
      this.alert(msg)
    }
  }
  // 互联授权登录回调监听
  loginListener: ApiCallback<AuthResponse> = {
    onComplete: (response: AuthResponse): void => {
      hilog.info(0x0000, TAG, `onComplete response: ${JSON.stringify(response)}`);
      let authResponse = response
      if (authResponse.authCode) {
        HttpUtils.getAccessToken(this.qqOpenApi.appId.toString(), authResponse.authCode)
          .then((value: AccessTokenJson) => {
            hilog.info(0x0000, TAG, "code get token : " + JSON.stringify(value))
            this.qqOpenApi.getUserInfo(value.access_token, value.openid, this.iuListener)
          }).catch((error: string) => {
          hilog.info(0x0000, TAG, "code get token error msg: " + error)
        })
      }

      promptAction.showToast({
        message: "获取code成功：" + authResponse.authCode
      })
    },
    onError: (msg: string | null): void => {
      this.alert(`onError msg: ${msg}`);
    },
    onCancel: (msg: string | null): void => {
      this.alert(`onCancel msg: ${msg}`);
    }
  }

  onPageShow(): void {
    // this.qqOpenApi.handleAuthResult(router.getParams())
    hilog.debug(0x0000, TAG, "isQQInstalled: " + this.qqOpenApi.isQQInstalled())
  }

  alert(message: string) {
    AlertDialog.show({
      message: message,
      backgroundColor: $r('sys.color.ohos_id_color_dialog_bg'),
      backgroundBlurStyle: BlurStyle.NONE
    })
  }

  build() {
    Column({ space: 10 }) {
      Row({ space: 10, }) {
        Image(this.headSrc)
          .width(60).height(60)
          .clipShape(new Circle({ width: '100%', height: '100%' }))
          .objectFit(ImageFit.Fill)

        Text(this.nick)
          .baselineOffset(0)
          .fontSize(16)
          .padding(10)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }.width('80%')

      Row() {
        Toggle({ type: ToggleType.Checkbox, isOn: false })
        Text("用户是否已勾选使用协议")
          .height(50)
          .fontSize(16)
      }.margin(16).visibility(Visibility.None)

      Stack().height(116)

      Row() {
        Toggle({ type: ToggleType.Checkbox, isOn: this.forceWebAuth }).onChange((isOn) => {
          this.forceWebAuth = isOn
          if (!isOn) {
            this.useQrcode = false
          }
        })
        Text("强制使用网页授权")
          .fontSize(16)
      }.width('80%')
      .visibility(this.isLogin ? Visibility.Hidden : Visibility.Visible)

      Row() {
        Toggle({ type: ToggleType.Checkbox, isOn: this.useQrcode }).onChange((isOn) => {
          this.useQrcode = isOn
          if (isOn) {
            this.forceWebAuth = true
          }
        })
        Text("扫码授权(网页授权时生效)")
          .fontSize(16)
      }.width('80%')
      .visibility(this.isLogin ? Visibility.Hidden : Visibility.Visible)


      Button(this.isLogin ? "退出登录" : "登录").width('80%').onClick((event) => {
        if (this.isLogin) {
          this.reset()
        } else {
          this.onClickAuthBtn()
        }
      }).margin({ top: 16 })

    }.width('100%').height('60%').justifyContent(FlexAlign.Center)
  }

  onClickAuthBtn = () => {
    // this.testLoginWithPromise();
    this.testLoginWithCallback();
  }

  testLoginWithPromise() {
    this.qqOpenApi.login(this.getUIContext(), {
      scope: "all",
      useQrCode: this.useQrcode,
      networkTimeout: 0,
      forceWebLogin: this.forceWebAuth
    })
      .then((result: AuthResult) => {
        hilog.info(0x0000, TAG, "testLoginWithPromise then : " + JSON.stringify(result))
        if (result.type == AuthResultType.Success) {
          let code: string | undefined = result.authResponse?.authCode
          if (code) {
            HttpUtils.getAccessToken(this.qqOpenApi.appId.toString(), code)
              .then((value: AccessTokenJson) => {
                hilog.info(0x0000, TAG, "code get token : " + JSON.stringify(value))
                this.qqOpenApi.getUserInfo(value.access_token, value.openid, this.iuListener)
              }).catch((error: string) => {
              hilog.info(0x0000, TAG, "code get token error msg: " + error)
            })
          }
        } else if (result.type == AuthResultType.Cancel) {
          this.alert(result.message ?? "")
        } else if (result.type == AuthResultType.Error) {
          this.alert(result.message ?? "")
        }
      }).catch(() => {

    })
  }

  testLoginWithCallback() {
    this.qqOpenApi.login(this.getUIContext(), {
      scope: "all",
      useQrCode: this.useQrcode,
      networkTimeout: 0,
      forceWebLogin: this.forceWebAuth
    }, this.loginListener)
  }

  reset() {
    this.isLogin = false
    this.nick = "未登录"
    this.headSrc = $r("app.media.app_icon")
    this.accessToken = ""
    this.openId = ""
  }
}
import http from '@ohos.net.http';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { JSON } from '@kit.ArkTS';

const TAG = "HttpUtils"

/**
 * 业务在互联开发者申请应用时，平台分配的 appKey
 * 注意：该 appKey 应该放在业务后台，此处只是 demo 中用于演示模拟业务后台流程
 */
const APP_KEY = "your appKey"

export class HttpUtils {
  private constructor() {
  }

  /**
   * 模拟业务后台使用 appKey + authCode 获取用户授权票据 accessToken <br>
   * APP_KEY 互联提供的appKey（注意该appKey需要放于业务后台，不能泄漏，否则有安全风险。此处代码为模拟业务后台，业务实际使用时请勿在客户端中直接请求accessToken）
   * @param appId 业务申请的互联appId
   * @param authCode
   * @returns
   */
  static getAccessToken(appId: string, authCode: string): Promise<AccessTokenJson> {

    let url = "https://graph.qq.com/oauth2.0/token?grant_type=authorization_code&fmt=json&need_openid=1"
      + "&client_id=" + appId
      + "&client_secret=" + APP_KEY
      + "&code=" + authCode
      + "&redirect_uri=" + encodeURIComponent("auth://tauth.qq.com/")
    HttpUtils.log("url: " + url)


    // 每一个httpRequest对应一个HTTP请求任务，不可复用
    let httpRequest = http.createHttp();
    // 用于订阅HTTP响应头，此接口会比request请求先返回。可以根据业务需要订阅此消息
    // 从API 8开始，使用on('headersReceive', Callback)替代on('headerReceive', AsyncCallback)。 8+
    httpRequest.on('headersReceive', (header) => {
      console.info('header: ' + JSON.stringify(header));
    });

    let promise = new Promise<AccessTokenJson>((resolve, reject) => {
      httpRequest.request(
        // 填写HTTP请求的URL地址，可以带参数也可以不带参数。URL地址需要开发者自定义。请求的参数可以在extraData中指定
        url,
        {
          method: http.RequestMethod.GET, // 可选，默认为http.RequestMethod.GET
          // 开发者根据自身业务需要添加header字段
          header: {
            'Content-Type': 'application/json'
          },
          // 当使用POST请求时此字段用于传递请求体内容，具体格式与服务端协商确定
          // extraData: "data to send",
          // expectDataType: http.HttpDataType.STRING, // 可选，指定返回数据的类型
          usingCache: true, // 可选，默认为true
          priority: 1, // 可选，默认为1
          connectTimeout: 60000, // 可选，默认为60000ms
          readTimeout: 60000, // 可选，默认为60000ms
          usingProtocol: http.HttpProtocol.HTTP1_1, // 可选，协议类型默认值由系统自动指定
          usingProxy: false, // 可选，默认不使用网络代理，自API 10开始支持该属性
        }, (err: BusinessError, data: http.HttpResponse) => {
        if (data) {
          // data.result为HTTP响应内容，可根据业务需要进行解析
          HttpUtils.log('Result:' + data.result);
          HttpUtils.log('code:' + data.responseCode);
          // data.header为HTTP响应头，可根据业务需要进行解析
          HttpUtils.log('header:' + JSON.stringify(data.header));
          // 当该请求使用完毕时，调用destroy方法主动销毁
          if (data.responseCode == 200) {
            if (data.result != null) {
              HttpUtils.log("success: " + data.result)
              resolve(JSON.parse(data.result as string) as AccessTokenJson)
            } else {
              HttpUtils.log("fail result is null")
              reject()
            }
          } else {
            HttpUtils.log("fail code not 200, is " + data.responseCode)
            reject()
          }
          httpRequest.destroy();
        } else {
          HttpUtils.log('error:' + JSON.stringify(err));
          // 取消订阅HTTP响应头事件
          httpRequest.off('headersReceive');
          // 当该请求使用完毕时，调用destroy方法主动销毁
          httpRequest.destroy();
          reject()
        }
      })
    })

    return promise


  }

  private static log(msg: string) {
    hilog.debug(0x0000, TAG, msg)
  }
}

export interface AccessTokenJson {
  access_token: string;
  expires_in: number;
  openid: string;
  refresh_token: string;
}
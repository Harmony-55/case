import { IQQOpenApi, QQOpenApiFactory } from '@tencent/qq-open-sdk'

export class QQOpenApiHolder {
  static appId = 102061317 // sdk demo

  private static tencent: IQQOpenApi

  private constructor() {

  }

  public static create():IQQOpenApi {
    if (!QQOpenApiHolder.tencent) {
      QQOpenApiHolder.tencent = QQOpenApiFactory.createApi(QQOpenApiHolder.appId, { forceEnableWeb: true, autoHandleAuthResult: true })
    }
    return QQOpenApiHolder.tencent
  }

  public static getInstance():IQQOpenApi {
    return QQOpenApiHolder.tencent
  }
}

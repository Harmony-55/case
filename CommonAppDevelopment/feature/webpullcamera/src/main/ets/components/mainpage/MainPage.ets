/*
 * Copyright (c) 2024 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import web_webview from '@ohos.web.webview'
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';
import Want from '@ohos.app.ability.Want';
import { logger } from '@ohos/base/Index';
import { DynamicsRouter, RouterInfo } from '@ohos/dynamicsrouter/Index';

/**
 * 实现思路：
 * 1.添加Web组件，加载HTML网页
 * 2.实现invokeCamera接口，拉起相机拍照
 * 3.对Web组件设置onShowFileSelector属性，调用invokeCamera接口，拍照完成后将图片返回到HTML网页
 */

const ACTION_IMAGE_CAPTURE: string = "ohos.want.action.imageCapture";
const TAG_CAMERA_ERROR: string = "Camera error : ";
const LOCAL_HTML_PATH: string = "camera.html";

// HTML页面中input标签调用ArkTS方法的返回结果
class Result {
  result: FileSelectorResult;
  fileSelector: FileSelectorParam;

  constructor(result: FileSelectorResult, fileSelector: FileSelectorParam) {
    this.result = result;
    this.fileSelector = fileSelector;
  }
}

@Component
export struct WebPullCameraView {
  controller: web_webview.WebviewController = new web_webview.WebviewController()

  build() {
    Column() {
      Web({ src: $rawfile(LOCAL_HTML_PATH), controller: this.controller })
        .onShowFileSelector((event: Result) => { // TODO：知识点：接受HTML页面中input标签的调用，打开系统相机进行拍照
          this.invokeCamera(((uri: string) => {
            event?.result.handleFileList([uri]);
          }))
          return true;
        })
    }
  }

  // 调用系统相机，拍照后返回图片地址
  invokeCamera(callback: (uri: string) => void) {
    const context = getContext(this) as common.UIAbilityContext;
    let want: Want = {
      action: ACTION_IMAGE_CAPTURE,
      parameters: {
        "callBundleName": context.abilityInfo.bundleName,
      }
    }
    let result: (error: BusinessError, data: common.AbilityResult) => void = (error: BusinessError, data: common.AbilityResult) => {
      if (error && error.code !== 0) {
        logger.error(`${TAG_CAMERA_ERROR} ${JSON.stringify(error.message)}`)
        return;
      }
      // 获取相机拍照后返回的图片地址
      let resultUri: string = data.want?.parameters?.resourceUri as string;
      if (callback && resultUri) {
        callback(resultUri);
      }
    }
    context.startAbilityForResult(want, result);
  }
}

// 创建WrappedBuilder对象，动态路由跳转时构建页面
@Builder
export function getWebView(): void {
  WebPullCameraView();
}

// 动态路由第一次加载当前页面时调用，创建WrappedBuilder对象，并注册到路由中
let builderName = RouterInfo.WEB_PULL_CAMERA[0];
if (!DynamicsRouter.getBuilder(builderName)) {
  let builder: WrappedBuilder<[object]> = wrapBuilder(getWebView);
  DynamicsRouter.registerBuilder(builderName, builder);
}
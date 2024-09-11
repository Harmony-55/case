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

import { webview } from '@kit.ArkWeb';
import { OfflineResourceManager, OfflineResourceManagerConfig, ResponseDataType } from '../Common/OfflineResourceManager';
import { http } from '@kit.NetworkKit';
import { BusinessError } from '@kit.BasicServicesKit';

@Component
export struct SubWeb {
  @State url: ResourceStr = '';
  @State title?: string = '';
  controller: webview.WebviewController = new webview.WebviewController();
  memoryCacheCapacity?: number;
  diskCacheCapacity?: number;
  cacheableResourceUrls?: Array<string>;
  offlineResourceManager?:OfflineResourceManager;
  offlinePath?: string;

  aboutToAppear(): void {
    let offlineResourceManagerConfig:OfflineResourceManagerConfig = {
      offlinePath: this.offlinePath,
      memoryCacheCapacity: this.memoryCacheCapacity,
      diskCacheCapacity: this.diskCacheCapacity
    }
    this.offlineResourceManager = new OfflineResourceManager(offlineResourceManagerConfig)
  }

  build() {
    NavDestination() {
      Web({ src: this.url, controller: this.controller })
        .javaScriptAccess(true)
        .onInterceptRequest((event) => {
          let url:string = event.request.getRequestUrl();
          let type:string;
          type = (url.split('.').pop() as string);
          // url匹配
          let matched:boolean = false;
          let cacheableResourceUrls:Array<string> = this.cacheableResourceUrls as Array<string>;
          for(let cacheableResourceUrl of cacheableResourceUrls) {
            if(new RegExp(cacheableResourceUrl, 'g').exec(url)) {
              matched = true;
              break;
            }
          }

          if(matched) {
            // 查询缓存
            let cacheResource = (this.offlineResourceManager as OfflineResourceManager).fetchFromCache(event.request.getRequestUrl(), type);
            // mp4类型且无缓存，走正常请求
            if(!(type === 'mp4' && !cacheResource)) {
              let responseWeb: WebResourceResponse = new WebResourceResponse();
              const promise: Promise<String> = new Promise((resolve: Function, reject: Function) => {
                if (cacheResource) {
                  // 返回缓存
                  responseWeb.setResponseData(cacheResource as ArrayBuffer);
                  resolve("success");
                } else {
                  // 发起请求
                  let httpRequest: http.HttpRequest = http.createHttp();
                  httpRequest.request(url, (err: BusinessError, data: http.HttpResponse) => {
                    (this.offlineResourceManager as OfflineResourceManager).submitToCache(event.request.getRequestUrl(),
                      data.result as ResponseDataType)
                    // 延迟调用promise的resolve方法
                    resolve("success");
                  })
                }
              })
              promise.then(() => {
                console.log("prepare response ready");
                responseWeb.setResponseIsReady(true);
              })
              responseWeb.setResponseIsReady(false);
              return responseWeb;
            }
          }

          return null
        })
    }
    .title(this.title)
  }
}

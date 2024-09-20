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
import { OfflineResourceManager, OfflineResourceManagerConfig } from '../Common/OfflineResourceManager';
import { http } from '@kit.NetworkKit';
import { ResponseDataType } from '../Common/ResponseDataType'
import { BusinessError } from '@kit.BasicServicesKit';

@Component
export struct SubWeb {
  // Web组件url
  @State url: ResourceStr = '';
  // NavDestination组件title
  @State title?: string = '';

  controller: webview.WebviewController = new webview.WebviewController();
  // 内存缓存容量
  memoryCacheCapacity?: number;
  // 磁盘缓存容量
  diskCacheCapacity?: number;
  // 需要被缓存的资源请求url，正则字符串数组
  cacheableResourceUrls?: Array<string>;
  // 离线资源管理器
  offlineResourceManager?:OfflineResourceManager;
  // 离线包路径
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
          // 资源请求url
          let url:string = event.request.getRequestUrl();
          console.info('weburl', url)
          // 资源类型：如https://cdnjs.cloudflare.com/ajax/libs/animejs/3.2.0/anime.min.js
          // 处理后type值为js
          let type:string;
          type = (url.split('.').pop() as string);
          // url匹配，是否为需要缓存的资源请求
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
            let cacheResource = (this.offlineResourceManager as OfflineResourceManager).fetchFromCache(url, type);
              // 构造请求响应
              let responseWeb: WebResourceResponse = new WebResourceResponse();
              responseWeb.setResponseCode(200)
              const promise: Promise<String> = new Promise((resolve: Function, reject: Function) => {
                if (cacheResource) {
                  // 返回缓存
                  responseWeb.setResponseData(cacheResource as ArrayBuffer);
                  // responseWeb.setResponseEncoding()
                  // responseWeb.setResponseMimeType()
                  resolve("success");
                } else {
                  // 发起请求
                  let httpRequest: http.HttpRequest = http.createHttp();
                  httpRequest.request(url, (err: BusinessError, data: http.HttpResponse) => {
                    (this.offlineResourceManager as OfflineResourceManager).submitToCache(event.request.getRequestUrl(),
                      data.result as ResponseDataType)
                    responseWeb.setResponseData(data.result as ResponseDataType);
                    // 延迟调用promise的resolve方法,模拟网络延迟
                    // setTimeout(() => {
                      resolve("success");
                    // }, 3000)
                  })
                }
              })
              promise.then(() => {
                responseWeb.setResponseIsReady(true);
              })
              responseWeb.setResponseIsReady(false);
              return responseWeb;
            }

          return null
        })
    }
    .title(this.title)
  }
}

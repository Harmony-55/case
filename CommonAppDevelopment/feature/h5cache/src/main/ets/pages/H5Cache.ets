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

import { AppRouter } from '@ohos/dynamicsrouter/Index';
import { IWebParams } from '../common/WebParamsModel'
import { SubWeb } from './SubWeb'

/**
 * H5资源缓存管理
 * 实现步骤：
 * 1.通过onInterceptRequest回调，拿到请求的url
 * 2.如果是需要缓存的资源，构造WebResourceResponse；否则，返回null，走正常的请求流程
 * 3.新建promise, 在promise回调中判断本地内存/硬盘缓存（本案例中内存缓存为LRUCache，磁盘缓存为手动实现的DiskLruCache）中是否存在对应的数据
 *    3.1 如果存在对应的数据，setResponseData给WebResourceResponse设置数据，调用resolve()使promise变成fulfilled状态
 *    3.2 如果不存在，手动创建http请求对应数据，在http回调中将数据保存到缓存中，同时通过setResponseData给WebResourceResponse设置数据，调用resolve()使promise变成fulfilled状态
 */

@AppRouter({ name: "h5cache/H5Cache" })
@Component
export struct H5Cache {
  pageInfos: NavPathStack = new NavPathStack();
  // 项目cache文件夹路径
  baseCacheDir: string = getContext(this).cacheDir;

  @Builder
  pagesMap(name: string, params: IWebParams) {
    SubWeb(params)
  }

  build() {
    Column() {
      Row(){
        Button('加载样例一')
          .onClick(() => {
            const params: IWebParams = {
              url:'https://www.openharmony.cn/mainPlay',
              title: '样例一',
              cacheableResourceUrls:['js', 'png','html'],
              diskCacheCapacity: 3 * 1024 * 1024 * 1024,
              disCachePath: this.baseCacheDir + '/' + 'example1'
            }
            this.pageInfos.pushPathByName('subWeb', params)
          })
        Button('加载样例二')
          .onClick(() => {
            const params: IWebParams = {
              url: $rawfile('example1.html'),
              title: '样例二',
              cacheableResourceUrls:['css'],
              diskCacheCapacity: 3 * 1024 * 1024 * 1024,
              disCachePath: this.baseCacheDir + '/' + 'example2'
            }
            this.pageInfos.pushPathByName('subWeb', params)
          })
      }
      Navigation(this.pageInfos) {
      }
      .mode(NavigationMode.Stack)
      .navDestination(this.pagesMap)
    }
  }
}

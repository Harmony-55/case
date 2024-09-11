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
import { IWebParams } from '../Common/WebParamsModel'
import { SubWeb } from './SubWeb'

@AppRouter({ name: "h5cache/H5Cache" })
@Component
export struct H5Cache {
  pageInfos: NavPathStack = new NavPathStack();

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
              url: $rawfile('example1.html'),
              title: '样例一',
              cacheableResourceUrls:['js']
            }
            this.pageInfos.pushPathByName('subWeb', params)
          })
        Button('加载样例二')
          .onClick(() => {
            const params: IWebParams = {
              url: $rawfile('example2.html'),
              title: '样例二',
              cacheableResourceUrls:['js']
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

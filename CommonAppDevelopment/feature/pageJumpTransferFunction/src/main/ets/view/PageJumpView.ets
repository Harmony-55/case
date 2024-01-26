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

import { MainPage } from './Booking'
import { DetailPage } from './BookingDetail'

@Component
export struct PageJumpViewDemo {
  // TODO: 知识点：NavPathStack路由转场
  @Provide('pageJumpStack') pageJumpStack: NavPathStack = new NavPathStack();
  @Builder
  PageMap(name: string, param: NavPathStack) {
    if (name === 'MainPage') {
      MainPage();
    } else if (name === 'DetailPage') {
      DetailPage();
    }
  }

  build() {
    Navigation(this.pageJumpStack) {
      Row() {
        Column() {
          MainPage();
        }
      }.height('100%')
      .align(Alignment.Center)
    }.navDestination(this.PageMap)
    .hideTitleBar(true)
  }
}


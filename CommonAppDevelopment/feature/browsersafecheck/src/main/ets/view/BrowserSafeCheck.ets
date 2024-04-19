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

import { DynamicsRouter, RouterInfo } from '@ohos/dynamicsrouter/Index';
import connection from '@ohos.net.connection';
import promptAction from '@ohos.promptAction';
import deviceInfo from '@ohos.deviceInfo';

import { TabletTitle, WebTab } from '../components/TitleBar';
import { Browser } from '../components/Browser';

@Component
export struct BrowserSafeCheck {
  @State isPhone: boolean = false;
  @State browser: Browser = new Browser();

  build() {
    Column() {
        TabletTitle({ browser: $browser })
        Progress({ value: this.browser.progress, total: 100 })
          .color('#0000ff')
          .visibility(this.browser.hideProgress ? Visibility.None : Visibility.Visible)
        Divider().color('#c6c6c6').width('100%').flexShrink(0)
        WebTab({ browser: $browser, isPhone: $isPhone })

    }
  }

  aboutToAppear() {
    if (!connection.hasDefaultNetSync()) {
      promptAction.showToast({ message: '此功能需联网使用' });
    }
    try {
      let deviceType = deviceInfo.deviceType;
      if (deviceType === 'default') {
        this.isPhone = true;
      }
    } catch (e) {
    }
  }
}


// 创建WrappedBuilder对象，动态路由跳转时构建页面
@Builder
export function getBrowserSafeCheck(): void {
  BrowserSafeCheck();
}

// 动态路由第一次加载当前页面时调用，创建WrappedBuilder对象，并注册到路由中
DynamicsRouter.registerRouterPage(RouterInfo.BROWSER_SAFE_CHECK, wrapBuilder(getBrowserSafeCheck));

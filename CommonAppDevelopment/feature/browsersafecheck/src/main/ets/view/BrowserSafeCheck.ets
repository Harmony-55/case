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

const PROGRESS_TOTAL: number = 100; // 进度条总数
const FLEX_SHRINK_NUMBER: number = 0; // Divider压缩比例
const DEVICE_TYPE: string = 'default'; // 设备类型

/**
 * 实现步骤：
 * 1. 构建一个 Browser 对象，集成浏览器的方法。
 * 2. 创建一个自定义组件 TabletTitle，构成浏览器的工具栏。
 * 3. 将Web组件封装到自定义组件 WebTab 内，在 onControllerAttached 方法内调用自定义对象 Browser 的 WebviewController 的 enableSafeBrowsing 方法，实现开启内核安全检查功能。
 * 4. 在自定义组件 WebTab 内调用 onSafeBrowsingCheckResult 方法，该方法会在访问风险网站时收到回调信息，在回调内处理风险信息，跳转内核风险页面或弹出风险弹框提示。
 */

@Component
export struct BrowserSafeCheck {
  @State isPhone: boolean = false; // 判断是否为手机端设备
  @State browser: Browser = new Browser(); // 浏览器对象

  build() {
    Column() {
      TabletTitle({ browser: $browser })
      Progress({ value: this.browser.progress, total: PROGRESS_TOTAL })
        .color($r('app.color.progress_color'))
        .visibility(this.browser.hideProgress ? Visibility.None : Visibility.Visible)
      Divider().color($r('app.color.divider_color')).width($r('app.string.layout_100')).flexShrink(FLEX_SHRINK_NUMBER)
      WebTab({ browser: $browser, isPhone: $isPhone })
    }
  }

  aboutToAppear() {
    // 网络检测
    if (!connection.hasDefaultNetSync()) {
      promptAction.showToast({ message: $r('app.string.need_network') });
    }
    // 设备检测
    try {
      let deviceType = deviceInfo.deviceType;
      if (deviceType === DEVICE_TYPE) {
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

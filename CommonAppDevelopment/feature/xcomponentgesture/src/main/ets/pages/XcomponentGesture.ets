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

/** 实现步骤
 * 1. 在前端XComponent组件绑定native的lib库。
 * 2. Native侧注册DispatchTouchEvent触摸事件。
 * 3. Native侧使用Native Drawing进行绘制图片。
 * 4. Native侧根据触摸的手指数以及各个手指的位置变化进行移动和捏合判断，根据新的位置及大小重新绘图。
 */

import { DynamicsRouter, RouterInfo } from '@ohos/dynamicsrouter/Index';
import { logger } from '@ohos/base/Index';

@Component
export struct XcomponentGesture {
  build() {
    Stack() {
      XComponent({
        id: 'xcomponentGestureId',
        type: XComponentType.SURFACE,
        libraryname: 'xcomponentgesture'
      })
        .onLoad(() => {
          logger.info('XcomponentGesture surface onLoad')
        })
        .onDestroy(() => {
          logger.info('XcomponentGesture surface onDestroy');
        })
        .id("xcomponentGestureId")
        .width('100%')
        .height('100%')
    }
    .alignContent(Alignment.TopStart)
    .width('100%')
    .height('100%')
  }
}

// 创建对象，动态路由跳转时构建页面
@Builder
export function getXcomponentGesture(): void {
  XcomponentGesture();
}

// 动态路由第一次加载当前页面时调用，创建对象，并注册到路由中
DynamicsRouter.registerRouterPage(RouterInfo.XCOMPONENT_GESTURE, wrapBuilder(getXcomponentGesture));
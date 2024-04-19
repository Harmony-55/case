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
import web_webview from '@ohos.web.webview';

// web类对象
export class WebObject {
  controller: WebviewController;
  isRegistered: boolean;

  constructor(controller: WebviewController, isRegistered: boolean) {
    this.controller = controller;
    this.isRegistered = isRegistered;
  }
}

// 自定义浏览器对象
export class Browser {
  inputValue: string = "";
  progress: number = 0;
  hideProgress: boolean = true;
  tabsController: TabsController = new TabsController();
  webController: WebObject = new WebObject(new web_webview.WebviewController(), false);

  // 跳转页面
  loadUrl(addr: string | Resource) {
    this.webController.controller.loadUrl(addr);
  }

  // 返回页面
  Back(): boolean {
    if (this.webController.controller.accessBackward()) {
      this.webController.controller.backward();
      return true;
    }
    return false;
  }

  // 前进页面
  Forward() {
    if (this.webController.controller.accessForward()) {
      this.webController.controller.forward();
    }
  }

  // 刷新页面
  Refresh() {
    this.webController.controller.refresh();
  }
}

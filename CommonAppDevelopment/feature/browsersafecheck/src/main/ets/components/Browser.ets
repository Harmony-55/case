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

export class WebObject {
  controller: WebviewController;
  isRegistered: boolean;

  constructor(controller: WebviewController, isRegistered: boolean) {
    this.controller = controller;
    this.isRegistered = isRegistered;
  }
}

@Observed
class WebKey {
  key: number;
  timestamp: number;

  constructor(key: number, timestamp: number) {
    this.key = key;
    this.timestamp = timestamp;
  }
}

export enum LoadingStatus {
  LOADING,
  END
}

export class Browser {
  inputValue: string = "";
  progress: number = 0;
  hideProgress: boolean = true;
  loadingStatus: LoadingStatus = LoadingStatus.END;
  webArray: WebKey = new WebKey(0, new Date().getTime());
  tabsController: TabsController = new TabsController();
  webController: WebObject = new WebObject(new web_webview.WebviewController(), false);

  loadUrl(addr: string) {
    this.webController.controller.loadUrl(addr);
  }

  Back(): boolean {
    if (this.webController.controller.accessBackward()) {
      this.webController.controller.backward();
      return true;
    }
    return false;
  }

  Forward() {
    if (this.webController.controller.accessForward()) {
      this.webController.controller.forward();
    }
  }

  Refresh() {
    this.webController.controller.refresh();
  }
}

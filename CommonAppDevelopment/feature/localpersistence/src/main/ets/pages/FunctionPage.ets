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

import { LocalDataManager } from './LocalDataManager';
import { LoginUserModel, userModelKey } from './LoginUserModel';

/**
 * 登陆后显示的弹窗页面
 * 在进行登录后，本地信息已经存储，再次点击进入功能页后，直接进入对应页面
 */

// 间距
const ColumnSpace = 12;

// 自定义功能弹窗
@CustomDialog
export struct FunctionDialog {
  // 自定义弹窗控制器
  controller: CustomDialogController;
  // 全局保存的登录信息
  @StorageLink(userModelKey) userData: LoginUserModel = new LoginUserModel();
  // 当前context
  context = getContext(this);

  build() {
    Column({ space: ColumnSpace }) {
      Text($r('app.string.login_page'))
      Row() {
        Text($r('app.string.user_data'))
        Text(this.userData.userName)
      }
      .justifyContent(FlexAlign.Center)
      .width($r('app.string.size_full'))

      // 点击之后退出登录，且返回主页面
      Button($r('app.string.button_info'))
        .onClick(() => {
          LocalDataManager.unLogin(this.context, () => {
            this.controller.close();
          })
        })
    }
    .width($r('app.string.size_full'))
    .height($r('app.string.size_full'))
    .backgroundColor(Color.White)
    .justifyContent(FlexAlign.Center)
    .padding($r('app.integer.padding_default'))
  }
}
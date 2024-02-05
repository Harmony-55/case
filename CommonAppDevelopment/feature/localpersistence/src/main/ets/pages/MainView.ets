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

import { LoginDialog } from './LoginPage';
import { LocalDataManager } from './LocalDataManager';
import { LoginUserModel, userModelKey } from './LoginUserModel';
import { FunctionDialog } from './FunctionPage';
import promptAction from '@ohos.promptAction';

/**
 * 主页面，还未登陆时的页面
 * 此时点击进入功能页，会弹出登录页面
 * 登陆后会回到此页面
 */

// 间距
const RowSpace = 15;

@Component
export struct Login {
  // 全局保存的登录信息
  @StorageLink(userModelKey) userData: LoginUserModel = new LoginUserModel();
  // 当前context
  context = getContext(this);
  // 登录页面CustomDialog
  dialogController: CustomDialogController = new CustomDialogController({
    builder: LoginDialog({
      confirm: () => {
        this.onConfirm()
      },
    }),
    alignment: DialogAlignment.Bottom,
    customStyle: true,
  });
  // 功能页面CustomDialog
  functionDialogController: CustomDialogController = new CustomDialogController({
    builder: FunctionDialog(),
    alignment: DialogAlignment.Bottom,
    customStyle: true,
  });

  // 点击确定登录的回调方法
  onConfirm() {
    let temUserData = new LoginUserModel(1, '18888888888');
    LocalDataManager.setLoginUserModel(this.context, temUserData, () => {
      promptAction.showToast({ message: $r('app.string.login_success') });
    })
  }

  // 在页面将展示的时候，获取持久化中已存储的用户信息，并写入全局登录信息
  aboutToAppear() {
    LocalDataManager.getLoginUserModel(this.context, (temUserData: LoginUserModel) => {
      AppStorage.setOrCreate<LoginUserModel>(userModelKey, temUserData);
    })
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column() {
        Text($r('app.string.welcome_back'))
        Row({ space: RowSpace }) {
          Image($r('app.media.avatar')).width($r('app.integer.user_image_height'))
          Text(this.userData.userId > 0 ? this.userData.userName : $r('app.string.login_state_true'))
        }
        .width($r('app.string.size_full'))
        .height($r('app.integer.row_height'))
        .padding($r('app.integer.padding_default'))
        .justifyContent(FlexAlign.Center)

        // 点击Button进入功能页面
        Button($r('app.string.go_other_page'))
          .onClick(() => {
            if (this.userData.userId > 0) {
              this.functionDialogController.open()
            } else {
              this.dialogController.open()
            }
          })
      }
      .width($r('app.string.size_full'))
      .height($r('app.string.size_full'))
      .backgroundColor(Color.White)
      .justifyContent(FlexAlign.Center)
      .padding($r('app.integer.padding_default'))
    }
    .size({ width: $r('app.string.size_full'), height: $r('app.string.size_full') })
  }
}


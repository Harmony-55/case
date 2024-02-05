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

import promptAction from '@ohos.promptAction';

// 间距
const SpaceTen = 10;
/**
 * 登录弹窗页面，点击一键登录保存信息
 * 通过bindContentCover属性为Button组件绑定全屏模态页面，点击Button后显示模态页面，模态页面内容自定义，
 * 登陆后显示原页面
 */

// 自定义登录弹窗
@CustomDialog
export struct LoginDialog {
  // 自定义弹窗控制器
  controller: CustomDialogController;
  // 确定登录回调方法
  confirm: () => void = () => {};
  // 用户名
  userNumber: string = '18888888888';
  // 判断是否同意协议
  isConfirmed: boolean = false;

  // 登录页面弹窗
  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column({ space: SpaceTen }) {
        Row() {
          Row({ space: SpaceTen }) {
            Image($r('app.media.batman'))
              .width($r('app.integer.user_image_height'))
              .height($r('app.integer.user_image_height'))
            Column({ space: SpaceTen }) {
              Text($r('app.string.welcome_back'))
                .fontWeight(FontWeight.Bold)
                .fontSize($r('app.integer.font_size_mid'))
                .fontColor(Color.Black)

              Text($r('app.string.more_wonderful_after_login'))
                .fontColor($r('app.color.grey_3'))
            }
            .alignItems(HorizontalAlign.Start)
          }
          .alignItems(VerticalAlign.Center)
        }
        .width($r('app.string.size_full'))

        Row() {
          Text(this.userNumber)
            .fontColor($r('app.color.grey_3'))
            .fontWeight(FontWeight.Bold)
            .padding({ left: $r('app.integer.padding_default') })
        }
        .height($r('app.integer.user_image_height'))
        .width($r('app.string.size_full'))
        .borderRadius($r('app.integer.border_radius'))
        .backgroundColor($r('app.color.grey_e'))

        Text($r('app.string.verify_server_tip'))
          .fontColor($r('app.color.grey_6'))
          .width($r('app.string.size_full'))
          .textAlign(TextAlign.Start)

        Row() {
          Checkbox({ name: 'checkbox1' })
            .select(this.isConfirmed)
            .onChange((value: boolean) => {
              this.isConfirmed = value
            })
          Text() {
            Span($r('app.string.read_and_agree'))
              .fontColor($r('app.color.grey_9'))
            Span($r('app.string.server_proxy_rule_detail'))
              .fontColor(Color.Orange)
          }
          .flexShrink(1) // flexShrink设置后，如果超出父组件，会被压缩
        }
        .width($r('app.string.size_full'))
        .alignItems(VerticalAlign.Center)
        // 点击一键登录之后回到主页面
        Button($r('app.string.phone_start_login'))
          .fontColor(Color.White)
          .borderRadius($r('app.integer.border_radius'))
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.grey_2'))
          .onClick(() => {
            if (this.isConfirmed) {
              this.controller.close();
              this.confirm();
            } else {
              // 调用Toast显示请先阅读并同意协议提示
              promptAction.showToast({ message: $r('app.string.please_read_and_agree') });
            }
          })
          .width($r('app.string.size_full'))
          .height($r('app.integer.height_fifty'))
        Row() {
          Text($r('app.string.other_way_login'))
            .fontColor($r('app.color.grey_7'))
            .backgroundColor($r('app.color.transparent_7'))
          Blank() // 在容器主轴方向上自动填充容器空余部分

          Text($r('app.string.login_problems'))
            .fontColor($r('app.color.grey_7'))
            .backgroundColor($r('app.color.transparent_7'))
        }
        .width($r('app.string.size_full'))
      }
      .width($r('app.string.size_full'))
      .height($r('app.string.size_full'))
      .backgroundColor(Color.White)
      .justifyContent(FlexAlign.Center)
      .padding($r('app.integer.padding_default'))
    }
    .size({ width: $r('app.string.size_full'), height: $r('app.string.size_half') })
  }
}
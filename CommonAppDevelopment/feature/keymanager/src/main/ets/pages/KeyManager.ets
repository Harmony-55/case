/*
 * Copyright (c) 2025 Huawei Device Co., Ltd.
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

import { LocalClient } from '../client/LocalClient';
import { KeyboardAvoidMode } from '@kit.ArkUI';
import { emitter } from '@kit.BasicServicesKit';
import { Message, messageEvent, MessagePosition, sendProcessMessage } from '../utils/Utils';
import { inputMethod } from '@kit.IMEKit';

/**
 * 模拟数据加密传输流程
 * 1. 请求服务端，获取公钥
 * 2. 生成AES密钥，通过公钥加密后发送到服务端
 * 3. 服务端解密并存储AES密钥
 * 4. 客户端使用AES密钥对数据进行加密，发送给服务端
 * 5. 服务端使用AES密钥对数据进行解密，存储
 * 6. 服务端使用AES密钥对数据进行加密
 * 7. 服务端使用私钥对数据签名，并发送给客户端
 * 8. 客户端使用公钥对数据验签，判断是否成功
 * 9. 验签成功后使用AES密钥解密数据
 */

@Component
export struct KeyManager {
  @State message: string = "";
  private client: LocalClient = new LocalClient();
  @State messageArray: Message[] = [];

  aboutToAppear(): void {
    this.getUIContext().setKeyboardAvoidMode(KeyboardAvoidMode.RESIZE);

    emitter.on(messageEvent, (data: emitter.EventData) => {
      let message: Message = new Message();
      message.message = data.data?.message;
      message.position = data.data?.position;
      this.messageArray.push(message);
    });
  }

  build() {
    RelativeContainer() {
      Row() {
        TextInput({ text: this.message, placeholder: '请输入内容' })
          .id('input')
          .onChange((value: string) => {
            this.message = value;
          })
          .layoutWeight(4)
        Button("发送")
          .id('button')
          .onClick(() => {
            inputMethod.getController().stopInputSession();
            this.sendMessage(this.message);
            this.message = "";
          })
          .layoutWeight(1)
          .margin({
            left: $r('app.integer.key_manager_10')
          })
      }
      .padding({
        left: $r('app.integer.key_manager_10'),
        right: $r('app.integer.key_manager_10')
      })
      .alignRules({
        bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
        left: { anchor: '__container__', align: HorizontalAlign.Start },
        right: { anchor: '__container__', align: HorizontalAlign.End }
      })
      .height($r('app.integer.key_manager_60'))
      .alignItems(VerticalAlign.Center)
      .width($r('app.string.key_manager_percent_100'))
      .id("row_input")

      List() {
        ForEach(this.messageArray, (message: Message) => {
          ListItem() {
            Row() {
              Text(message.message)
                .padding($r('app.integer.key_manager_10'))
                .fontColor(message.position === MessagePosition.Left ? Color.Blue : Color.Black)
                .constraintSize({
                  maxWidth: $r('app.string.key_manager_percent_80')
                })
                .borderRadius($r('app.integer.key_manager_10'))
                .backgroundColor($r('app.color.key_manager_color_F1F1F1'))
                .margin({
                  left: message.position === MessagePosition.Left ? $r('app.integer.key_manager_10') :
                  $r('app.integer.key_manager_0'),
                  right: message.position === MessagePosition.Right ? $r('app.integer.key_manager_10') :
                  $r('app.integer.key_manager_0')
                })
            }
            .width($r('app.string.key_manager_percent_100'))
            .justifyContent(message.position === MessagePosition.Left ? FlexAlign.Start : FlexAlign.End)
            .margin({
              top: $r('app.integer.key_manager_10')
            })

          }
        })
      }.id('list')
      .scrollBar(BarState.Off)
      .alignRules({
        bottom: { anchor: 'row_input', align: VerticalAlign.Top },
        top: { anchor: '__container__', align: VerticalAlign.Top },
        left: { anchor: '__container__', align: HorizontalAlign.Start },
        right: { anchor: '__container__', align: HorizontalAlign.End }
      })
      .expandSafeArea([SafeAreaType.KEYBOARD])

    }
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    .backgroundColor(Color.White)
    .height($r('app.string.key_manager_percent_100'))
    .width($r('app.string.key_manager_percent_100'))
  }

  async sendMessage(message: string) {
    sendProcessMessage("需要发送给服务端的数据是：" + message, MessagePosition.Right);
    await this.client.sendMessageToServer(message);

    setTimeout(async () => {
      await this.client.receiveMessageFromServer();
    }, 2000)
  }
}
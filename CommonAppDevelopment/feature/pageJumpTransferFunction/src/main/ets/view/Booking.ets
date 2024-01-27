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

// 主页
import { UserBookingInfo } from '../components/UserBookingInfo'
@Component
export struct MainPage{
  @State userName: string = '张山';
  @State userID: string = '332045199008120045';
  @State seatNo: string = "5A";
  @Consume('pageJumpStack') pageJumpStack: NavPathStack;
  build() {
    // 内容区
    NavDestination() {
      Column() {
        Row() {
          Text($r('app.string.user_name'))
            .fontSize(20)
            .width('30%')
            .textAlign(TextAlign.End)
            .fontWeight(FontWeight.Normal).margin(10)
            .align(Alignment.End)
          TextInput({ text: this.userName })
            .width('60%')
            .placeholderColor(Color.Grey)
            .placeholderFont({ size: 14, weight: 20 })
            .caretColor(Color.Blue)
            .margin(10)
            .fontSize(14)
            .fontColor(Color.Black)
            .onChange((value: string) => {
              this.userName = value;
            })
        }
        Row() {
          Text($r('app.string.user_id'))
            .fontSize(20)
            .width('30%')
            .fontWeight(FontWeight.Normal).margin(10)
            .textAlign(TextAlign.End)
            .align(Alignment.End)
          TextInput({text: this.userID})
            .width('60%')
            .placeholderColor(Color.Grey)
            .placeholderFont({ size: 14})
            .caretColor(Color.Blue)
            .margin(10)
            .fontSize(14)
            .fontColor(Color.Black)
            .onChange((value: string) => {
              this.userID = value;
            })
        }
        Row() {
          Text($r('app.string.user_seatNo'))
            .fontSize(20)
            .width('30%')
            .fontWeight(FontWeight.Normal).margin(10)
            .textAlign(TextAlign.End)
            .align(Alignment.End)
          TextInput({text: this.seatNo})
            .width('60%')
            .placeholderColor(Color.Grey)
            .placeholderFont({ size: 14})
            .caretColor(Color.Blue)
            .margin(10)
            .fontSize(14)
            .fontColor(Color.Black)
            .onChange((value: string) => {
              this.seatNo = value;
            })
        }
        Button($r('app.string.next_page'))
          .onClick(()=> {
            let userBooking: UserBookingInfo = new UserBookingInfo();
            userBooking.userID = this.userID;
            userBooking.userName = this.userName;
            userBooking.seatNo = this.seatNo;
            // TODO：知识点：将类对象序列化后传参
            this.pageJumpStack.pushPathByName('DetailPage', JSON.stringify(userBooking));
          }).margin(10)
      }.height('50%')
      .width('100%')
      .justifyContent(FlexAlign.Center)
    }.height('100%')
    .align(Alignment.Center)
    .title('MainPage')
    .hideTitleBar(true)
  }
}
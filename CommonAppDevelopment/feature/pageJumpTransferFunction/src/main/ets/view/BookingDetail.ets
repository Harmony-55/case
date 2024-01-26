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

// 明细页面
import { UserBookingInfo } from '../components/UserBookingInfo'
// TODO: 导入第三方插件class-transformer
import { plainToClass } from "class-transformer";
@Component
export struct DetailPage{
  @State userName: string = '';
  @State userID: string = '';
  @State seatNo: string = "";
  private userBooking: UserBookingInfo = new UserBookingInfo();
  @Consume('pageJumpStack') pageJumpStack: NavPathStack;
  getParams() {
    // TODO：知识点：获取参数信息
    let bookingString:string = this.pageJumpStack.getParamByName('DetailPage')[0] as string;
    // TODO：知识点：转化成普通对象
    let userBookingJson: UserBookingInfo = JSON.parse(bookingString);
    // TODO：知识点：通过调用第三方插件class-transformer的plainToClass方法转换成类对象
    this.userBooking = plainToClass(UserBookingInfo, userBookingJson);
    this.userName = this.userBooking.userName;
    this.userID = this.userBooking.userID;
    this.seatNo = this.userBooking.seatNo;
  }
  build() {
    NavDestination() {
      Column() {
        Row() {
          Text($r('app.string.user_name'))
            .fontSize(20)
            .width('30%')
            .textAlign(TextAlign.End)
            .fontWeight(FontWeight.Normal)
            .margin(10)
            .align(Alignment.End)
          Text(this.userName)
            .width('60%')
            .margin(10)
            .fontSize(14)
        }
        Row() {
          Text($r('app.string.user_id'))
            .fontSize(20)
            .width('30%')
            .fontWeight(FontWeight.Normal).margin(10)
            .textAlign(TextAlign.End)
            .align(Alignment.End)
          Text(this.userID)
            .width('60%')
            .margin(10)
            .fontSize(14)
        }
        Row() {
          Text($r('app.string.user_seatNo'))
            .fontSize(20)
            .width('30%')
            .fontWeight(FontWeight.Normal).margin(10)
            .textAlign(TextAlign.End)
            .align(Alignment.End)
          Text(this.seatNo)
            .width('60%')
            .margin(10)
            .fontSize(14)
        }
        Row() {
          Button($r('app.string.btn_submit'))
            .onClick(() => {
              // TODO: 知识点：调用主页传过来的类对象的function
              this.userBooking.getUserInfo();
            }).margin(10)
          Button($r('app.string.btn_back'))
            .onClick(() => {
              this.pageJumpStack.pop();
            }).margin(10)
        }
      }.height('50%')
      .width('100%')
      .justifyContent(FlexAlign.Center)
    }.height('100%')
    .title('DetailPage')
    .hideTitleBar(true).onShown(()=>{this.getParams();})
  }
}
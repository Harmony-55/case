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
import { MyButtonModifier, MyTextModifier } from '../common/AttributeModifier';

@Component
export struct Details {
  @State buttonModifie: MyButtonModifier = new MyButtonModifier();
  @State textOne: MyTextModifier = new MyTextModifier(1);
  @State textTwo: MyTextModifier = new MyTextModifier(2);
  @State textThree: MyTextModifier = new MyTextModifier(3);
  @State textFour: MyTextModifier = new MyTextModifier(4);

  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.Bottom }) {
        Column() {
          Row()
            .width('100%')
            .height('60%')
            .backgroundColor(Color.Gray)
          Row() {
            Flex({
              direction: FlexDirection.Column,
              justifyContent: FlexAlign.Start,
              alignItems: ItemAlign.Start
            }) {
              Column({ space: 15 }) {
                Row() {
                  Flex({ justifyContent: FlexAlign.SpaceBetween, alignItems: ItemAlign.Center }) {
                    Text('¥300')
                      .attributeModifier(this.textOne)
                      .fontSize(30)
                    Text('已售88')
                      .attributeModifier(this.textThree)
                      .fontSize(15)
                  }
                }.width('100%')

                Row() {
                  Flex({ justifyContent: FlexAlign.SpaceBetween }) {
                    Text('每300减40')
                      .attributeModifier(this.textFour)
                      .fontColor(Color.Red)
                      .fontSize(15)
                    Button('领券')
                      .height(15)
                      .backgroundColor(Color.Red)
                  }

                }.width('100%')

                Row() {
                  Text('商品名称').width('100%')
                    .attributeModifier(this.textTwo)
                    .fontSize(20)
                }.width('100%')

                Row() {
                  Text('商品型号').width('100%')
                    .attributeModifier(this.textThree)
                    .fontSize(20)
                }.width('100%')

                Row() {
                  Text('假一赔四')
                    .attributeModifier(this.textFour)
                    .fontSize(15)
                  Text('极速退款')
                    .attributeModifier(this.textFour)
                    .fontSize(15)
                  Text('7天无理由退换')
                    .attributeModifier(this.textFour)
                    .fontSize(15)
                }.width('100%')
              }
            }
            .backgroundColor(Color.White)
            .padding(10)
            .borderRadius(10)

          }
          .backgroundColor($r('sys.color.ohos_id_color_component_normal'))
          .padding(10)
          .height('40%').width('100%')

        }
        .width('100%').height('100%')

        Row() {
          Button('加入购物车')
            .attributeModifier(this.buttonModifie)
            .margin({ right: 10 })
          Button('立即购买')
            .attributeModifier(this.buttonModifie)
        }
        .height('10%')
        .width('100%')
        .padding(10)
        .backgroundColor(Color.White)
        .justifyContent(FlexAlign.End)
      }
    }.hideTitleBar(true)

  }
}
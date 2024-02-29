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
import { MyDataSource } from '../common/LazyForEach';
import { MyButtonModifier, MyTextModifier } from '../common/AttributeModifier';
import {Details} from './Details';

@Entry
@Component
export struct ShoppingCart {
  private data: MyDataSource = new MyDataSource();
  @Provide('pageInfos') pageInfos: NavPathStack = new NavPathStack()
  //创建组件样式实例
  @State buttonModifie: MyButtonModifier = new MyButtonModifier();
  @State textOne: MyTextModifier = new MyTextModifier(1);
  @State textTwo: MyTextModifier = new MyTextModifier(2);
  @State textThree: MyTextModifier = new MyTextModifier(3);
  @State textFour: MyTextModifier = new MyTextModifier(4);

  @Builder
  PageMap(name: string) {
    if (name === 'Details') {
      Details();
    }
  }

  aboutToAppear() {
    for (let i = 1; i <= 20; i++) {
      this.data.pushData(`商品 ${i}`);
    }
  }

  build() {
    Navigation(this.pageInfos) {
      Column() {
        List({ space: 3 }) {
          LazyForEach(this.data, (item: string) => {
            ListItem() {
              Column() {
                //店铺信息
                Row() {
                  Checkbox({ name: 'checkbox1', group: 'checkboxGroup' })
                    .selectedColor('#FF8247').height(20)
                    .width(15)
                    .margin({ right: 10 })
                  Row()
                    .borderRadius(5)
                    .width(20)
                    .height(20)
                    .backgroundColor('#B22222')
                    .margin({ right: 5 })
                  Text('xxx旗舰店')
                    .attributeModifier(this.textOne)
                    .fontColor($r('sys.color.ohos_id_counter_title_font_color'))
                }.width('100%').height(20)

                //商品信息
                Row() {
                  Row() {
                    Checkbox({ name: 'checkbox1', group: 'checkboxGroup' })
                      .selectedColor('#FF8247')
                      .width(15)
                      .margin({ right: 10 })

                    Row()
                      .width(100).height(100)
                      .borderRadius(10)
                      .backgroundColor($r('sys.color.ohos_id_color_component_normal'))
                  }.margin({ right: 10 }).width('40%')

                  Flex({
                    direction: FlexDirection.Column,
                    justifyContent: FlexAlign.Start,
                    alignItems: ItemAlign.Start
                  }) {
                    Column({ space: 10 }) {
                      Row() {
                        Text(item).width('100%')
                          .attributeModifier(this.textTwo)
                      }.width('100%')

                      Row() {
                        Text('商品型号').width('100%')
                          .attributeModifier(this.textThree)
                      }.width('100%')

                      Row() {
                        Text('每300减40')
                          .attributeModifier(this.textFour)
                          .fontColor(Color.Red)
                        Text('假一赔四')
                          .attributeModifier(this.textFour)

                        Text('极速退款')
                          .attributeModifier(this.textFour)
                      }.width('100%')

                      Row() {
                        Text('¥300')
                          .attributeModifier(this.textOne)
                          .fontColor('#FF4500')

                      }.width('100%')
                    }
                  }
                  .height('100%').padding({ top: 10 }).width('60%')
                }
                .width('100%')
                .height('85%')
                .onClick(() => {
                  this.pageInfos.pushPath({ name: 'Details' }) //将name指定的NavDestination页面信息入栈
                })
              }
              .padding(15)
              .margin({ top: 5, bottom: 5, right: '2%', left: '2%' })
              .height('25%')
              .width('96%')
              .backgroundColor(Color.White)
              .borderRadius('20')
            }
          }, (item: string) => item)
        }.cachedCount(5).backgroundColor($r('sys.color.ohos_id_color_component_normal'))
      }
    }.title('购物车').navDestination(this.PageMap)
  }
}
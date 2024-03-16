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

@Component
@Preview
export struct Tab {
  @State fontColor: Resource = $r('app.color.unselect_font_color')
  @State selectedFontColor: Resource = $r('app.color.select_font_color')
  @State currentIndex: number = 0
  @State changeValue: string = ''
  @State numbers1: String[] = ['0', '1', '2', '3', '4']
  private TabsController: TabsController = new TabsController()
  controller: SearchController = new SearchController()

  @Builder
  tabBuilder(index: number, name: string) {
    Column() {
      Row() {
      }
      .width($r('app.integer.builder_size'))
      .height($r('app.integer.builder_size'))
      .backgroundColor(Color.Gray)

      Text(name)
        .fontColor(this.currentIndex === index ? this.selectedFontColor : this.fontColor)
        .fontWeight(this.currentIndex === index ? 500 : 400)
        .lineHeight(22)
        .margin({ bottom: 7 })
    }
    .width('100%')
    .id(index === 3 ? 'test' : '')
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, index: this.currentIndex, controller: this.TabsController }) {
        TabContent() {
          Column() {
            Row({ space: 20 }) {
              Search({ value: this.changeValue, placeholder: 'Type to search...', controller: this.controller })
                .width('70%')
                .height($r('app.integer.search_height'))
                .backgroundColor('#ffe2e1e1')
                .placeholderColor(Color.Grey)
                .placeholderFont({ size: 14, weight: 400 })
                .textFont({ size: 14, weight: 400 })
              Row() {
              }
              .width($r('app.integer.builder_size'))
              .height($r('app.integer.builder_size'))
              .backgroundColor(Color.Gray)

              Row() {
              }
              .width($r('app.integer.builder_size'))
              .height($r('app.integer.builder_size'))
              .backgroundColor(Color.Gray)
            }

            Row() {
            }
            .width($r('app.integer.swiper_width'))
            .height($r('app.integer.swiper_height'))
            .backgroundColor(Color.Gray)
            .borderRadius($r('app.integer.border_radius'))

            Grid() {
              ForEach(this.numbers1, (day: string) => {
                ForEach(this.numbers1, (day: string) => {
                  GridItem() {
                    Column() {
                      Row() {
                      }
                      .width($r('app.integer.sort_order_width'))
                      .height($r('app.integer.sort_order_height'))
                      .backgroundColor(Color.Gray)

                      Text(day)
                    }
                  }
                }, (day: string) => day)
              }, (day: string) => day)
            }
            .columnsTemplate('1fr 1fr 1fr 1fr 1fr')
            .rowsTemplate('1fr 1fr')
            .columnsGap(10)
            .width('90%')
            .backgroundColor(0xFAEEE0)
            .height($r('app.integer.swiper_height'))
            .margin({ top: 20 })

            Flex({ justifyContent: FlexAlign.SpaceBetween, alignItems: ItemAlign.Center }) {
              Row({ space: 5 }) {
                Text('模块文字')
                Text('2893.99')
                  .fontSize($r('app.integer.mid_font_size'))
                  .fontColor(Color.Red)
              }

              Row({ space: 5 }) {
                Text('7.70')
                  .fontSize($r('app.integer.mid_font_size'))
                  .fontColor(Color.Red)
                Text('0.27%')
                  .fontSize($r('app.integer.mid_font_size'))
                  .fontColor(Color.Red)
                Image($r('app.media.ic_public_arrow_right'))
                  .width($r('app.integer.sort_order_width'))
                  .height($r('app.integer.sort_order_height'))
              }
            }
            .width('100%')
            .padding(20)

            Row() {
            }
            .width(330)
            .height(200)
            .backgroundColor('#fff19a9a')
            .borderRadius($r('app.integer.border_radius'))

            Flex({ justifyContent: FlexAlign.SpaceBetween }) {
              Text('模块文字')
              Image($r('app.media.ic_public_arrow_right'))
                .width($r('app.integer.sort_order_width'))
                .height($r('app.integer.sort_order_height'))
            }
            .width('100%')
            .padding(20)
          }
          .width('100%')
          .height('100%')
          .alignItems(HorizontalAlign.Center)
        }.tabBar(this.tabBuilder(0, '菜单1'))

        TabContent() {
          Column().width('100%').height('100%').backgroundColor('#007DFF')
        }
        .tabBar(this.tabBuilder(1, '菜单2'))

        TabContent() {
          Column().width('100%').height('100%').backgroundColor('#FFBF00')
        }
        .tabBar(this.tabBuilder(2, '菜单3'))

        TabContent() {
          Column().width('100%').height('100%').backgroundColor('#E67C92')
        }
        .tabBar(this.tabBuilder(3, '菜单4'))
      }
      .vertical(false)
      .barMode(BarMode.Fixed)
      .barWidth($r('app.integer.tab_bar_width'))
      .barHeight($r('app.integer.tab_bar_height'))
      .onChange((index: number) => {
        this.currentIndex = index
      })
      .width($r('app.integer.tab_bar_width'))
      .backgroundColor('#F1F3F5')
    }
    .width('100%')
    .height('100%')
  }
}
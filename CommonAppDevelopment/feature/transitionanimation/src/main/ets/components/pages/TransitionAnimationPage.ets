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
import { CardData } from '../../model/CardData';
import { CardPage } from './CardPage';
import { display } from '@kit.ArkUI';
import { DynamicsRouter } from '@ohos/dynamicsrouter/Index';
import { WaterFlowDataSource } from '../../model/WaterFlowDataSource';
import { AppRouter } from '@ohos/dynamicsrouter/Index';

@AppRouter({ name: "transitionanimation/TransitionAnimationPage" })
@Component
export struct TransitionAnimationPage {
  @Provide pageTransitionAnimation: NavPathStack = new NavPathStack();
  // 存储当前设备高度，用于计算详情页展开后高度
  @State currentDisplayWidth: Length = 0;
  @State currentDisplayHeight: Length = 0;
  // 详情页是否显示标识
  @State isCardListPageShow: boolean = true;
  @State shouldDetailPageShow: boolean = false;
  @State myOpacity: number = 1;
  @State myZIndex: number = 1;
  // 记录被点击的Card索引
  @State clickedCardIndex: number = -1;
  // 记录被点击的CardId
  @State expandCardId: number = -1;
  dataSource: WaterFlowDataSource = new WaterFlowDataSource();

  aboutToAppear() {
    this.currentDisplayWidth = display.getDefaultDisplaySync().width;
    this.currentDisplayHeight = display.getDefaultDisplaySync().height;
  }

  @Builder
  cardList() {
    Column({ space: 2 }) {
      WaterFlow() {
        LazyForEach(this.dataSource, (item: CardData, index) => {
          FlowItem() {
            CardPage({ cardData: item })
              .onClick(() => {
                this.clickedCardIndex = index;
              })
          }
          .onAreaChange((oldValue, newValue) => {
            // 记录每个卡片点击时的位置尺寸数据，用于设置动画前后的数据
            this.dataSource.getData(index).cardArea = newValue;
          })
          .width('100%')
        })
      }
      .onReachEnd(() => {
        // 即将触底时提前增加数据
        let cardData: CardData = JSON.parse(JSON.stringify(this.dataSource.getData(Math.floor(Math.random() * 6)))) as CardData;
        cardData.id = Date.now();
        this.dataSource.addLastItem(cardData);
      })
      .columnsTemplate(getContext().resourceManager.getStringSync($r("app.string.transition_animation_two_fr").id))
      .columnsGap(8)
      .rowsGap(8)
      .backgroundColor($r("app.color.transition_animation_water_flow_background_color"))
      .width('100%')
      .height('100%')
      .padding(8)
    }
    .zIndex(1)
  }

  @Builder
  detailPage() {
    Column() {
      if (this.clickedCardIndex > -1) {
        CardPage({
          cardData: this.dataSource.getData(this.clickedCardIndex),
          expandCardId: this.expandCardId,
          onCardReadyExpand: () => {
            this.shouldDetailPageShow = true;
            // Card中Image加载渲染完成时触发
            if (this.isCardListPageShow) {
              // cardPage
              animateTo({
                duration: 200,
                onFinish: () => {
                  this.isCardListPageShow = false
                }
              }, () => {
                this.expandCardId = this.dataSource.getData(this.clickedCardIndex).id;
              })
            }
          },
          onBack: () => {
            this.onBack();
          },
          onBackAnimationFinish: () => {}
        })
          .width(this.expandCardId > -1 ? px2vp(this.currentDisplayWidth as number) : this.dataSource.getData(this.clickedCardIndex).cardArea.width)
          .height(this.expandCardId > -1 ? px2vp(this.currentDisplayHeight as number) : this.dataSource.getData(this.clickedCardIndex)
            .cardArea
            .height)
          .position({
            x: this.expandCardId > -1 ? 0 : this.dataSource.getData(this.clickedCardIndex)
              .cardArea
              .position
              .x,
            y: this.expandCardId > -1 ? 0 : this.dataSource.getData(this.clickedCardIndex)
              .cardArea
              .position
              .y
          })
          .backgroundColor(Color.White)
      }
    }
    .width('100%')
    .height('100%')
    .zIndex(this.shouldDetailPageShow ? 2 : 0)
    .backgroundColor(Color.Transparent)
  }

  @Builder
  stuckComponent() {
    // 性能知识点: 功能是以har的形式集成在主工程中，没有@Entry修饰的组件，无法使用@Entry组件的onBackPress生命周期函数。
    NavDestination() {
      Stack() {
        this.cardList();
        this.detailPage();
      }
    }
    .hideTitleBar(true)
    // TODO：知识点：返回时进行判断,当前为详情页时仅退出详情页，否则返回首页
    .onBackPressed(() => {
      if (this.expandCardId === -1) {
        DynamicsRouter.popAppRouter();
        return true;
      } else {
        this.onBack();
        return true;
      }
    })
  }

  build() {
    // 应用主页用NavDestination承载，用于显示Navigation的内容区
    Navigation(this.pageTransitionAnimation) {

    }
    .mode(NavigationMode.Stack)
    .onAppear(() => {
      this.pageTransitionAnimation.pushPathByName("TransitionAnimation", null, false);
    })
    // 创建NavDestination组件，需使用此组件的onBackPressed回调拦截返回事件
    .navDestination(this.stuckComponent)

  }

  onBack() {
    animateTo({
      duration: 200,
      onFinish: () => {
        this.clickedCardIndex = -1;
        this.isCardListPageShow = true;
        this.shouldDetailPageShow = false;
      }
    }, () => {
      this.expandCardId = -1;
    })

  }
}

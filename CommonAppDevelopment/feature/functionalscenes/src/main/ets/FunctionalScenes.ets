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

import { DynamicsRouter } from '@ohos/dynamicsRouter';
import { SceneModuleInfo } from './model/SceneModuleInfo';
import { WaterFlowDataSource } from './model/WaterFlowDataSource';
import { TabDataModel, TAB_DATA } from './model/TabsData';

/**
 * 主页瀑布流列表
 */
@Component
export struct FunctionalScenes {
  @State currentIndex: number = 0;
  @State animationDuration: number = 300;
  @State indicatorLeftMargin: number = 0;
  @State indicatorWidth: number = 0;
  private tabsWidth: number = 0;
  @Link listData: SceneModuleInfo[];
  @Consume('pageStack') pageStack: NavPathStack;
  dataSource: WaterFlowDataSource = new WaterFlowDataSource(this.listData);
  @State tabsIndex: number = 0;
  @State isMask: boolean = true;
  scroller: Scroller = new Scroller();
  tabsController: TabsController = new TabsController();
  waterFlowScroller: Scroller = new Scroller();

  /**
   * 筛选数据逻辑，触发更新列表信息，用于切换tabs和搜索
   *
   * @param index 当前的列表索引
   */
  filterData(index: number) {
    let newListData: SceneModuleInfo[] = []; // 用于接收筛选到的数据
    // index为0时分类为全部，全部类别情况下不需要筛选
    if (index !== 0) {
      for (let i = 0; i < this.listData.length; i++) {
        // 判断类别
        if (this.listData[i].category === TAB_DATA[index].navData) {
          newListData.push(this.listData[i]);
        }
      }
      this.dataSource = new WaterFlowDataSource(newListData);
      return this.dataSource;
    } else {
      this.dataSource = new WaterFlowDataSource(this.listData);
      return this.dataSource;
    }
  }

  /**
   * 瀑布流列表项组件布局
   *
   * @param listData 组件列表信息
   */
  @Builder
  methodPoints(listData: SceneModuleInfo) {
    Column() {
      Image(listData.imageSrc)
        .borderRadius($r('app.string.main_page_list_borderRadius'))
        .objectFit(ImageFit.Contain)
        .width('100%')
      Text(listData.name)
        .padding({ left: $r('app.string.main_page_padding1') })
        .width('100%')
        .fontColor(Color.Black)
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .height($r('app.string.main_page_text_height'))
        .fontSize($r('app.string.ohos_id_text_size_body1'))
        .margin({ top: $r('app.string.main_page_margin1'), bottom: $r('app.string.main_page_margin1') })
      Row() {
        Text($r('app.string.difficulty'))
          .padding({ left: $r('app.string.main_page_padding1') })
          .fontColor('#B7B9B8')
          .textAlign(TextAlign.Start)
          .maxLines(1)
          .height($r('app.string.main_page_text_height'))
          .fontSize($r('app.string.main_page_text_font_size'))
        Rating({
          rating: listData.ratingNumber,
          indicator: true
        })
          .stars(5)
      }
      .width('100%')
      .justifyContent(FlexAlign.End)
    }
    .linearGradient({
      angle: 180,
      colors: [['#CCDFFF', 0], ['#F3F4F7', 1]]
    })
    .shadow(ShadowStyle.OUTER_DEFAULT_XS)
    .width('49%')
    .borderRadius($r('app.string.main_page_list_borderRadius'))
    .margin({ top: $r('app.string.item_gap_half'), bottom: $r('app.string.item_gap_half') })
    .backgroundColor(Color.White)
    .onClick(() => {
      // 点击瀑布流Item时，根据点击的模块信息，将页面放入路由栈
      DynamicsRouter.push(listData.routerInfo, listData.param);
    })
  }

  @Builder
  tabBuilder(index: number, name: string | undefined) {
    Column() {
      Text(name)
        .id(index.toString())
        .fontSize(16)
        .fontColor(Color.Black)
        .fontWeight(this.currentIndex === index ? 600 : 400)
        .height('100%')
        .onAreaChange((oldValue: Area, newValue: Area) => {
          if (this.currentIndex === index && (this.indicatorLeftMargin === 0 || this.indicatorWidth === 0)) {
            if (newValue.position.x != undefined) {
              let positionX = Number.parseFloat(newValue.position.x.toString());
              this.indicatorLeftMargin = Number.isNaN(positionX) ? 0 : positionX;
            }
            let width = Number.parseFloat(newValue.width.toString());
            this.indicatorWidth = Number.isNaN(width) ? 0 : width;
          }
        })
    }
    .onClick(() => {
      this.currentIndex = index;
    })
    .backgroundColor(Color.White)
    .width('100%')
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Tabs({ barPosition: BarPosition.Start }) {
        ForEach(TAB_DATA, (tabItem: TabDataModel, index: number) => {
          TabContent() {
            WaterFlow({ scroller: this.waterFlowScroller }) {
              LazyForEach(this.filterData(index), (waterFlowItem: SceneModuleInfo) => {
                FlowItem() {
                  this.methodPoints(waterFlowItem)
                }
              }, (waterFlowItem: SceneModuleInfo) => JSON.stringify(waterFlowItem))
            }
            .margin({ top: $r('app.string.main_page_padding2') })
            .nestedScroll({
              scrollForward: NestedScrollMode.PARENT_FIRST,
              scrollBackward: NestedScrollMode.SELF_FIRST
            })
            .cachedCount(6)
            .columnsTemplate('1fr 1fr')
            .columnsGap($r('app.string.main_page_water_flow_gap'))
            .width('100%')
          }
          .tabBar(this.tabBuilder(tabItem.id, tabItem.navData))
        }, (tabItem: TabDataModel) => JSON.stringify(tabItem))
      }
      .onAreaChange((oldValue: Area, newValue: Area) => {
        let width = Number.parseFloat(newValue.width.toString());
        this.tabsWidth = Number.isNaN(width) ? 0 : width;
      })
      .barWidth('100%')
      .barHeight('6%')
      .onChange((index: number) => {
        this.currentIndex = index; // 监听索引index的变化，实现页签内容的切换。
      })
      .onAnimationStart((index: number, targetIndex: number, event: TabsAnimationEvent) => {
        // 切换动画开始时触发该回调。下划线跟着页面一起滑动，同时宽度渐变。
        this.currentIndex = targetIndex;
        let targetIndexInfo = this.getTextInfo(targetIndex);
        this.startAnimateTo(this.animationDuration, targetIndexInfo.left, targetIndexInfo.width);
      })
      .onAnimationEnd((index: number, event: TabsAnimationEvent) => {
        // 切换动画结束时触发该回调。下划线动画停止。
        let currentIndicatorInfo = this.getCurrentIndicatorInfo(index, event);
        this.startAnimateTo(0, currentIndicatorInfo.left, currentIndicatorInfo.width);
      })
      .onGestureSwipe((index: number, event: TabsAnimationEvent) => {
        // 在页面跟手滑动过程中，逐帧触发该回调。
        let currentIndicatorInfo = this.getCurrentIndicatorInfo(index, event);
        this.currentIndex = currentIndicatorInfo.index;
        this.indicatorLeftMargin = currentIndicatorInfo.left;
        this.indicatorWidth = currentIndicatorInfo.width;
      })

      Column()
        .height(2)
        .width(this.indicatorWidth)
        .margin({ left: this.indicatorLeftMargin, top: 44 })
        .backgroundColor(Color.Black)
    }.width('100%')
  }

  /**
   * 根据id值获取text组件相关信息
   * @param index 索引值
   */
  private getTextInfo(index: number): Record<string, number> {
    let strJson = getInspectorByKey(index.toString());// 获取指定id的组件的所有属性，不包括子组件信息。
    try {
      let obj: Record<string, string> = JSON.parse(strJson);
      let rectInfo: number[][] = JSON.parse('[' + obj.$rect + ']');
      return { 'left': px2vp(rectInfo[0][0]), 'width': px2vp(rectInfo[1][0] - rectInfo[0][0]) };
    } catch (error) {
      return { 'left': 0, 'width': 0 };
    }
  }

  /**
   * 获取当前滑动条相关信息
   * @param index 索引值
   * @param event 动画相关信息
   */
  private getCurrentIndicatorInfo(index: number, event: TabsAnimationEvent): Record<string, number> {
    let nextIndex = index;
    if (index > 0 && event.currentOffset > 0) {
      nextIndex--;
    } else if (index < 3 && event.currentOffset < 0) {
      nextIndex++;
    }
    let indexInfo = this.getTextInfo(index);
    let nextIndexInfo = this.getTextInfo(nextIndex);
    let swipeRatio = Math.abs(event.currentOffset / this.tabsWidth);
    let currentIndex = swipeRatio > 0.5 ? nextIndex : index; // 页面滑动超过一半，tabBar切换到下一页。
    let currentLeft = indexInfo.left + (nextIndexInfo.left - indexInfo.left) * swipeRatio;
    let currentWidth = indexInfo.width + (nextIndexInfo.width - indexInfo.width) * swipeRatio;
    return { 'index': currentIndex, 'left': currentLeft, 'width': currentWidth };
  }

  /**
   * 使用显式动画实现滑动效果
   * @param duration 时长
   * @param leftMargin 偏移量
   * @param width 长度
   */
  private startAnimateTo(duration: number, leftMargin: number, width: number) {
    animateTo({
      duration: duration, // 动画时长
      curve: Curve.Linear, // 动画曲线
      iterations: 1, // 播放次数
      playMode: PlayMode.Normal, // 动画模式
      onFinish: () => {
        console.info('play end')
      }
    }, () => {
      this.indicatorLeftMargin = leftMargin;
      this.indicatorWidth = width;
    })
  }
}
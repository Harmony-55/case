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

import { CommonConstants } from '../constants/CommonConstants';
import { TitleDataSource } from '../data/TitleDataSource';
import { Title } from '../model/Title';
import { NodeView } from '../view/NodeView';
import { TitleView } from '../view/TitleView';

/**
 * 功能描述: 本示例介绍全局自定义组件复用的三方库应用示例代码，主要讲解如何通过BuilderNode创建全局的自定义组件复用池，实现跨页面的组件复用。
 *
 * 推荐场景: 自定义全局组件复用
 *
 * 核心组件:
 * 1. FlowItemBuilder
 * 2. NodeContainerProxy
 *
 * 实现步骤：
 * 1. 使用List+Swiper实现Tabs页面切换
 * 2. 创建可复用的自定义组件。
 * 3. 创建Builder及复用池类型。
 * 4. 创建CustomNodePoolFactory对象，采用多例模式预创建NodePool复用池，并通过单例模式获取。根据type类型查找复用池中的可复用组件，存在则直接使用，否则重新创建。使用NodeContainerProxy作为占位组件，从复用池加载组件至页面。
 */

@Component
export struct NodePoolComponent {
  ListScroller: ListScroller = new ListScroller();
  // 初始化标题对象数组
  @State arrayTitle: Title[] = [];
  // 标题栏数据源
  arrayStr: string[] = ['推荐', '攻略', '旅行家', '摄影', '风景', '好物购', '酒店']
  // 初始化标题数组
  @State array: TitleDataSource = new TitleDataSource();
  swiperController: SwiperController = new SwiperController();
  // 初始化标题默认选中第一个
  @State selectIndex: number = 0;

  aboutToAppear(): void {
    // 添加标题模拟数据
    for (let i = 0; i < this.arrayStr.length; i++) {
      let title: Title = new Title();
      if (i === 0) {
        title.isSelected = true;
      }
      title.name = this.arrayStr[i];
      this.arrayTitle.push(title);
      this.array.addItem(this.arrayStr[i]);
    }
  }

  build() {
    Column() {
      List({ scroller: this.ListScroller }) {
        // Tab标题
        ForEach(this.arrayTitle, (title: Title, index: number) => {
          ListItem() {
            TitleView({
              title: title, clickListener: () => {
                if (title.isSelected) {
                  return;
                }
                // 点击标题时，滑动到指定Index
                this.ListScroller.scrollToIndex(index, true, ScrollAlign.CENTER)
                // 点击标题时，Swiper组件跳转到对应的页面
                this.swiperController.changeIndex(index, true);
                // 设置标题为选中状态
                this.arrayTitle[index].isSelected = true;
                // 设置之前标题为非选中状态
                this.arrayTitle[this.selectIndex].isSelected = false;
                // 重新赋值当前选中索引值
                this.selectIndex = index;
              }
            }).padding({
              left: index === 0 ? 20 : 10,
              right: index === this.arrayTitle.length - 1 ? 20 : 10
            })
          }
        }, (item: string, index: number) => item)
      }
      .width($r('app.string.node_pool_full_percent'))
      .height(40)
      .scrollBar(BarState.Off)
      .listDirection(Axis.Horizontal)
      .backgroundColor(Color.White)

      Swiper(this.swiperController) {
        LazyForEach(this.array, (item: string, index: number) => {
          // 瀑布流做组件复用
          NodeView({ index: index })
        }, (title: string) => title)
      }
      .loop(false)
      .onAnimationStart((_index: number, targetIndex: number) => {
        // Swiper滑动切换页面时，改变标题栏的选中状态
        if (this.selectIndex !== targetIndex) {
          this.ListScroller.scrollToIndex(targetIndex, true, ScrollAlign.CENTER)
          this.arrayTitle[targetIndex].isSelected = true;
          this.arrayTitle[this.selectIndex].isSelected = false;
          this.selectIndex = targetIndex;
        }
      })
      .width($r('app.string.node_pool_full_percent'))
      .layoutWeight(CommonConstants.LAYOUT_WEIGHT)
      .cachedCount(3)
      .backgroundColor($r("app.color.node_pool_background_color"))
      .indicator(false)
      .padding({ top: 8, bottom: 8 })
    }
    .height($r('app.string.node_pool_full_percent'))
    .width($r('app.string.node_pool_full_percent'))
  }
}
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

import { CustomNodePoolFactory, NodeContainerProxy, NodeItem, TypeReuseConfig } from "@hadss/nodepool";
import {
  hotelData,
  landscapeData,
  outTravelData,
  goodThingData,
  recommendData,
  photographyData,
  guideData
} from "../data/MockData";
import { ViewItem } from "../data/ViewItem";
import { DataSource as DataSource } from "../data/DataSource";
import { ItemNode } from "./ItemNode";
import { CommonConstants } from "../constants/CommonConstants";

@Builder
function FlowItemBuilder(data: ESObject) {
  ItemNode({
    item: data.item
  })
}

// TODO:知识点： 创建Builder及复用池类型
// 瀑布流子组件WrappedBuilder对象
let flowItemWrapper: WrappedBuilder<ESObject> = wrapBuilder<ESObject>(FlowItemBuilder);

const REUSE_VIEW_TYPE_ITEM: string = 'reuse_type_';

@Component
export struct NodeView {
  dataSource: DataSource = new DataSource();
  index: number = 0;
  // 节点工厂实例
  private nodePoolFactory: CustomNodePoolFactory = new CustomNodePoolFactory();
  private typeConfig: TypeReuseConfig = {
    type: REUSE_VIEW_TYPE_ITEM, // 节点种类
    expirationTime: 30 * 60 * 1000, // 老化时间
    reuseCallback: this.reuseCallback, // 组件复用回调函数，可为空
    recycleCallback: this.recycleCallback // 组件回收回调函数，可为空
  }

  // 组件复用生命周期回调
  private reuseCallback(item: NodeItem): void {
    console.info('nodepool', `reuseCallback, id:${item.id}`);
  }

  // 组件回收生命周期回调
  private recycleCallback(item: NodeItem): void {
    console.info('nodepool', `recycleCallback, id:${item.id}`);
  }

  aboutToAppear(): void {
    // TODO:知识点： getCommonNodePool()获取单例节点池 / setTypeReuseConfig()设置不同类型节点的老化时间
    this.nodePoolFactory.getCommonNodePool().setTypeReuseConfig(this.typeConfig)
    // 添加模拟数据
    switch (this.index) {
      case 0:
        this.dataSource.addItems(recommendData());
        break;
      case 1:
        this.dataSource.addItems(guideData());
        break;
      case 2:
        this.dataSource.addItems(outTravelData());
        break;
      case 3:
        this.dataSource.addItems(photographyData());
        break;
      case 4:
        this.dataSource.addItems(landscapeData());
        break;
      case 5:
        this.dataSource.addItems(goodThingData());
        break;
      case 6:
        this.dataSource.addItems(hotelData());
        break;
    }

  }

  build() {
    Column({ space: CommonConstants.SPACE_HEIGHT }) {
      WaterFlow() {
        LazyForEach(this.dataSource, (item: ViewItem) => {
          FlowItem() {
            //TODO:知识点： 使用NodeContainerProxy组件占位
            NodeContainerProxy({
              //TODO:知识点： 组件复用
              nodeItem: this.nodePoolFactory.getCommonNodePool()
                .getNode(REUSE_VIEW_TYPE_ITEM, { item: item }, flowItemWrapper)
            })
          }
          .shadow({
            radius: 8,
            color: $r("app.color.node_pool_rent_border_color"),
            offsetX: 5,
            offsetY: 5
          })
          .width($r('app.string.node_pool_full_percent'))
          .backgroundColor(Color.White)
          .clip(true)
          .borderRadius(8)
        }, (index: string) => index)
      }
      .cachedCount(CommonConstants.WATER_FLOW_CACHED_COUNT)
      .nestedScroll({ scrollForward: NestedScrollMode.PARENT_FIRST, scrollBackward: NestedScrollMode.SELF_FIRST })
      .columnsTemplate('1fr 1fr')
      .columnsGap(12)
      .rowsGap(12)
      .layoutDirection(FlexDirection.Column)
      .width($r('app.string.node_pool_full_percent'))
      .height($r('app.string.node_pool_full_percent'))
      .padding({ left: 8, right: 8 })
    }
  }
}
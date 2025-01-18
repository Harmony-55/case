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

import { waterFlowData } from '../data/ProductData';
import { ProductInfo } from '../data/ProductDataFormat';
import { WaterFlowComponent } from './WaterFlowComponent';

/**
 * 功能描述：本示例中，多段不同列数混合布局的数据在瀑布流容器中可以正常显示
 *
 * 推荐场景：购物APP展示商品时使用
 *
 * 核心组件：
 * 1.WaterFlowComponent：瀑布流数据展示组件
 *
 * 实现步骤：
 * 1.配置瀑布流数据：瀑布流中展示的所有数据
 * @example
 * @State listData: ProductInfo[] = waterFlowData;
 * 2.初始化瀑布流数据不同列数的配置
 * @example
 * @State sections: WaterFlowSections = new WaterFlowSections();
 * aboutToAppear() {
 *   let sectionOptions: SectionOptions[] = [];
 *   let count = 0;
 *   let oneOrTwo = 0;
 *   while (count < this.dataCount) {
 *   if (oneOrTwo++ % 2 === 0) {
 *   sectionOptions.push(this.oneColumnSection);
 *   count += this.oneColumnSection.itemsCount;
 *   } else {
 *   sectionOptions.push(this.twoColumnSection);
 *   count += this.twoColumnSection.itemsCount;
 *   }
 *   }
 *   this.sections.splice(0, 0, sectionOptions);
 * }
 * 3.构建瀑布流数据展示组件
 * @example
 * WaterFlowComponent({ waterFlowData: waterFlowData, sections: this.sections })
 */
@Component
export struct MultiColumnDisplayComponent {
  // 瀑布流数据
  @State listData: ProductInfo[] = waterFlowData;
  // 瀑布流数据个数
  dataCount: number = waterFlowData.length;
  // 瀑布流分组信息
  @State sections: WaterFlowSections = new WaterFlowSections();
  // 双列时，图片较小的瀑布流子组件高度
  private shortDisplayHeight: number = 155;
  // 双列时，图片较大的瀑布流子组件高度
  private highDisplayHeight: number = 256;
  // 分组的margin信息
  private sectionMargin: Margin = {
    left: 4,
    bottom: 15,
    right: 4
  }
  // 瀑布流是一列的时候，分组配置信息
  private oneColumnSection: SectionOptions = {
    // 分组中FlowItem数量
    itemsCount: 1,
    // 列数
    crossCount: 1,
    // 分组的列间距
    columnsGap: 5,
    // 分组的行间距
    rowsGap: 0,
    // 分组的margin
    margin: this.sectionMargin,
    // FlowItem的高度
    onGetItemMainSizeByIndex: (index: number) => {
      return 160;
    }
  };
  // 瀑布流是两列的时候，分组配置信息
  private twoColumnSection: SectionOptions = {
    itemsCount: 8,
    crossCount: 2,
    columnsGap: 8,
    rowsGap: 0,
    onGetItemMainSizeByIndex: (index: number) => {
      // 瀑布流数据中最大的index是9的倍数，通过index除9的余数可以确定哪些item的高度较矮
      const newIndex = index % 9;
      // index除9的余数在以下数组中的的，高度较矮
      const longIndexArr = [1, 4, 5, 8];
      return longIndexArr.includes(newIndex) ? this.shortDisplayHeight : this.highDisplayHeight;
    }
  }

  aboutToAppear() {
    // 通过数据的索引初始化瀑布流分组信息
    let sectionOptions: SectionOptions[] = [];
    let count = 0;
    let oneOrTwo = 0;
    while (count < this.dataCount) {
      // 奇数时瀑布流是一列
      if (oneOrTwo++ % 2 === 0) {
        sectionOptions.push(this.oneColumnSection);
        count += this.oneColumnSection.itemsCount;
      } else {
        // 偶数时瀑布流是两列
        sectionOptions.push(this.twoColumnSection);
        count += this.twoColumnSection.itemsCount;
      }
    }
    this.sections.splice(0, 0, sectionOptions);
  }

  build() {
    Column() {
      Row() {
        /**
         * 构建瀑布流数据展示组件
         * waterFlowData: 瀑布流数据
         * sections: 瀑布流分组配置信息
         */
        WaterFlowComponent({
          waterFlowData: waterFlowData,
          sections: this.sections
        });
      }

    }
    .width($r('app.string.water_flow_container_width'))
    .height($r('app.string.water_flow_container_height'))
  }
}


# 多段混合数据展示案例

### 介绍

本示例介绍了如何使用[WaterFlow](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V13/ts-container-waterflow-V13)组件展示多列不同数据，通过设置sections属性来配置不同数据的列间距、行间距等信息。

### 效果图预览

<img src="../../product/entry/src/main/resources/base/media/multi_column_display.gif" width="300" >

**使用说明**

1. 向下滑动，不同的数据可以规律展示。

### 下载安装

1. 模块oh-package.json5文件中引入依赖

   ```json5
   "dependencies": {
     "compressfile": "har包地址"
   }
   ```

2. ets文件import自定义视图实现文件压缩效果组件

   ```ts
   import { WaterFlowComponent } from './WaterFlowComponent';
   ```

### 快速使用

本节主要介绍了如何快速上手使用瀑布流数据展示组件，包括构建瀑布流数据展示组件以及常见自定义参数的初始化。

1. 数据准备，初始化waterFlowData（瀑布流数据），waterFlowData是一个数组，里面每一个元素类是ProductInfo。

   ```ts
   class ProductInfo {
     id: number;
     name: string;
     imageSrc: ResourceStr;
     description: string;
   
     constructor(id: number, name: string, imageSrc: ResourceStr, description: string) {
       this.id = id;
       this.imageSrc = imageSrc;
       this.name = name;
       this.description = description;
     }
   }
   
   const waterFlowData: ProductInfo[] = [
     new ProductInfo(id, name, imageSrc, description),
     ...
   ]
   ```

   设置WaterFlow组件的sections（不同数据的列间距、行间距等信息）。

   ```ts
   aboutToAppear() {
     // 初始化瀑布流分组信息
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
   ```

2. 构建组件

   ```ts
   /**
    * 构建瀑布流数据展示组件
    * waterFlowData: 瀑布流数据
    * sections: 瀑布流分组配置信息
    */
   WaterFlowComponent({
     waterFlowData: waterFlowData,
     sections: this.sections
   });
   ```

### 属性(接口)说明

WaterFlowComponent组件属性

| 属性          | 类型              | 释义               | 默认值 |
| ------------- | ----------------- | ------------------ | ------ |
| waterFlowData | ProductInfo[]     | 瀑布流数据         | -      |
| sections      | WaterFlowSections | 瀑布流分组配置信息 | -      |

### 实现思路

本示例通过设置WaterFlow组件的sections属性，来配置不同列/不同数据的相关信息，使得多段不同列数混合布局的数据能够正常展示。
1. 初始化不同列输的分组信息。[源码参考](./src/main/ets/components/MultiColumnDisplayPage.ets)

   ```ts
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
       return longIndexArr.includes(newIndex) ? 155 : 256;
     }
   }
   ```

2. 按照不同列数数据的出现顺序将分组信息存放到数组中。[源码参考](build-profile.json5)

   ```ts
   aboutToAppear() {
     // 通过数据的索引初始化瀑布流分组信息
     let sectionOptions: SectionOptions[] = [];
     let count = 0;
     let oneOrTwo = 0;
     while (count < this.dataCount) {
       // 奇数时瀑布流是一列
       if (oneOrTwo++ % 2 == 0) {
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
   
   ```

3. 使用WaterFlow组件构造页面。[源码参考](./src/main/ets/components/WaterFlowComponent.ets)

   ```ts
   WaterFlow({ scroller: this.scroller, sections: this.sections }) {
     LazyForEach(this.dataSource, (item: ProductInfo) => {
       FlowItem() {
         ReusableFlowItem({ listData: item })
       }
       .width($r('app.string.water_flow_item_width'))
     }, (item: ProductInfo) => JSON.stringify(item))
   }
   ```

### 高性能知识点

1. 本示例构造子组件时，使用[@Reusable](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V13/arkts-reusable-V13)标识组件，使其具有可复用的能力，减少性能消耗。

### 工程结构&模块类型

```
multicolumndisplay                                // har类型
|---/src/main/ets/components                        
|   |---MultiColumnDisplayPage.ets                // 多列不同数据展示案例首页
|   |---WaterFlowComponent.ets                    // 瀑布流数据展示组件
|   |---WaterFlowDataSource.ets                   // LazyForEach控制器
|---/src/main/ets/data                        
|   |---ProductData.ets                           // mock数据
|   |---ProductDataFormat.ets                     // 瀑布流数据结构
```

### 模块依赖

   [routermodule(动态路由)](../../common/routermodule/README_AUTO_GENERATE.md)

### 参考资料

[WaterFlow](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V13/ts-container-waterflow-V13)

[组件复用](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V13/arkts-reusable-V13)
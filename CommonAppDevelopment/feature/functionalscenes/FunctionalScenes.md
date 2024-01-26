# 功能场景列表

### 介绍

本示例主要介绍如何使用WaterFlow和LazyForEach实现列表的加载，常用于展示图片信息，如多用于购物、资讯类应用。

### 效果图预览

<img src="../../screenshots/device/FunctionalScenes.gif" width="200">

**实现思路**

1. 创建WaterFlowDataSource类，实现IDataSource接口的对象，用于WaterFlow和LazyForEach加载数据。
2. 通过@Builder自定义瀑布流列表项组件，作为FlowItem的子组件。
3. 结合父组件传递的数据以及WaterFlow和LazyForEach循环构造出整个列表。
4. 使用了LazyForEach进行数据懒加载，WaterFlow布局时会根据可视区域按需创建FlowItem组件，并在FlowItem滑出可视区域外时销毁以降低内存占用。

**使用说明**：

1. 加载完成后显示整个列表，超过一屏时可以上下滑动。

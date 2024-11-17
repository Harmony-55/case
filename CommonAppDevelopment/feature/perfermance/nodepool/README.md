# 全局自定义组件复用三方库使用

### 介绍

本示例介绍全局自定义组件复用的三方库使用示例代码，主要讲解如何通过BuilderNode创建全局的自定义组件复用池，实现跨页面的组件复用。

### 效果图预览

![](../../../product/entry/src/main/resources/base/media/node_pool.gif)

**使用说明**

1. 上下滑动加载瀑布流，左右滑动或点击标题栏切换类目。

### 实现思路

1. 使用List+Swiper实现Tabs页面切换，详细代码请参考[NodePoolHomePage.ets](src/main/ets/pages/NodePoolHomePage.ets)。

     ```typescript
     ...
     Swiper(this.swiperController) {
        LazyForEach(this.array, (item: string, index: number) => {
          // 瀑布流做组件复用
          NodeView({ index: index })
        }, (title: string) => title)
      }
     ...
     ```

2. 创建可复用的自定义组件，详细代码请参考[NodeView.ets](src/main/ets/view/NodeView.ets)中的FlowItemBuilder实现。

   ```typescript
   @Builder
   function FlowItemBuilder(data: ESObject) {
     ItemNode({
       item: data.item
     })
   }
   ```

3. 创建Builder及复用池类型,用于管理一组可复用的对象,以减少对象的创建和销毁开销。每个复用池实例都有一个唯一的标识符type，用于区分不同类型的对象池。详细代码请参考[NodeView.ets](src/main/ets/view/NodeView.ets)。

   ```typescript
   // 瀑布流子组件WrappedBuilder对象
   let flowItemWrapper: WrappedBuilder<ESObject> = wrapBuilder<ESObject>(FlowItemBuilder);
   const REUSE_VIEW_TYPE_ITEM: string = 'reuse_type_';
   ```

4. 创建CustomNodePoolFactory对象，采用多例模式(确保一个类可以有多个复用池实例，每个实例都有一个唯一的标识符type)预创建NodePool复用池，并通过单例模式获取。根据type类型查找复用池中的可复用组件，存在则直接使用，否则重新创建。使用NodeContainerProxy作为占位组件，从复用池加载组件至页面，详细代码请参考[NodeView.ets](src/main/ets/view/NodeView.ets)。

   ```typescript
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
       // getCommonNodePool()获取单例节点池 / setTypeReuseConfig()设置不同类型节点的老化时间
       this.nodePoolFactory.getCommonNodePool().setTypeReuseConfig(this.typeConfig)
       // 添加模拟数据
       // ...
     }
   
     build() {
       Column({ space: 8 }) {
         WaterFlow() {
           LazyForEach(this.dataSource, (item: ViewItem) => {
             FlowItem() {
               // 使用NodeContainerProxy组件占位
               NodeContainerProxy({
                 // 组件复用
                 nodeItem: this.nodePoolFactory.getCommonNodePool()
                   .getNode(REUSE_VIEW_TYPE_ITEM, { item: item }, flowItemWrapper)
               })
             }
             // 属性设置
             // ...
           }, (index: string) => index)
         }
         // 属性设置
         // ...
       }
     }
   }
   ```

### 高性能知识点

通过BuilderNode实现全局自定义组件复用池，解决常规复用中只能在父组件中复用的问题，实现组件的跨父组件、跨页面复用，减少页面的创建耗时，优化应用性能。

### 工程结构&模块类型

   ```
   nodepool                                 // har类型
   |---constants                            // 常量
   |---|---CommonConstants.ets              // 常量类
   |---data                                 // 数据类型
   |---|---DataSource.ets                   // 瀑布流懒加载子组件数据
   |---|---MockData.ets                     // 模拟数据
   |---|---TitleDataSource.ets              // 标题懒加载数据类   
   |---|---ViewItem.ets                     // 瀑布流子组件数据类
   |---model                                // 数据模型   
   |---|---Title.ets                        // 标题数据模型 
   |---pages                                // 页面   
   |---|---NodePoolHomePage.ets             // 主页面               
   |---view                                 // 组件   
   |---|---ItemView.ets                     // 子组件
   |---|---|---HotelView.ets                // 酒店类型组件
   |---|---|---RaidersView.ets              // 攻略类型组件
   |---|---|---RentView.ets                 // 带标签类型组件
   |---|---|---SceneView.ets                // 风景类型组件
   |---|---|---TravelImageView.ets          // 旅行类型组件
   |---|---|---UniversalView.ets            // 通用类型组件
   |---|---|---VideoView.ets                // 视频类型组件
   |---|---ItemNode.ets                     // 自定义组件复用池的瀑布流子组件
   |---|---NodeView.ets                     // 自定义组件复用池的Swiper页面   
   |---|---TitleView.ets                    // 标题View  
   |---FeatureComponent.ets                 // AppRouter入口文件 
   ```

### 参考资料

[@hadss/nodepool](https://ohpm.openharmony.cn/#/cn/detail/@hadss%2Fnodepool)

[WaterFlow](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-container-waterflow-V5)

[Swiper](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-container-swiper-V5)



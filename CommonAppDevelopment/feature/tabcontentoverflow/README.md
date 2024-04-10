# tabContent内容外溢并响应滑动事件案例

### 介绍

本示例实现了tabContent内容外溢并响应滑动事件的功能。

### 效果图预览

![](../../product/entry/src/main/resources/base/media/tabcontentoverflow.gif)

### 使用说明

1. 点击播放按钮进行视频播放，按住进度条按钮和进度条下方区域可以拖动进度条，更改视频播放进度。

### 实现思路

本例涉及的关键特性和实现方案如下：

1. 创建Tabs组件，将barHeight设置为0，这样可以自定义tabbar。
   源码参考[TabContentOverFlow.ets](./src/main/ets/mainpage/TabContentOverFlow.ets)。

```typescript
Tabs({ index: this.index, controller: this.tabsController }) {
   ...
}
// TODO: 知识点：将zIndex设置为2，TabContent将在tabbar之上，显示的效果就是TabContent外溢的部分在tabbar上。
.zIndex(CONFIGURATION.TABCONTENTOVERFLOWZINDEX)
.scrollable(false)
.barHeight($r('app.integer.tabcontentoverflow_tabs_barheight'))
.animationDuration(CONFIGURATION.TABCONTENTOVERFLOWTABSDURATION)
.onChange((index: number) => {
   this.index = index;
})
// TODO: 知识点：hitTestBehavior属性可以实现在复杂的多层级场景下，一些组件能够响应手势和事件，而一些组件不能响应手势和事件。HitTestMode.Transparent的效果为，自身响应触摸测试，不会阻塞兄弟节点的触摸测试。
.hitTestBehavior(HitTestMode.Transparent)
.id('tabs')
.alignRules({
   top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: VerticalAlign.Top },
   left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.Start },
})
```

2. 将tabContent的height设置为calc(100% - 60vp)，zIndex设置为2，这样可以实现tabContent浮于自定义tabbar的上方。
   源码参考[TabContentOverFlow.ets](./src/main/ets/mainpage/TabContentOverFlow.ets)。

```typescript
Tabs({ index: this.index, controller: this.tabsController }) {
   TabContent() {
      Text(STRINGCONFIGURATION.TABCONTENTOVERFLOWHOMEPAGE)
         .fontSize($r('app.integer.tabcontentoverflow_tabcontent_text_fontsize'))
   }
   .align(Alignment.Center)
   .height($r('app.string.tabcontentoverflow_video_height'))
   .width($r('app.string.tabcontentoverflow_full_size'))

   TabContent() {
      this.VideoTabContent();
   }

   TabContent() {
      Text(STRINGCONFIGURATION.TABCONTENTOVERFLOWMALL)
         .fontSize($r('app.integer.tabcontentoverflow_tabcontent_text_fontsize'))
   }
   .align(Alignment.Center)
   .height($r('app.string.tabcontentoverflow_video_height'))
   .width($r('app.string.tabcontentoverflow_full_size'))

   TabContent() {
      Text(STRINGCONFIGURATION.TABCONTENTOVERFLOWMINE)
         .fontSize($r('app.integer.tabcontentoverflow_tabcontent_text_fontsize'))
   }
   .align(Alignment.Center)
   .height($r('app.string.tabcontentoverflow_video_height'))
   .width($r('app.string.tabcontentoverflow_full_size'))
}
// TODO: 知识点：将zIndex设置为2，TabContent将在tabbar之上，显示的效果就是TabContent外溢的部分在tabbar上。
.zIndex(CONFIGURATION.TABCONTENTOVERFLOWZINDEX)
```

3. 视频所属的tabContent，采用RelativeContainer布局，video的height设置为calc(100% - 60vp)。
   源码参考[TabContentOverFlow.ets](./src/main/ets/mainpage/TabContentOverFlow.ets)。

```typescript
RelativeContainer()
{
   Video({
      ...
   })
   .height($r('app.string.tabcontentoverflow_video_height'))
   ...
}
```

4. 再创建一个位于video底部的RelativeContainer布局，height为60vp用于存放进度条。这样可实现tabContent内容外溢的效果，整个RelativeContainer也可响应手势滑动事件。
   源码参考[TabContentOverFlow.ets](./src/main/ets/mainpage/TabContentOverFlow.ets)。

```typescript
RelativeContainer() {
   Text()
      ...
   Text()
      ...
   Text()
      ...
}
.id(STRINGCONFIGURATION.TABCONTENTOVERFLOWRELATIVECONTAINER)
.alignRules({
   top: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWVIDEO, align: VerticalAlign.Bottom },
   left: { anchor: STRINGCONFIGURATION.TABCONTENTOVERFLOWCONTAINER, align: HorizontalAlign.Start },
})
.width(this.screenW)
.height($r('app.integer.tabcontentoverflow_tabbar_height'))
// 左右拖动触发该手势事件
.gesture(
   PanGesture(this.panOption)
      .onActionStart(() => {
        ...
      })
      /**
       * TODO: 性能知识点: onActionUpdate是系统高频回调函数，避免在函数中进行冗余或耗时操作，例如应该减少或避免在函数打印日志，会有较大的性能损耗。
       * 第四板斧：合理使用系统接口，避免冗余操作:https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/README.md#%E7%AC%AC%E5%9B%9B%E6%9D%BF%E6%96%A7%E5%90%88%E7%90%86%E4%BD%BF%E7%94%A8%E7%B3%BB%E7%BB%9F%E6%8E%A5%E5%8F%A3%E9%81%BF%E5%85%8D%E5%86%97%E4%BD%99%E6%93%8D%E4%BD%9C
       */
      .onActionUpdate((event: GestureEvent) => {
         ...
      })
      .onActionEnd(() => {
         ...
      })
)
```
5. 再设置hitTestBehavior属性使被覆盖的自定义的tabbar可以响应点击事件。
   源码参考[TabContentOverFlow.ets](./src/main/ets/mainpage/TabContentOverFlow.ets)。

```typescript
Tabs({ index: this.index, controller: this.tabsController }) {
   ...
}
// TODO: 知识点：hitTestBehavior属性可以实现在复杂的多层级场景下，一些组件能够响应手势和事件，而一些组件不能响应手势和事件。HitTestMode.Transparent的效果为，自身响应触摸测试，不会阻塞兄弟节点的触摸测试。
.hitTestBehavior(HitTestMode.Transparent)
```

### 工程结构&模块类型

```
   dragtoswitchpictures                             // har包
   |---common
   |   |---Constants.ets                            // 常量类
   |---mainpage
   |   |---TabContentOverFlow.ets                   // 主页面
   |---view
   |   |---Side.ets                                 // 视频信息以及顶部视图
```

### 模块依赖

[**routermodule**](../routermodule)

### 高性能知识点

本例使用了onActionUpdate函数。该函数是系统高频回调函数，避免在函数中进行冗余或耗时操作，例如应该减少或避免在函数打印日志，会有较大的性能损耗。

界面嵌套带来了渲染和计算的大量开销，造成性能的衰退。本例使用扁平化布局优化嵌套层级，建议采用相对布局RelativeContainer进行扁平化布局，有效减少容器的嵌套层级，减少组件的创建时间。

### 参考资料

[Tabs](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-container-tabs-0000001815927636)

[ZIndex](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V4/ts-universal-attributes-z-order-0000001862687545-V4#ZH-CN_TOPIC_0000001862687545__zindex)

[优化布局性能](https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/reduce-view-nesting-levels.md#%E4%BC%98%E5%8C%96%E5%B8%83%E5%B1%80%E6%80%A7%E8%83%BD)

[RelativeContainer](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V4/ts-container-relativecontainer-0000001862687657-V4)

[HarmonyOS NEXT应用开发性能优化入门引导](https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/README.md#%E6%A6%82%E8%BF%B0)

[hitTestBehavior](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-universal-attributes-hit-test-behavior-0000001815767744#ZH-CN_TOPIC_0000001815767744__hittestbehavior)

[setWindowSystemBarProperties](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-window-0000001820880785#ZH-CN_TOPIC_0000001811317218__setwindowsystembarproperties9)


# 沉浸式适配

### 介绍

开发应用沉浸式效果主要指通过调整状态栏、应用界面和导航条的显示效果来减少状态栏导航条等系统界面的突兀感，从而使用户获得最佳的UI体验。本案例分别针对Navigation、列表滑动、Web页、底部弹框等场景实现了沉浸式适配。

### 效果图预览

![immersive](../../product/entry/src/main/resources/base/media/immersive.gif)

**使用说明：**

1. 首页即是Navigation沉浸式，状态栏背景色与页面显示一致
2. 点击“Web页面沉浸式适配”按钮，展示Web页面沉浸式效果
3. 点击“列表滑动沉浸式适配”按钮，展示列表滑动沉浸式效果
4. 点击“底部弹框沉浸式适配”按钮，展示底部弹框沉浸式效果

### 实现思路
页面的显示区域，默认不与系统设置的非安全区域比如状态栏、导航栏区域重叠，默认情况下开发者开发的界面都被布局在安全区域内。而要实现沉浸式效果，则需要设置组件绘制内容突破安全区域的限制。目前系统提供了[expandSafeArea](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-universal-attributes-expand-safe-area-V5#expandsafearea)这个组件属性，
通过设置该属性可支持组件在不改变布局情况下扩展其绘制区域至安全区外。沉浸式主要是针对状态栏和导航条这两种安全区的处理。
#### Navigation沉浸式适配
Navigation沉浸式一般就是整个页面、状态栏和导航条的背景颜色一致，只需要将父布局组件设置绘制延伸至状态栏和导航条即可。详情见[NavImmersive.ets](src/main/ets/view/NavImmersive.ets)。
```typescript
build() {
  Stack() {
     Navigation(this.navPathStack) {
       ...
     }
     .hideTitleBar(true)
     .navDestination(this.pageMap)
     .mode(NavigationMode.Auto)
  }
  .alignContent(Alignment.Center)
  .height('100%')
  .width('100%')
  .backgroundColor($r('app.color.main_background_color'))
  // 将整体绘制延伸至状态栏和导航条
  .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
}
```
#### Web沉浸式适配
Web场景则需要分为两块，title以及Web页，分别对其进行处理，然后在Web页中设置网页元素对安全区进行避让
1. 设置title绘制延伸至状态栏。详情见[WebImmersive.ets](./src/main/ets/components/WebImmersive.ets)。
```typescript
Row() {
  Text($r('app.string.web_immersive_adaption')).fontSize($r('app.integer.integer_40')).textAlign(TextAlign.Center).width('100%')
  .fontColor(Color.White)
}
.backgroundColor($r('app.color.web_title_background_color'))
// 设置顶部绘制延伸到状态栏
.expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
```
2. 设置Web绘制延伸至导航条。详情见[WebImmersive.ets](./src/main/ets/components/WebImmersive.ets)。
```typescript
Web({ src: $rawfile('example.html'), controller: this.controller })
   .width('100%').height('90%')
      // 设置Web绘制延伸到导航条
   .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
```
3. 设置网页在可视窗口中的布局方式，且让网页元素对导航条进行避让。详情见[web_immersive.html](./src/main/resources/rawfile/web_immersive.html)。
```html
...
<meta name='viewport' content='viewport-fit=cover, width=device-width, initial-scale=1.0'>
...
<style>
    ...
    body {
       ...
       <!--网页元素对导航条进行避让-->
       padding-bottom: env(safe-area-inset-bottom);
    }
</style>
```
#### 列表滑动沉浸式适配
列表滑动场景也许要分两块。一块是父布局组件沉浸式，需要处理状态栏和导航条，一块则是List组件沉浸式，只需要处理导航条。
1. 设置父布局组件绘制延伸到状态栏和导航条。[ListImmersive.ets](./src/main/ets/components/ListImmersive.ets)。
```typescript
Column() {
  ...
  List({ space: 20, initialIndex: 0 }) {
    ...
  }
}
.width('100%')
.height('100%')
.backgroundColor($r('app.color.immersive_background_color'))
// 设置背景绘制延伸到状态栏和导航条
.expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
```
2. 设置List组件的视窗范围扩展至导航条。[ListImmersive.ets](./src/main/ets/components/ListImmersive.ets)。
```typescript
List({ space: 20, initialIndex: 0 }) {
       ...
}
// List组件的视窗范围扩展至导航条。
.expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
```
#### 底部弹框沉浸式适配
底部弹框沉浸式场景只需要处理导航条，但是与之前的场景都不同，需要获取导航条高度，手动对其进行避让。
1. 获取导航条的高度。详情见[ImmersiveDialog.ets](src/main/ets/dialog/ImmersiveDialog.ets)。
```typescript
window.getLastWindow(getContext(), (err, data) => {
  const avoidAreaBottom = data.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR);
  this.bottomHeight = avoidAreaBottom.bottomRect.height;
})
```
2. 设置弹框尾部元素对导航条进行避让。详情见[ImmersiveDialog.ets](src/main/ets/dialog/ImmersiveDialog.ets)。
```typescript
...
List({ space: 20, initialIndex: 0 }) {
  ForEach(this.arr, (item: number, index: number) => {
    ListItem() {
      Text('' + item)
        .width('100%')
        .height($r('app.integer.integer_20'))
        .fontSize(Constants.NUMBER_16)
        .textAlign(TextAlign.Center)
        .borderRadius(Constants.NUMBER_10)
        .backgroundColor(Color.Gray)
    }
    // 在尾项留出导航条的高度的空白位置
    .margin({ bottom: index === this.arr.length - 1 ? px2vp(this.bottomHeight) : 0 })
  }, (item: number) => item.toString())
}
...
```

#### 高性能知识点

**不涉及**

### 模块依赖

[动态路由模块](../routermodule/src/main/ets/router)

### 工程结构&模块类型

```
immersive                                       // har类型
|---common                                   
|---|---Constants.ets                           // 常量
|---dialog
|---|---ImmersiveDialog.ets                     // 底部弹框沉浸式适配
|---view                                      
|---|---ListImmersive.ets                       // 列表滑动沉浸式适配
|---|---WebImmersive.ets                        // Web沉浸式适配
|---|---NavImmersive.ets                        // Navigation场景沉浸式适配,也是沉浸式适配场景入口
```

### 参考资料

1. [开发应用沉浸式效果](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/arkts-develop-apply-immersive-effects-V5)
2. [网页中安全区域计算和避让适配](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/web-safe-area-insets-V5)
3. [导航条](https://developer.huawei.com/consumer/cn/doc/design-guides/navigation-0000001957075737)
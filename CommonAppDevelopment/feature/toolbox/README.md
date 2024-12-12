# 悬浮工具箱

### 介绍
本示例介绍使用zIndex、gesture等接口实现工具箱效果

### 效果预览图

![](../../product/entry/src/main/resources/base/media/toolbox.gif)

**使用说明**

1.点击悬浮球，工具栏动效展开

2.拖拽悬浮球，悬浮球跟随手势滑动

3.长按悬浮球，禁用/启用悬浮球，不再响应/再次响应悬浮球本身的点击事件

4.点击屏幕，切换横竖屏，悬浮球根据位置等效切换

### 下载安装

1.模块oh-package.json5文件中引入依赖
```typescript
"dependencies": {
  "@ohos-cases/toolbox": "har包地址"
}
```
2.ets文件import自定义视图实现Tab效果组件
```typescript
import { FloatingWindow } from '@ohos-cases/toolbox'
```

### 快速使用

本节主要介绍了如何快速上手使用工具箱组件，包括构建工具箱组件以及常见自定义参数的初始化。

1.构建工具箱组件

在代码合适的位置使用FloatingWindow组件并传入对应的参数，后续将分别介绍对应参数的初始化。
```typescript
/**
 * 构建工具箱
 *
 * content: 工具箱内容
 * floatBall: 悬浮球样式
 * toolBoxAttribute: 工具箱属性
 */
FloatingWindow({
  content: this.toolBox,
  floatBall: this.toolTouch
})
.height("250px")
.width("250px")
```

2.工具箱内容初始化

绘制工具箱内容，本实例中主要绘制了4个工具图标，并通过Flex布局灵活排列内部组件。
```javascript
@Builder
toolBox() {
  Flex({wrap: FlexWrap.Wrap, alignItems: ItemAlign.Center}) {
    Image($r("sys.media.AI_circle_viewfinder"))
      .height("125px")
      .width("125px")
      .objectFit(ImageFit.Fill)
      .onClick(() => {
        promptAction.showToast({
          message: '点击逻辑自行实现',
          duration: 2000
        });
      })
    Blank()
      .height(CommonConstants.FULL_PERCENT)
      .width("75px")
    Image($r("sys.media.AI_form"))
      .height("125px")
      .width("125px")
      .objectFit(ImageFit.Fill)
      .onClick(() => {
        promptAction.showToast({
          message: '点击逻辑自行实现',
          duration: 2000
        });
      })
    Blank()
      .height(CommonConstants.FULL_PERCENT)
      .width("75px")
    Image($r("sys.media.AI_keyboard"))
      .height("125px")
      .width("125px")
      .objectFit(ImageFit.Fill)
      .onClick(() => {
        promptAction.showToast({
          message: '点击逻辑自行实现',
          duration: 2000
        });
      })
    Blank()
      .height(CommonConstants.FULL_PERCENT)
      .width("75px")
    Image($r("sys.media.AI_lightbulb_max"))
      .height("125px")
      .width("125px")
      .objectFit(ImageFit.Fill)
      .onClick(() => {
        promptAction.showToast({
          message: '点击逻辑自行实现',
          duration: 2000
        });
      })
  }
  .height(CommonConstants.FULL_PERCENT)
  .width("725px")
}
```

3.悬浮球初始化

本小节主要介绍了如何绘制悬浮球样式。本示例中主要实现了两个button嵌套来实现悬浮球样式的绘制，其中需要传入一个AttributeInterface参数，内部包含了悬浮球是否禁用的属性。
```typescript
@Builder
toolTouch($$: AttributeInterface) {
  Button(){
    Button()
      .height(CommonConstants.EIGHTY_PERCENT)
      .width(CommonConstants.EIGHTY_PERCENT)
      .backgroundColor(!$$.disable ? Color.Gray : Color.Red)
      .opacity(0.5)
  }
  .height(CommonConstants.FULL_PERCENT)
    .width(CommonConstants.FULL_PERCENT)
    .backgroundColor(!$$.disable ? 0xD3D3D3 : 0xFFA28F)
    .opacity(0.5)
}
```

### 属性(接口)说明

FloatingWindow组件属性

|          属性           |        类型        |           释义           |       默认值     |
|:---------------------:|:----------------:|:----------------------:|:-------------:|
|        content        |    () => void    |         工具箱UI          |        -      |
|       floatBall        |    () => void    |         悬浮球UI          |        -      |
| toolBoxAttribute | ToolBoxAttribute |         工具箱属性          |        -      |
|threshold| number or string | 悬浮球开始吸边的距离阈值（以手机宽度为基准） |       18%     |
|     level                  |      number      |       悬浮球的堆叠优先级        | Number.MAX_VALUE |

AttributeInterface类属性

|       属性        |   类型    |   释义    | 默认值 |
|:---------------:|:-------:|:-------:|:---:|
|      disable      | boolean | 是否禁用工具箱 |  -  |

### 实现思路

本案例主要分为两部分内容：一部分是悬浮球手势交互实现；一部分是悬浮球横竖屏切换位置等效变动实现。

#### 1.悬浮球手势交互

悬浮球手势交互主要分为3个部分：1.单击展开/收回工具栏；2.长按启用/禁用工具栏；3.工具栏跟手滑动且具有吸边效果。对于三种不同的手势事件，本案例通过使用gesture接口以及GestureGroup集成三种不同的手势，并通过设置集成模式为GestureMode.Exclusive使手势之间互斥。

```typescript
Column() {
  this.floatBall({disable: this.disable});
}
.gesture(
  GestureGroup(GestureMode.Exclusive,
    ...
  )
)
```

1.1 单击展开/收回工具栏

单击展开/收回工具栏主要是通过TapGesture手势事件实现，并在响应事件中通过状态变量visible实现工具栏显隐切换。

```typescript
TapGesture()
  .onAction((event: GestureEvent) => {
    console.log(`TapGesture`)
    this.visible = this.visible === Visibility.Hidden ? Visibility.Visible : Visibility.Hidden;
  })
```

1.2 长按启用/禁用工具栏

长按启用/禁用工具栏主要是通过LongPressGesture手势事件实现，在响应事件时，通过状态变量disable实现工具栏禁用/启用逻辑并执行对应的UI变化逻辑。

```typescript
LongPressGesture()
  .onAction((event: GestureEvent) => {
    console.log(`LongPressGesture Start`)
    // TODO: 工具箱禁用逻辑
    this.disable = !this.disable;
    vibrator.startVibration({
      type: 'preset',
      effectId: 'haptic.clock.timer',
      count: 1,
    }, {
      id: 0,
      usage: 'alarm'
    }, (error: BusinessError) => {
    })
    if (this.disable)
      this.rebuildForDisable();
    else
      this.rebuildForAble();
  })
  .onActionEnd((event: GestureEvent) => {
    console.log(`LongPressGesture End`)
  })
  .onActionCancel(() => {
    console.log(`LongPressGesture Cancel`)
    this.disable = !this.disable;
    if (this.disable)
      this.rebuildForDisable();
    else
      this.rebuildForAble();
  })
```

1.3 工具栏跟手滑动且具有吸边效果

工具栏跟手滑动通过PanGesture手势实现，在事件响应的开始阶段，初始化偏移参数；然后，在事件响应阶段，通过求取当前偏移量与上一次偏移量之间的差值实现悬浮球的滑动；最终在事件响应结束阶段，通过计算悬浮球与屏幕边缘的距离来实现悬浮球的吸附效果。

```typescript
PanGesture()
  .onActionStart((event: GestureEvent) => {
    this.offsetX_ = 0;
    this.offsetY_ = 0;
  })
  .onActionUpdate((event: GestureEvent) => {
    // 保证悬浮球保持在屏幕内
    let curX = Math.max(this.offsetX! + event.offsetX - this.offsetX_, 0);
    let curY = Math.max(this.offsetY! + event.offsetY - this.offsetY_, 0);
    curX = Math.min(curX, this.screenW - this.cW);
    curY = Math.min(curY, this.screenH - this.cH);
    // console.log(`PanGesture, ${curX}, ${curY}, ${this.offsetX + event.offsetX - this.offsetX_}, ${this.offsetY + event.offsetY - this.offsetY_}`)
    this.offsetX_ += curX - this.offsetX!;
    this.offsetY_ += curY - this.offsetY!;
    this.offsetX = curX;
    this.offsetY = curY;
  })
  .onActionEnd((event: GestureEvent) => {
    let left: number = this.offsetX!;
    let leftMargin: number = left;
    let rightMargin: number = this.screenW - leftMargin - this.cW;
    // 更新工具栏展开方向
    this.unfoldDirection = leftMargin <= rightMargin ? Direction.RIGHT : Direction.LEFT;
    // 吸附效果实现
    this.closeToBorder(left, left + this.cW, 0, this.screenW, this.adpThreshold);
  })
```

#### 2. 悬浮球横竖屏切换位置等效变动

本节主要介绍了如何实现横竖屏切换时悬浮球位置等效变动。为了能够判断是否发生了横竖屏切换，本案例主要通过onAreaChange接口来进行监听，这是因为屏幕发生横竖屏变换的时候，悬浮球位置必然会发生变化。然后主要是实现悬浮球的位置等效变换，这一点主要是通过判断悬浮球与左右屏之间的距离，来判断是使用左边距还是右边距执行百分比等效转换（上下边距转换也是一样）。

```typescript
Column() {
  this.floatBall({disable: this.disable});
}
.onAreaChange((oldValue: Area, newValue: Area) => {
  // console.log(`onAreaChange`)
  this.cW = Number.parseFloat(newValue.width.toString());
  this.cH = Number.parseFloat(newValue.height.toString());
  let left: number = 0;
  let right: number = 0;
  if (this.offsetX === undefined || this.offsetY === undefined) {
    this.offsetX =
      newValue.globalPosition.x === undefined ? 0 : Number.parseFloat(newValue.globalPosition.x.toString());
    this.offsetY =
      newValue.globalPosition.y === undefined ? 0 : Number.parseFloat(newValue.globalPosition.y.toString());
    left = this.offsetX;
    right = this.screenW - left - this.cW;
  } else if ((1 & display.getDefaultDisplaySync().orientation) !== this.screenOrientation) { // 横竖屏切换
    this.screenOrientation ^= 1;
    // console.log(`${this.offsetX}, ${this.offsetY}, ${this.screenW}, ${this.screenH}`)
    left = this.offsetX;
    right = this.screenW - left - this.cW;
    let top: number = this.offsetY;
    let bottom: number = this.screenH - top - this.cH;
    this.unfoldDirection = left <= right ? Direction.RIGHT : Direction.LEFT;
    // console.log(`onAreaChange: ${(left / this.screenW)}`)
    // console.log(`onAreaChange, ${top / this.screenH}`)
    let newScreenW = this.screenOrientation === 0 ? this.initialW : this.initialH;
    let newScreenH = this.screenOrientation === 0 ? (this.initialH - this.avoidSysHeight - this.avoidNavHeight) : (this.initialW - this.avoidNavHeight);
    // TODO: 知识点: 通过悬浮球与左右屏之间的大小比例，来判断是使用左边距百分比还是右边距百分比实现等效转换
    this.offsetX = left <= right ? (left / this.screenW * newScreenW) : (newScreenW - (right / this.screenW) * newScreenW - this.cW);
    // TODO: 知识点: 通过悬浮球与上下屏之间的大小比例，来判断是使用上边距百分比还是下边距百分比实现等效转换
    this.offsetY = top <= bottom ? (top / this.screenH * newScreenH) : (newScreenH - (bottom / this.screenH) * newScreenH - this.cH);
    this.screenH = newScreenH;
    this.screenW = newScreenW;
  }
  this.unfoldDirection = left <= right ? Direction.RIGHT : Direction.LEFT;
  // TODO: 百分比转换
  this.threshold = this.threshold.toString();
  if (this.threshold.includes("%")) {
    this.adpThreshold = Number.parseFloat(this.threshold.replace("%", "")) / 100 * this.screenW;
    return;
  }
  this.adpThreshold = Number.parseFloat(this.threshold.toString());
})
```

### 高性能知识点

无

### 工程结构&模块类型

```
toolbox                                      // har类型
|---common
|   |---CommonConstants.ets                  // 内置常量定义 
|---model
|   |---AttributeInterface.ets               // 属性接口
|---utils
|   |---FloatingWindow.ets                   // 工具箱组件 
|---view
|   |---ToolBoxView.ets                      // 工具箱页面
|---FeatureComponent.ets                     // AppRouter入口文件
```

### 参考资料

[gesture](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V13/ts-gesture-settings-V13)
[zIndex](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V13/ts-universal-attributes-z-order-V13#zindex)
# 文本展开与收起案例

### 介绍

本例实现了一个带有展开与收起按钮的文本框，通过[measure.measureTextSize](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/js-apis-measure-0000001861966377-V5#ZH-CN_TOPIC_0000001834460716__measuremeasuretextsize10)计算指定文本单行布局下的宽度和高度来计算文本的截取位置和文本框高度。

实现效果为：当文本的内容超过5行时只展示5行，文字内容从上到下渐隐，末尾显示一个展开按钮。点击展开按钮后，文本会完全展开，同时按钮文字变成收起。当文本展开后，点击收起按钮，文本会收起，状态恢复到与最初折叠的时候相同。当文本内容少于5行时，正常展示，不做任何处理。

### 效果图预览

![](../../product/entry/src/main/resources/base/media/expand_and_collapse_the_text.gif)

**使用说明**

1. 进入页面，由于文本内容超过5行，所以折叠展示5行，末尾显示展开按钮。点击展开按钮，文本展开，末尾按钮变成收起。
2. 文本展开后点击收起按钮，文本再次折叠为5行，按钮变成展开。

### 实现思路

1. 指定文本格式，通过[measure.measureTextSize](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/js-apis-measure-0000001861966377-V5#ZH-CN_TOPIC_0000001834460716__measuremeasuretextsize10)计算出5行文本的高度，再计算原文本的高度，进行比较。如果后者高度小于或者等于前者，不做处理；否则，需要进行文本折叠收起处理。

```typescript
  collapseText(): void {
    if (!this.needProcess) {
      return; // 不需要对文本进行处理，也就是文本不超过MAX_LINES行
    }

    // 计算原文本的测量尺寸和MAX_LINES行文本的测量尺寸
    const fullTextSize: SizeOptions = this.defaultTextMeasure();
    const limitLineTextSize: SizeOptions = this.defaultTextMeasure(MAX_LINES);
    this.textHeight = limitLineTextSize.height as number;

    // 原文本高度未超过MAX_LINES行文本限制高度，不进行展开、收起处理
    if ((fullTextSize.height as number) <= (limitLineTextSize.height as number)) {
      this.needProcess = false;
      this.textHeight = fullTextSize.height as number;
      return;
    }

    this.suffixStr = EXPAND_STR; // 需要进行折叠处理，按钮文本置为“展开”
    // 通过对原文本字符串进行二分查找定位到要裁剪的位置
    const idx = this.search(this.rawText, (limitLineTextSize.height as number))
    this.text = this.rawText.substring(0, idx); // 要展示的文本为裁剪后的文本
    this.isExpanded = false; // 是否是展开状态置为“否“
  }
```

2. 进行文本折叠收起处理时，将原文本与按钮文本（展开/收起）拼接起来，对整体进行文本计算，最终定位到需要截断的文字索引位置。然后截断展示文本，并在末尾添加按钮。

```typescript
  // 获取文本截断位置的文字的索引
  search(clipText: string, target: number): number {
    let left = 0;
    let right = clipText.length - 1;
    while (left <= right) {
      let mid = Math.floor((left + right) / 2);
      let textSize = this.defaultTextMeasure(-1, clipText.substring(0, mid) + this.suffixStr);
      if ((textSize.height as number) === target) {
        while ((textSize.height as number) <= target) {
          mid += 1;
          textSize = this.defaultTextMeasure(-1, clipText.substring(0, mid) + this.suffixStr);
        }
        return mid - 1;
      } else if ((textSize.height as number) < target) {
        left = mid + 1;
      } else {
        right = mid - 1;
      }
    }
    return -1;
  }
```

3. 文本展开的操作只需要进行文本计算得出文本框高度即可。

```typescript
  // 展开文本的处理操作
  expandText(): void {
    // 测量原文本拼接按钮文本后的总高度
    const fullTextSize: SizeOptions = this.defaultTextMeasure(-1, this.rawText + this.suffixStr)
    this.textHeight = fullTextSize.height as number;

    if (this.needProcess) {
      // 需要对文本进行展开处理时，按钮为“收起”，是否是展开状态置为“是“，要展示的文本就是原文本
      this.suffixStr = COLLAPSE_STR;
      this.isExpanded = true;
      this.text = this.rawText;
    }
  }
```

4. 正文部分使用相对布局减少嵌套层数。文本框底部的渐隐效果的实现是在正文之上放置一个Row组件，通过[linearGradient](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-universal-attributes-gradient-color-0000001834691266-V5#ZH-CN_TOPIC_0000001834691266__lineargradient)设置Row组件的颜色渐变，从透明到白色。

```typescript
      RelativeContainer() {
        Text(this.text)
          ...
          .id("text_body")

        Row()
          .width('100%')
          .height('100%')
          .linearGradient({
            angle: 180, // 从上向下
            colors: this.isExpanded ? [] : [[$r('app.color.expand_and_collapse_transparent'), 0.6], [$r('app.color.expand_and_collapse_white_transparent_cc'), 0.8], [$r('app.color.expand_and_collapse_white'), 1]]
          })
          .alignRules({
            top: { anchor: "__container__", align: VerticalAlign.Top },
            left: { anchor: "__container__", align: HorizontalAlign.Start }
          })
          .id("linear_gradient")

        Text(this.suffixStr)
          ...
      }
      ...
      .width(this.textWidth)
      .height(px2vp(this.textHeight))
```

### 高性能知识点

不涉及

### 工程结构&模块类型

```
expandandcollapsethetext
|---view
	|---ExpandAndCollapseTheText.ets
```

### 模块依赖

本实例依赖[动态路由模块](../../feature/routermodule/src/main/ets/router/DynamicsRouter.ets)来实现页面的动态加载。

### 参考资料

[measure.measureTextSize](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/js-apis-measure-0000001861966377-V5#ZH-CN_TOPIC_0000001834460716__measuremeasuretextsize10)

[linearGradient](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-universal-attributes-gradient-color-0000001834691266-V5#ZH-CN_TOPIC_0000001834691266__lineargradient)
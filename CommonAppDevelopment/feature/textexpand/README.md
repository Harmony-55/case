# 文字展开收起案例

### 介绍

本示例介绍了使用[@ohos.measure](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-measure-0000001774280802)
组件接口实现文字段落展开收起的功能，且同时介绍了如何解决图文混排的问题。
该场景多用于图文列表展示等。

### 效果图预览

<img src="../../product/entry/src/main/resources/base/media/text_expand.gif" width="300">

**使用说明**：

1、点击“首页”或者“同城”tab

* 点击展开按钮，展开全部文字。
* 点击收起按钮，收起多余文字。

2、点击“热门”或者“其他”tab

* 点击右箭头，展开全部文字。
* 点击上箭头，收起多余文字。

## 实现步骤

想要实现文字收起，难点在于如何判断展示多少文字可以达到只显示到指定行数（以两行为例）的目的。通过判断文字其在容器内的高度来将文字缩减到指定行数，可以实现收起效果的目的。利用 [measure.measureTextSize](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-measure-0000001774280802#ZH-CN_TOPIC_0000001811158890__measuremeasuretextsize10)
方法去分别计算文字总体的高度和两行文字的高度，再进行缩减文字，直到文字高度符合两行文字的要求。

1. 使用measure.measureTextSize方法来判断总体文字的高度

```ts
let titleSize: SizeOptions = measure.measureTextSize({
  textContent: this.rawTitle, // 被计算文本内容
  constraintWidth: 350, // 被计算文本布局宽度
  fontSize: 16 // 被计算文本字体大小
})
```

2. 使用measure.measureTextSize方法来判断两行文字的高度，当前为两行文字的高度

```ts
let twoLineSize: SizeOptions = measure.measureTextSize({
  textContent: this.rawTitle,
  constraintWidth: 350,
  fontSize: 16,
  maxLines: 2  // 被计算文本最大行数
})
```

3. 减少接收文字字符数。当接收文字高度小于指定行数高度时，使文字显示两行，达到实现收起状态的目的。本案例使用二分法查找正好两行的长度的字符串，效率更高

```ts
 /**
   * 获取收起后的短段落字符串
   * @param text       长段落字符串
   * @param fontSize   字符大小
   * @param maxLines   收起后最大行数
   * @param textWidth  段落宽度
   * @param suffix     省略号
   * @param lastSpan   展开收起按钮
   * @returns          短段落字符串
   */
  public static getShortText(text: string, fontSize: Resource, maxLines: number, textWidth: number | Resource,
    suffix: string, lastSpan: string): string {
    const minLinesTextSize: SizeOptions = MeasureText.measureTextSize({
      textContent: text,
      fontSize: fontSize,
      maxLines: maxLines,
      wordBreak: WordBreak.BREAK_ALL,
      constraintWidth: textWidth
    });
    const minHeight: Length | undefined = minLinesTextSize.height;
    if (minHeight === undefined) {
      return '';
    }
    // 使用二分法查找正好两行的长度的字符串
    let leftCursor: number = 0;
    let rightCursor: number = text.length;
    let cursor: number = Math.floor(rightCursor / 2);
    let tempTitle: string = '';
    while (true) {
      tempTitle = text.substring(0, cursor) + suffix + lastSpan;
      const currentLinesTextSize: SizeOptions = MeasureText.measureTextSize({
        textContent: tempTitle,
        fontSize: fontSize,
        wordBreak: WordBreak.BREAK_ALL,
        constraintWidth: textWidth
      });
      const currentLineHeight: Length | undefined = currentLinesTextSize.height;
      if (currentLineHeight === undefined) {
        return '';
      }
      if (currentLineHeight > minHeight) {
        // 当前字符已超过两行，向左继续找
        rightCursor = cursor;
        cursor = leftCursor + Math.floor((cursor - leftCursor) / 2);
      } else {
        // 当前字符小于两行了，可能已经ok，但仍需向右查找
        leftCursor = cursor;
        cursor += Math.floor((rightCursor - cursor) / 2);
      }
      if (Math.abs(rightCursor - leftCursor) <= 1) {
        // 两次指针基本重合了，代表已找到
        break;
      }
    }
    return text.substring(0, cursor) + suffix;
  }
```

4. 而解决图文混排的问题，则需用等宽的字符代替icon进行布局计算，然后对应icon使用SymbolSpan组件来进行渲染
```ts
// 这里使用与箭头icon等宽的字符‘的’来替代进行布局计算，因为measure只能对纯字符串进行布局计算
this.shortDesc =
  TextUtils.getShortText(this.longDesc, $r('app.integer.text_expand_item_main_body_font'), this.shortMaxLines,
    this.textWidth, '... ', '的');
```
```ts
Text() {
 Span(this.desc)
 if (this.isShowMoreDesc) {
   SymbolSpan(this.isMoreDescExpend ? $r('sys.symbol.chevron_up') : $r('sys.symbol.chevron_right'))
     .fontColor([Color.Orange])
     .fontSize('16vp')
  }
}
```

5. 图文混排效果如下图所示，由文字段落和右箭头icon组成
![](./src/main/resources/base/media/text_expend_picture_text.png)


### 高性能知识点

**不涉及**

### 工程结构&模块类型

   ```
   textexpand                                         // har
   |---component                                         
   |   |---ItemPart.ets                               // 文字展开收起组件
   |   |---ItemPartWithIcon.ets                       // 箭头展开收起组件
   |---utils
   |   |---TextUtils.ets                              // 计算并获取收起后的短段落字符串的工具类
   |---view
   |   |---TextExpand.ets                             // TextExpand 页面
   ```

### 模块依赖

1. 本实例依赖common模块来获取[日志工具类logger](../../common/utils/src/main/ets/log/Logger.ets)。

### 参考资料

[@ohos.measure](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-measure-0000001774280802)

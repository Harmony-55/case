# 属性字符串实现部分文本高亮和超链接样式

### 介绍

本示例介绍使用属性字符串灵活设置文本样式，实现多行文本中部分文本高亮和超链接的过程。

### 效果图预览

![](../../product/entry/src/main/resources/base/media/styled_string.gif)

**使用说明**

1. 点击超链接，根据链接类型出现相应提示弹窗。
2. 长按消息卡片出现提示弹窗。

### 实现思路

本示例通过自定义Span对象区分不同类型的文本，遍历自定义Span对象数组并检查字符长度，为其中每个Span创建属性字符串对象，然后根据不同的Span类型为属性字符串对象添加相应的样式和手势，创建完成的属性字符串对象依次入栈并按顺序拼接到新的属性字符串上，通过TextController控制器将拼接完成的属性字符串绑定到Text组件上展示出来。

1. 定义 CustomSpanType 枚举类型，此处定义了 Normal、Hashtag、Mention、VideoLink 和 DetailLink 五种类型。源码参考[TextModel.ets](./src/main/ets/model/TextModel.ets)。

```ts
export enum CustomSpanType {
  Normal, // 普通文本，不含任何特殊格式或标记
  Hashtag, // 话题标签
  Mention, // @提及
  VideoLink, // 视频链接
  DetailLink // 正文详情
}
```

2. 创建 CustomSpan 数据类，用于表示不同类型的 Span 对象。源码参考[TextModel.ets](./src/main/ets/model/TextModel.ets)。

```ts
export class CustomSpan {
  type: CustomSpanType; // 文本类型
  content: string; // 文本内容
  url?: string; // 跳转的链接地址

  constructor(type: CustomSpanType = CustomSpanType.Normal, content: string, url?: string) {
    this.type = type;
    this.content = content;
    if (url) {
      this.url = url;
    }
  }
}
```

3. 遍历自定义Span对象数组并检查字符长度。源码参考[StyledStringMessageItem.ets](./src/main/ets/components/StyledStringMessageItem.ets)。

```ts
processCustomMessage(customMessage: CustomMessage): MutableStyledString[] {
  let charCount = 0; // 遍历拼接customMessage.spans，记录已拼接的字符串长度
  const styledStrings: MutableStyledString[] = []; // 已生成的属性字符串数组
  customMessage.spans.forEach((span, index) => {
    // 已拼接字符长度超过140
    if (charCount >= MAX_STRING_LENGTH) {
      return;
    }
    // 判断正文内容是否超过140字符，超过140需要截取字符串并显示...全文
    // TODO：知识点：遍历消息片段并检查字符长度，为每个片段创建MutableStyledString对象，添加对应样式和手势
    if (charCount + span.content.length >= MAX_STRING_LENGTH) {
      this.handleExceedingSize(span, charCount, styledStrings);
    } else {
      this.processWithinSize(span, charCount, styledStrings);
    }
    charCount += span.content.length;
  })
  return styledStrings;
}
```

4. 为其中每个Span创建属性字符串对象，然后根据不同的Span类型为属性字符串对象添加相应的样式和手势，如果字符长度超过限制需要在末尾添加“...全文”，创建好的属性字符串放入数组styledStrings保存。源码参考[StyledStringMessageItem.ets](./src/main/ets/components/StyledStringMessageItem.ets)。

   - 字符数超过140时，末尾添加“...全文”，创建对应样式的属性字符串
    ```ts
    handleExceedingSize(span: CustomSpan, charCount: number, styledStrings: MutableStyledString[]) {
      const ELLIPSIS: string = '...';
      const FULL_TEXT: string = '全文';
      if (span.type === CustomSpanType.Normal) {
        // 正文内容下标140处为普通文本，截取该文本到下标140的字符串并拼接 ...全文
        styledStrings.push(new MutableStyledString(`${span.content.substring(0,
          MAX_STRING_LENGTH - charCount)}${ELLIPSIS}${FULL_TEXT}`, [
          {
            start: MAX_STRING_LENGTH - charCount + ELLIPSIS.length,
            length: FULL_TEXT.length,
            styledKey: StyledStringKey.FONT,
            styledValue: this.textAttribute
          },
          {
            start: MAX_STRING_LENGTH - charCount + ELLIPSIS.length,
            length: FULL_TEXT.length,
            styledKey: StyledStringKey.GESTURE,
            styledValue: this.generateClickStyle(span)
          }]));
      } else {
        // 正文内容下标140处为非普通文本，不截断直接拼接 ...全文，如果链接图标的pixelMap已存在，在对应类型的链接前添加图片类型的属性字符串
        if (span.type === CustomSpanType.VideoLink && this.imagePixelMap !== undefined) {
          styledStrings.push(new MutableStyledString(new ImageAttachment({
            value: this.imagePixelMap,
            size: {
              width: $r('app.integer.styled_text_video_link_icon_size'),
              height: $r('app.integer.styled_text_video_link_icon_size')
            },
            verticalAlign: ImageSpanAlignment.CENTER,
            objectFit: ImageFit.Contain
          })));
        }
        styledStrings.push(new MutableStyledString(`${span.content}${ELLIPSIS}${FULL_TEXT}`, [
          {
            start: 0,
            length: span.content.length,
            styledKey: StyledStringKey.FONT,
            styledValue: this.textAttribute
          },
          {
            start: 0,
            length: span.content.length,
            styledKey: StyledStringKey.GESTURE,
            styledValue: this.generateClickStyle(span)
          },
          {
            start: span.content.length + ELLIPSIS.length,
            length: FULL_TEXT.length,
            styledKey: StyledStringKey.FONT,
            styledValue: this.textAttribute
          },
          {
            start: span.content.length + ELLIPSIS.length,
            length: FULL_TEXT.length,
            styledKey: StyledStringKey.GESTURE,
            styledValue: this.generateClickStyle(span)
          }]));
      }
    }
    ```
   - 字符数未超过140时，创建对应样式的属性字符串。
    ```ts
    processWithinSize(span: CustomSpan, charCount: number, styledStrings: MutableStyledString[]) {
      if (span.type === CustomSpanType.Hashtag || span.type === CustomSpanType.Mention ||
        span.type === CustomSpanType.DetailLink) {
        styledStrings.push(new MutableStyledString(span.content, [
          {
            start: 0,
            length: span.content.length,
            styledKey: StyledStringKey.GESTURE,
            styledValue: this.generateClickStyle(span)
          },
          {
            start: 0,
            length: span.content.length,
            styledKey: StyledStringKey.FONT,
            styledValue: this.textAttribute
          }
        ]));
      } else if (span.type === CustomSpanType.VideoLink) {
        // 如果链接图标的pixelMap已存在，在对应类型的链接前添加图片类型的属性字符串
        if (this.imagePixelMap !== undefined) {
          styledStrings.push(new MutableStyledString(new ImageAttachment({
            value: this.imagePixelMap,
            size: {
              width: $r('app.integer.styled_text_video_link_icon_size'),
              height: $r('app.integer.styled_text_video_link_icon_size')
            },
            verticalAlign: ImageSpanAlignment.CENTER,
            objectFit: ImageFit.Contain
          })))
        }
        styledStrings.push(new MutableStyledString(span.content, [
          {
            start: 0,
            length: span.content.length,
            styledKey: StyledStringKey.GESTURE,
            styledValue: this.generateClickStyle(span)
          },
          {
            start: 0,
            length: span.content.length,
            styledKey: StyledStringKey.FONT,
            styledValue: this.textAttribute
          }
        ]));
      } else {
        styledStrings.push(new MutableStyledString(span.content, []));
      }
    }
    ```

5. 将数组styledStrings中的属性字符串按顺序拼接到属性字符串paragraphStyledString上。源码参考[StyledStringMessageItem.ets](./src/main/ets/components/StyledStringMessageItem.ets)。
```ts
// 将每个文本片段生成的属性字符串追加到属性字符串paragraphStyledString中
this.styledStrings.forEach((mutableStyledString: MutableStyledString, index: number) => {
  this.paragraphStyledString.appendStyledString(mutableStyledString);
})
```

6. Text组件挂载完成后通过TextController控制器将拼接完成的属性字符串绑定到Text组件上展示出来。源码参考[StyledStringMessageItem.ets](./src/main/ets/components/StyledStringMessageItem.ets)。

```ts
Text(undefined, { controller: this.controller })
  .width($r('app.string.styled_text_layout_full_size'))
  .fontSize($r('app.string.ohos_id_text_size_body1'))
  .margin({ top: $r('app.string.ohos_id_card_margin_start') })
  .onAppear(() => {
    // TODO：知识点：在Text组件挂载完成后绑定处理后的属性字符串
    this.controller.setStyledString(this.paragraphStyledString);
  })
```

7. 在文本中插入链接图标。
   
   - 在父组件的aboutToAppear生命周期回调中调用getPixmapFromMedia方法异步获取图标的PiexlMap。源码参考[StyledText.ets](./src/main/ets/pages/StyledText.ets)。
    ```ts
    async aboutToAppear(): Promise<void> {
      // 异步获取视频链接图标的PixelMap
      this.getPixelMapFromMedia($r('app.media.styled_text_ic_public_video'))
      // 初始化数据
      this.loadData();
    }

    /**
     * 从指定的媒体资源中获取PixelMap
     *
     * @param {Resource} resource - 要获取图像的媒体资源，包含资源的 bundle 名称、模块名称和 ID。
     */
    private async getPixelMapFromMedia(resource: Resource) {
      let unit8Array = await getContext(this).resourceManager.getMediaContent({
        bundleName: resource.bundleName,
        moduleName: resource.moduleName,
        id: resource.id
      })
      let imageSource = image.createImageSource(unit8Array.buffer.slice(0, unit8Array.buffer.byteLength))
      this.imagePixelMap = await imageSource.createPixelMap({
        desiredPixelFormat: image.PixelMapFormat.RGBA_8888
      })
    }
    ```
   - 子组件中监听到链接图标的PixelMap变化时，刷新Text组件绑定的属性字符串。源码参考[StyledStringMessageItem.ets](./src/main/ets/components/StyledStringMessageItem.ets)。
    ```ts
    @Link @Watch('onImagePixelMapChange') imagePixelMap: image.PixelMap | undefined; // 视频链接图标的pixelMap

    /**
     * 当链接图标的 PixelMap 更新后，重新生成属性字符串，将图片的属性字符串对象添加进去，并更新已绑定的属性字符串。
     */
    onImagePixelMapChange() {
      this.handleStyledString();
      // 更新展示的属性字符串
      this.controller.setStyledString(this.paragraphStyledString);
    }
    ```
    通过ImageAttachment添加图片。
    ```ts
    styledStrings.push(new MutableStyledString(new ImageAttachment({
      value: this.imagePixelMap,
      size: {
        width: $r('app.integer.styled_text_video_link_icon_size'),
        height: $r('app.integer.styled_text_video_link_icon_size')
      },
      verticalAlign: ImageSpanAlignment.CENTER,
      objectFit: ImageFit.Contain
    })));
    ```

### 高性能知识点

本示例使用了[LazyForEach](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/arkts-rendering-control-lazyforeach-V5)进行数据懒加载。

### 工程结构&模块类型

   ```
   styledtext                                   // har类型
   |---/src/main/ets/components                        
   |   |---StyledStringMessageItem.ets          // 视图层-属性字符串列表项组件
   |---/src/main/ets/mock                        
   |   |---MockData.ets                         // mock数据
   |---/src/main/ets/model                        
   |   |---DataSource.ets                       // 列表数据模型                        
   |   |---TextModel.ets                        // 数据类型定义
   |---/src/main/ets/pages                        
   |   |---StyledText.ets                       // 视图层-主页面
   ```

### 模块依赖

1. 本实例依赖[common模块](../../common/utils/src/main/resources)中的资源文件。
2. 本示例依赖[动态路由模块](../../common/routermodule/src/main/ets/router/DynamicsRouter.ets)来实现页面的动态加载。

### 参考资料

[Text组件](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-basic-components-text-V5)

[属性字符串](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-universal-styled-string-V5)
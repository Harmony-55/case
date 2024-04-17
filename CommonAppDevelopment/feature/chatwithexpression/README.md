# 表情聊天案例

### 介绍

本示例主要介绍如何在聊天信息中加入表情图片。通过使用CustomDialog创建表情键盘对话框，使用RichEdit接收所选表情的热键字符串，在发送信息时将热键转换为图片后显示在Richtext的聊天信息框中。

### 效果图预览

<img src="../../product/entry/src/main/resources/base/media/chat_with_expression.gif" width="200">

**使用说明**

1. 进入页面，在底部输入框中输入文字，点击输入框右边的表情图片按钮弹出表情键盘，在表情键盘中选择表情图片后点击发送，在聊天对话框中会显示聊天文字以及表情。

### 实现思路

1. 在CustomDialog中通过Grid创建表情键盘，选中表情图片后，将表情的热键添加到输入框中。源码参考[CustomFaceDialog.ets](./src/main/ets/components/CustomFaceDialog.ets)
    ```typescript
      Grid() {
        // TODO: 性能知识点：使用ForEach组件循环渲染数据
        ForEach(EmojiData, (item: EmojiModel) => {
          GridItem() {
            Image(item.imgSrc)
              .width(FaceGridConstants.EMOJI_IMAGE_SIZE)
              .height(FaceGridConstants.EMOJI_IMAGE_SIZE)
              .onClick(() => {
                // TODO 知识点：将表情热键添加到输入框中
                this.controller.addImageSpan(item.imgSrc, {
                  imageStyle: { size: [this.imageSize, this.imageSize], verticalAlign: ImageSpanAlignment.CENTER }
                });
              })
          }
        })
      }
      .maxCount(GRID_MAX_COUNT)
    ```
2. 点击发送时，通过图片信息前缀（resource:）以及后缀（.png）循环搜索，将聊天信息中的表情资源解析为html的image标签来显示表情图片。源码参考[ChatWithExpression.ets](./src/main/ets/view/ChatWithExpression.ets)
    ```typescript
    const EMOJI_RESOURCE: string = 'resource:'; // 资源前缀 (资源图片 resource://RAWFILE/01.png)
    const EMOJI_SUFFIX: string = '.png'; // 资源图片后缀
    // TODO 知识点：循环解析聊天信息中的表情图片
    let pos: number = strMessage.indexOf(EMOJI_RESOURCE);
    while (pos !== -1) {
      // 从pos后面找到.png所在位置
      const posPng = strMessage.indexOf(EMOJI_SUFFIX, pos);
      // 获取信息表情前面部分文字
      strContent += strMessage.substring(0, pos);
      if (posPng !== -1) {
        expressionNum += 1;
        // 获取表情热键
        const imgRes: string = strMessage.substring(pos, posPng + EMOJI_SUFFIX.length);

        strContent += EMOJI_RES_PREFIX;
        strContent += imgRes;
        strContent += EMOJI_MSG_SUFFIX_1;
        strContent += this.msgFontSize.toString();
        strContent += EMOJI_MSG_SUFFIX_2;
        strContent += this.msgFontSize.toString();
        strContent += EMOJI_MSG_SUFFIX_3;
        // 信息重新初始话为表情后面部分
        strMessage = strMessage.substring(posPng + EMOJI_SUFFIX.length);
      } else {
        // 没匹配到.png
        strContent += EMOJI_RESOURCE;
        strMessage = strMessage.substring(pos + EMOJI_RESOURCE.length);
      }
      pos = strMessage.indexOf(EMOJI_RESOURCE);
    }
    ```

### 高性能知识点

本示例使用了[LazyForEach](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-rendering-control-lazyforeach-0000001820879609)进行数据懒加载，同时搭配[组件复用](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/best-practices-long-list-0000001728333749#section36781044162218)能力以达到性能最优效果。

### 工程结构&模块类型
   ```
   chatwithexpression                            // har类型
   |---view
   |   |---ChatWithExpression.ets               // 视图层-表情聊天界面
   |---constants
   |   |---ChatConstants.ets                    // 常量
   |---model
   |   |---Emoji.ets                            // 表情资源
   |   |---Message.ets                          // 消息结构
   |   |---BasicDataSource.ets                  // 数据类型文件
   |---components
   |   |---CustomFaceDialog.ets                 // 表情键盘
   ```

### 模块依赖

本实例依赖[动态路由模块](../../feature/routermodule)实现页面的动态加载。   
本实例依赖[har包-common库中日志打印模块](../../common/utils/src/main/ets/log/Logger.ets)进行日志打印。 


### 参考资料

[richtext组件](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-richtext-0000001815767796)      
[LazyForEach](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-rendering-control-lazyforeach-0000001820879609)

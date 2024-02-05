# 自定义输入框样式

### 介绍

许多应用都有自定义输入框样式的需求，如某些支持语音输入的应用，通常希望输入框后面能够有语音图标，本例主要实现了这么一个自定义样式的输入框

### 效果图预览

![](../../product/entry/src/main/resources/base/media/custom_input_box.gif)

**使用说明**：

无

### 实现思路

1. 除了密码框后面的PasswordIcon，当前TextInput组件并不直接支持设置输入框前后的图标，因此需要在TextInput前后通过Image组件设置相应图标

    ```typescript
    Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Center }) {
      Image($r("app.media.edit"))
        //...
      TextInput()
        //...
      Image($r("app.media.voice"))
        //...
    }
    ```
1. 由于TextInput本身存在背景色，为了使其与前后图标更加协调，需要手动设置TextInput与其父组件的背景色
    ```typescript
    Flex() {
      //...
      TextInput().backgroundColor($r("sys.color.ohos_id_color_sub_background"))
      //...
    }.backgroundColor($r("sys.color.ohos_id_color_sub_background"))
    ```

### 高性能知识点

不涉及。

### 工程结构&模块类型

```
customtabbar                                    // har类型
|---view
|   |---CustomInputBoxView.ets                             // 视图层-自定义输入框页面
```

### 模块依赖

不涉及。

### 参考资料

1. [TextInput](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-textinput-0000001774121266)
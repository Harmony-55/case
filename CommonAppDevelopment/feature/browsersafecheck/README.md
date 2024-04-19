# 浏览器安全检查案例

### 介绍

本示例介绍了[@ohos.web.webview](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V2/js-apis-webview-0000001427902720-V2)组件和[Web](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V2/ts-basic-components-web-0000001477981205-V2)接口实现浏览器安全检查的功能。
该场景多用于浏览器使用时。

### 效果图预览

![](../../product/entry/src/main/resources/base/media/hand_wring_to_image.gif)

**使用说明**：

* 输入网址，如遇到风险网站则会提示。
* 点击"继续访问"继续访问网站，点击"返回"则返回上一页。

## 实现步骤

1. 

### 高性能知识点

**不涉及**

### 工程结构&模块类型

   ```
   browsersafecheck                                   // har
   |---components
   |   |---Browser.ets                                // 浏览器对象类型
   |   |---TitleBar.ets                               // Web组件
   |---view
   |   |---BrowserSafeCheck.ets                       // Web安全检查容器页面
   ```

### 模块依赖

**不涉及**

### 参考资料

[Web](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V2/ts-basic-components-web-0000001477981205-V2)

[@ohos.web.webview](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V2/js-apis-webview-0000001427902720-V2)


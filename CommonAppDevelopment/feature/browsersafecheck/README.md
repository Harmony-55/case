# 浏览器安全检查案例

### 介绍

本示例介绍了[@ohos.web.webview](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V2/js-apis-webview-0000001427902720-V2)组件和[Web](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V2/ts-basic-components-web-0000001477981205-V2)接口实现浏览器安全检查的功能。
该场景多用于浏览器使用时。

### 效果图预览

![](../../product/entry/src/main/resources/base/media/browser_safe_check.gif)

**使用说明**：

* 输入网址，如遇到风险网站则会提示。
* 点击"继续访问"继续访问网站，点击"返回"则返回上一页。

### 实现步骤

1. 构建一个 Browser 对象，集成浏览器的方法。
2. 创建一个自定义组件 TabletTitle，构成浏览器的工具栏。
3. 将Web组件封装到自定义组件 WebTab 内，在 onControllerAttached 方法内调用自定义对象 Browser 的 WebviewController 的 enableSafeBrowsing 方法，实现开启内核安全检查功能。
4. 在自定义组件 WebTab 内调用 onSafeBrowsingCheckResult 方法，该方法会在访问风险网站时收到回调信息，在回调内处理风险信息，跳转内核风险页面或弹出风险弹框提示。

```ts
Web({
  src: this.isPhone ? $rawfile('phone.html') : $rawfile('pad.html'),
  controller: this.browser.webController.controller
})
  .layoutWeight(1)
  .domStorageAccess(true)
  .onControllerAttached(() => {
    // 开启浏览器安全检测
    this.browser.webController.controller.enableSafeBrowsing(true);
  })
  .onSafeBrowsingCheckResult((callback) => {
    // 处理风险提示
    let jsonData = JSON.stringify(callback);
    let json: OnSafeBrowsingCheckResultCallback = JSON.parse(jsonData);
    if (json.threatType === ThreatType.THREAT_WARNING) {
      this.dialogController?.open();
    }
  })
```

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


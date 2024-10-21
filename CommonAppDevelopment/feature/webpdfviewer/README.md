# Web组件预览PDF及OFFICE文件实现案例

### 介绍

本案例通过Web组件实现**预览本地PDF文件**和**预览网络PDF文件**，代码为Tabs容器组件包含了两个独立的TabContent子组件，分别标示为**预览本地PDF文件**和**预览网络PDF文件**。每个子组件内部构建一个Web组件。第一个Web组件利用resource协议关联本地PDF文件路径以预览本地存储的PDF资源；第二个Web组件则通过配置网络链接属性，实现从互联网加载并预览远程PDF文件内容。

### 效果图预览

![](../../product/entry/src/main/resources/base/media/web_pdf_viewer.gif)

**使用说明**

1. 进入页面默认预览本地PDF文件，点击预览网络PDF文件按钮可以切换到预览网络PDF文件模块。

### 实现思路

#### 预览PDF实现思路

1. 本地PDF加载:通过resource协议（需在工程resources/rawfile 目录下添加PDF文件,通过RESOURCE_URL获取的PDF文件）来实现本地PDF文件资源的装载与呈现，在无需网络连接的情况下，也能顺利加载并预览用户本地PDF资源。
```javascript
Web({ src: RESOURCE_URL, controller: this.controller })
  .onProgressChange((event) => {
    if (event) {
      this.localProgressValue = event.newProgress
        if (this.localProgressValue >= TOTAL_VALUE) {
          this.isHiddenLocalProgress = false;
        }
     }
 })
 .domStorageAccess(true) // 设置是否开启文档对象模型存储接口（DOM Storage API）权限，默认未开启。
```
2. 网络PDF加载:通过设置网络链接属性，能够对接互联网上的PDF文件资源。提供有效的远程PDF文件URL（REMOTE_URL），实现云端PDF资源的加载与预览。
```javascript
Web({ src: REMOTE_URL, controller: this.controller })
  .onProgressChange((event) => {
    if (event) {
      this.remoteProgressValue = event.newProgress
        if (this.remoteProgressValue >= TOTAL_VALUE) {
          this.isHiddenRemoteProgress = false;
        }
     }
 })
 .domStorageAccess(true) // 设置是否开启文档对象模型存储接口（DOM Storage API）权限，默认未开启。
```
3. 网络PDF加载可以在[EntryAbility.ets](../../product/entry/src/main/ets/entryability/EntryAbility.ets)使用预连接[prepareForPageLoad](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V4/js-apis-webview-0000001813416660-V4#ZH-CN_TOPIC_0000001813416660__prepareforpageload10)，在[WebPDFViewer.ets](src/main/ets/view/WebPDFViewer.ets)中预加载[prefetchPage](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V4/js-apis-webview-0000001813416660-V4#ZH-CN_TOPIC_0000001813416660__prefetchpage10)接口来优化网络PDF加载的性能。
```javascript

// 通过WebviewController可以控制Web组件各种行为。一个WebviewController对象只能控制一个Web组件，且必须在Web组件和WebviewController绑定后，才能调用WebviewController上的方法（静态方法除外）。
webview.WebviewController.initializeWebEngine();
// 启动预连接，连接地址为即将打开的网址。
webview.WebviewController.prepareForPageLoad(REMOTE_URL, true, 1);

// 在远程PDF将要加载的页面之前调用，提前下载页面所需的资源，但不会执行网页JavaScript代码或呈现网页，以加快加载速度。
.onPageEnd(() => { 
  // 开启在线PDF预加载
  this.controller.prefetchPage(REMOTE_URL);
})
```
**注：** 其中domStorageAccess 方法用于控制Web中对文档对象模型存储（DOM Storage API）的启用状态，若将其设置为 false，可能会影响到PDF文件在Web中的预览功能，因此需要将其设为 true 以确保PDF文件能够正常预览。

#### 预览EXCEL实现思路
1. 网络excel加载，由于ArkWeb原生不支持excel的预览，需要依赖第三方插件完成相关的功能。在这里我们借助了微软的 Office Web Viewer来实现该功能。在body里内嵌一个iframe标签，将excel文件的下载地址填在对应file_url位置即可实现预览。

```html
<body>
<iframe
        src="http://view.officeapps.live.com/op/view.aspx?src=file_url"
        width="100%"
        height="800px"
        frameborder="0"
></iframe>
</body>
```

2. 本地excel加载，Office Web Viewer需要有外网可以访问的url才能实现在线预览，不满足本地预览条件，本地预览采用了JS三方插件 sheetjs来实现。实现思路:在页面添加一个文件选择按钮，监听按钮的change事件，当选中文件事情触发，读取文件数据，转成base64丢给sheetjs组件实现渲染
  ```js
function renderExcel(file) {
        if (!file) {
            console.log(`文件不存在`)
            return;
        }
        fileToBase64(file).then((base64) =>{
            console.log(`文件转base64格式成功`)
            const wb = XLSX.read(base64);
            const wsname = wb.SheetNames[0];
            let ws = wb.Sheets[wsname];
            const renderDom = document.querySelector('#container');
            renderDom.innerHTML = XLSX.utils.sheet_to_html(ws);
        }).catch((error) =>{
            console.error(error)
        })

    }

    function fileToBase64(file) {
        return new Promise((resolve, reject) =>{
            const reader = new FileReader();
            reader.readAsDataURL(file);
            reader.addEventListener("load", () => {
                console.log(`读取文件成功：${file.name}`)
                resolve(reader.result.split(',')[1])
            });
            reader.addEventListener("error", (error) => {
                reject(`读取文件时发生错误：${file.name}`)
            });
        })

    }

    const fileInput = document.querySelector('#files');
    fileInput.addEventListener('change', fileChange)

    function fileChange(ev) {
        const file = fileInput.files[0]
        renderExcel(file)
    }
  ```
  注意这个插件渲染的excel没有表格样式，需要自己通过css样式实现
  ```css
    #container {
            margin-top: 8px;
            margin-left: 8px;
        }

        #container td {
            border-left: 1px solid #000;
            border-top: 1px solid #000;
        }

         #container tr td:last-child {
            border-right: 1px solid #000;
         }

         #container table tbody tr:last-child td {
            border-bottom: 1px solid #000;
         }

        #container table {
            border-collapse: separate;
            text-indent: initial;
            border-spacing: 0px;
        }
  ```


#### 预览Word实现思路
1. ArkWeb不支持直接渲染word文件，需要借助js第三方插件实现。这里选择了docx-preview。
2. 实现思路：在页面添加一个文件选择按钮，监听按钮的change事件，当选中文件事情触发，读取文件数据，将数据直接丢给docx-preview 实现渲染效果
```js
const fileInput = document.querySelector("#files");
const renderDom = document.querySelector("#container");
fileInput.addEventListener('change', fileChange);

function fileChange(ev) {
    const file = fileInput.files[0];
    if (!file) {
        return;
    }

    docx.renderAsync(file, renderDom);
}
```

#### 预览PPT实现思路
1. 网络ppt加载，由于ArkWeb原生不支持ppt的预览，需要依赖第三方插件完成相关的功能。在这里我们借助了微软的 Office Web Viewer来实现该功能。在body里内嵌一个iframe标签，将ppt文件的下载地址填在对应file_url位置即可实现预览。

```html
<body>
<iframe
        src="http://view.officeapps.live.com/op/view.aspx?src=file_url"
        width="100%"
        height="800px"
        frameborder="0"
></iframe>
</body>
```

### 高性能知识点

本示例使用了[prepareForPageLoad](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V4/js-apis-webview-0000001813416660-V4#ZH-CN_TOPIC_0000001813416660__prepareforpageload10)预连接url，在加载url之前调用此API，对url只进行dns解析，socket建链操作，并不获取主资源子资源。还用到了[prefetchPage](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V4/js-apis-webview-0000001813416660-V4#ZH-CN_TOPIC_0000001813416660__prefetchpage10)在预测到将要加载的页面之前调用，提前下载页面所需的资源，包括主资源子资源，但不会执行网页JavaScript代码或呈现网页，以加快加载速度。

### 工程结构&模块类型

```
webpdfviewer                                     // har类型
|---view
|   |---WebPDFViewer.ets                         // PDF加载主页 
|---rawfile
|   |---web_local_docx                           
|   |   |---docx-preview.js                      // docx-preview插件
|   |   |---jszip.js                             // jszip插件
|   |   |---web_local_docx.html                  // 实现预览本地word文件效果的html文件
|   |   |---index.js                             // 对应的js脚本文件
|   |---web_local_excel                          
|   |   |---web_local_excel.html                 // 实现预览本地excel文件效果的html文件
|   |   |---index.js                             // 对应的js脚本文件
|   |---sample.pdf                               // PDF文件资源
|   |---sample.pptx                              // PPT文件资源
|   |---sample.excel                             // Excel文件资源
|   |---web_excel.html                           // 实现预览网络excel效果的html文件
|   |---web_ppt.html                             // 实现预览网络ppt效果的html文件
```

### 模块依赖

本实例依赖common模块来实现[资源](../../common/utils/src/main/resources/base/element)的调用以及路由模块来[注册路由](../routermodule/src/main/ets/router/DynamicsRouter.ets)。

### 参考资料

[Web](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-web-0000001860247877)

[Tabs](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-container-tabs-0000001815927636)

[Progress](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-progress-0000001862687613)




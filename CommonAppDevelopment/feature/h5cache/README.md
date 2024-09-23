# H5页面资源离线缓存案例

### 介绍

本示例介绍利用Web组件onInterceptRequest回调、http模块实现h5资源离线缓存的功能，该场景的场景。

### 效果图预览


**使用说明**

1. 进入本案例页面后，点击可点击下方按钮加载页面。
2. 第一次进入页面时，页面资源加载时会将需要缓存的资源保存到内存和磁盘中。
3. 后续重新进入页面时，因内存和磁盘中已经存在相应资源，会直接从内存/磁盘中读取，加速速度较首次加载快。

### 实现思路

h5页面加载时，通过onInterceptRequest回调拦截资源加载请求，将会先检查缓存路径中是否存在对应资源，若存在对应资源文件，则直接取出；若不存在，构造使用http模块发起请求，接收响应后将资源返回给原始请求的同时并保存到本地内存和磁盘中。

```typescript
Web({ src: this.url, controller: this.controller })
  .javaScriptAccess(true)
  .onInterceptRequest((event) => {
    // 资源请求url
    let url:string = event.request.getRequestUrl();
    // 资源类型：如https://cdnjs.cloudflare.com/ajax/libs/animejs/3.2.0/anime.min.js
    // 处理后type值为js
    let type:string;
    type = (url.split('.').pop() as string);
    // url匹配，是否为需要缓存的资源请求
    let matched:boolean = false;
    let cacheableResourceUrls:Array<string> = this.cacheableResourceUrls as Array<string>;
    for(let cacheableResourceUrl of cacheableResourceUrls) {
      if(new RegExp(cacheableResourceUrl, 'g').exec(url)) {
        matched = true;
        break;
      }
    }

    if(matched) {
      // 查询缓存
      let cacheResource = (this.offlineResourceManager as OfflineResourceManager).fetchFromCache(url, type);
      // TODO ：知识点：构造请求响应
      let responseWeb: WebResourceResponse = new WebResourceResponse();
      responseWeb.setResponseCode(200)
      const promise: Promise<String> = new Promise((resolve: Function, reject: Function) => {
        if (cacheResource) {
          // 返回缓存
          responseWeb.setResponseData(cacheResource as ResponseDataType);
          resolve("success");
        } else {
          // 发起请求
          let httpRequest: http.HttpRequest = http.createHttp();
          httpRequest.request(url, (err: BusinessError, data: http.HttpResponse) => {
            (this.offlineResourceManager as OfflineResourceManager).submitToCache(event.request.getRequestUrl(),
              data.result as ResponseDataType)
            responseWeb.setResponseData(data.result as ResponseDataType);
            // http响应返回后将promise设置成resolve状态
            resolve("success");
          })
        }
      })
      promise.then(() => {
        responseWeb.setResponseIsReady(true);
      })
      responseWeb.setResponseIsReady(false);
      return responseWeb;
    }

    return null
  })
```

### 高性能知识点

不涉及

### 工程结构&模块类型

```
fontdynamicregistration                             // har类型
|---src/main/ets/pages
|   |---SubWeb.ets                 // 主页面
|---src/main/ets/common
|   |---DiskCacheManager.ets      // 磁盘资源缓存管理
|   |---MemoryCacheManager.ets                 // 内存资源缓存管理
|   |---OfflineResourceManager.ets                 // 离线资源缓存管理
|   |---ResponseDataType.ets                 // 响应数据类型
|   |---WebParamsModel.ets                 // Web页面
|---src/main/ets/diskLruCache   // 手动实现的磁盘缓存
|   |---DiskCacheEntry.ets 
|   |---DiskLruCache.ets   
|   |---FileUtils.ets   
|---src/main/ets/thirdParty   // 三方文件
|   |---spark-md5.JS            // md5算法
```

### 模块依赖


### 参考资料

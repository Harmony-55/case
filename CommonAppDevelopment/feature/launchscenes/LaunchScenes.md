
# 应用启动页场景开发范例

## 场景星级
1颗星 

## 简介

在应用开发时，基本上都需要一个应用的启动页，包含logo和应用的说明语。根据需求在启动页后，展示广告内容，用户任意时刻可点击跳转进入首页。

## 场景概述

应用内设置一个启动页面作为App的入口页，设定一个定时器，定时器结束后，跳转相应的广告页面。广告页面有按钮，用户可随时点击跳转进入首页。

> 通过本篇文章的学习，你将学会：    
如何使用**router.replaceUrl替换当前页面**

## 使用router.replaceUrl替换当前页面
* 用应用内的某个页面替换当前页面，并销毁被替换的页面。不支持设置页面转场动效。

### 实现思路

> 通过router.replaceUrl(options: RouterOptions, mode: RouterMode): Promise<void> 进行当前页面的替换，[router.replaceUrl详情](https://docs.openharmony.cn/pages/v4.0/zh-cn/application-dev/reference/apis/js-apis-router.md/#routerreplaceurl9-3)。

### 开发步骤

通过onclick事件或定时器调用router.replaceUrl方法替换当前页面。源码参考[LaunchPage.ets](../../product/entry/src/main/ets/pages/LaunchPage.ets)
  ```ts
  setTimeout(() => {
      try {
        router.replaceUrl({ url: 'pages/LaunchAdvertPage' }, router.RouterMode.Standard)
      } catch (err) {
        logger.error(TAG, '%{public}s', `replaceUrl failed, code: ${err.code}, message: ${err.message}`);
      }
    }, 5000)
  ```
### 效果展示

![launchScenes.gif](..%2F..%2F..%2F..%2F..%2FlaunchScenes.gif)
# Navigation路由拦截案例

### 介绍

本示例介绍在Navigation中如何完成路由拦截：首次登录时记录登录状态，再次登录时可以直接访问主页无需重复登录，当退出登录时，下次需重新登录。

### 效果图预览

<img src="../../product/entry/src/main/resources/base/media/navigation_interceptor.gif" width="300">

**使用说明**
1. 点击Navigation路由拦截案例。
2. 在弹出的半模态页面中勾选"阅读并同意协议"，点击按钮"手机号码一键登录"。
3. 进入主页，点击返回上级页面按钮，重新点击Navigation路由拦截案例，即可直接进入主页，不需要重复登录。
4. 点击主页的"退出登录"按钮，退出案例，此时点击Navigation路由拦截案例需重新登录。

### 实现思路
1、注册需要拦截的页面+初始化登录状态（true：已登录过，false：未登录），[EntryView.ets](../../product/entry/src/main/ets/pages/EntryView.ets)
```typescript
aboutToAppear(): void {
  // 初始化登录状态
  AppStorage.setOrCreate("login", false) 
}
```
2、在路由模块增加路由拦截器[interceptor.ets](../routermodule/src/main/ets/interceptor/Interceptor.ets)，定义拦截方法。
```typescript
/**
 * 定义重定向类
 */
export class RedirectModel {
  routerInfo: RouterInfo = RouterInfo.HOME_PAGE;
  param?: string = '';
}

/**
 * 定义拦截器方法
 */
export class Interceptor {
  // 定义拦截页和排除页
  static includePage: Map<string, RouterInfo> = new Map<string, RouterInfo>();
  static excludePage: Map<string, RouterInfo> = new Map<string, RouterInfo>();
  // 默认重定向页是首页
  static redirectModel: RedirectModel = new RedirectModel();

  /**
   * 注册需要拦截的页面
   */
  public static registerIncludePage(routerInfo: RouterInfo): void {
    Interceptor.includePage.set(routerInfo.pageName, routerInfo);
  }

  /**
   * 注册需要放行的页面
   */
  public static registerExcludePage(routerInfo: RouterInfo): void {
    Interceptor.excludePage.set(routerInfo.pageName, routerInfo);
  }

  /**
   * 通过获取页面栈跳转到指定页面
   */
  public static interceptor(routerInfo: RouterInfo, param?: string): boolean {
    // 记录来源页和参数，以便于成功后重定向
    Interceptor.redirectModel.routerInfo = routerInfo;
    Interceptor.redirectModel.param = param;
    // 如果当前页需要拦截并且处于未登录状态
    if (Interceptor.includePage.get(routerInfo.pageName) && !AppStorage.get("login")) {
      // 跳到登录页
      DynamicsRouter.push(RouterInfo.MULTI_MODAL_TRANSITION, param);
      return true;
    }
    return false;
  }
}
```
3、在路由模块的动态路由.push()中调用拦截方法，如果未登录且跳转页面为需要拦截的页面，则跳转到登录页，[DynamcicsRouter.ets](../routermodule/src/main/ets/router/DynamicsRouter.ets)
```typescript
// 通过获取页面栈跳转到指定页面
public static async push(routerInfo: RouterInfo, param?: string): Promise<void> {
  if (Interceptor.interceptor(routerInfo)) {
    return;
  }
}
```
4、在登录页点击：一键登录后，登录成功，登录状态置为true，且跳转到主页，[HalfModalWindow.ets](../multimodaltransion/src/main/ets/view/HalfModalWindow.ets)
```typescript
Button("手机号码一键登录")
  .onClick(() => {
    if (this.isConfirmed) {
      AppStorage.set("login", true); // 首次登录成功，状态置为true
      DynamicsRouter.pop();
      DynamicsRouter.push(RouterInfo.NAVIGATION_INTERCEPTOR); // 跳转到主页
    }
  })
```
5、详情页中点击：注销登录，登录状态置为false，退出登录，[interceptorPage.ets](../navigationinterceptor/src/main/ets/view/InterceptorPage.ets)
```typescript
@StorageLink('login') hasLogin: boolean = true;
        
Button($r('app.string.naviagtion_interceptor_loginout'))
  .onClick(() => {
    this.hasLogin = false; // 注销登录
    DynamicsRouter.pop(); // 退出登录
  })
  .width("100%")
```
### 高性能知识点

不涉及

### 工程结构&模块类型

   ```
   navigationinterceptor                           // har类型
   |---src/main/ets/view
   |   |---interceptorPage.ets                     // 视图层-主页
   |---src/main/ets/model
   |   |---DataModel.ets                           // 模型层-数据模块
   routermodule                                    // har类型
   |---src/main/ets/interceptpr
   |   |---interceptor.ets                         // 模型层-拦截器方法类
   ```

### 模块依赖

[har包-common库中UX标准](../../common/utils/src/main/resources/base/element)  
[@ohos/routermodule(动态路由)](../../feature/routermodule)

### 参考资料

[Navigation参考文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ts-basic-components-navigation-0000001815927580)
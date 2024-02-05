# 本地持久化登录

### 介绍

本用例实现了判断登陆状态以及等都信息本地持久化。

### 效果图预览

![](../../product/entry/src/main/resources/base/media/local_persistence.gif) 

**使用说明**：

1.进入页面，点击进入功能页，会提示登录，点击手机号码一键登录，此时已经会进入登录状态。
2.再次点击进入功能页，会跳转到相应功能页。
3.点击退出界面，退出登录，且返回到首页。

### 实现思路

1. 使用data_preferences来获取、修改、删除已保存的用户登录信息。源码参考[LocalDataManager.ets](./src/main/ets/pages/LocalDataManager.ets)。

```ts
static getLoginUserModel(context: Context, callback: (userData: LoginUserModel) => void) {
  ...
  try {
    // 获取Preferences实例
    let promise = data_preferences.getPreferences(context, userPreferenceKey);
    promise.then((object) => {
      try {
        // 从缓存的Preferences实例中获取键对应的值，默认为空字符串
        let namePromise = object.get(userModelKey, '')
        namePromise.then((data) => {
          ...
        }).catch((err: Error) => {
          ...
        })
      } catch (err) {
        ...
      }
    }).catch((err: Error) => {
      ...
    })
  } catch (err) {
    ...
  }
}
```
2.使用AppStorage，设置全局登录信息，方便使用。源码参考[LocalDataManager.ets](./src/main/ets/pages/LocalDataManager.ets)和[MainView.ets](./src/main/ets/pages/MainView.ets)
```ts
static setLoginUserModel(context: Context, userData: LoginUserModel, callback: () => void) {
  try {
    // 获取Preferences实例
    let promise = data_preferences.getPreferences(context, userPreferenceKey);
    promise.then((object) => {
      try {
        // 将数据写入缓存的Preferences实例中
        let setPromise = object.put(userModelKey, JSON.stringify(userData));
        setPromise.then(() => {
          // 可通过flush将Preferences实例持久化
          let flushPromise = object.flush();
          flushPromise.then(() => {
            // 使用AppStorage设置全局登录用户信息
            AppStorage.setOrCreate<LoginUserModel>(userModelKey, userData)
            ...
          }).catch((err: Error) => {
            ...
          })
        }).catch((err: Error) => {
          ...
        })
      } catch (err) {
        ...
      }
    }).catch((err: Error) => {
      ...
    })
  } catch (err) {
    ...
  }
}

@Component
export struct Login {
  // 全局保存的登录信息
  @StorageLink(userModelKey) userData: LoginUserModel = new LoginUserModel();
  ...
}
```

### 高性能知识点

**不涉及**

### 工程结构&模块类型

```
page                               // har类型
|---FunctionPage.ets               // 功能弹窗页面
|---LocalDataManager.ets           // 登录信息持久化方法
|---LoginPage.ets                  // 登录弹窗页面
|---LoginUserModel.ets             // 数据模型
|---MainView.ets                   // 主页面

```

### 模块依赖

本实例依赖common模块来实现[日志](../../common/utils/src/main/ets/Logger.ets)的打印、[资源](../../common/utils/src/main/resources/base/element)
的调用。

### 参考资料

[用户首选项](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-data-preferences-0000001820880633)
[应用级变量的状态管理](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-state-management-0000001821000989)




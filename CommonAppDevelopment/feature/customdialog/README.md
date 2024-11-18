# 全局弹窗封装案例

### 介绍

本示例介绍四种弹窗的案例。
1. 自定义弹窗：将自定义弹窗封装成自定义组件的方式，使用一句代码即可控制显示；
2. 子窗口弹窗：使用子窗口的方式实现弹窗，使用一句代码即可展示；
3. [全局状态保留能力弹窗](../../common/utils/src/main/ets/component/README.md)：通过GlobalStateDialogManager实现视频评论弹窗；
4. NavDialog弹窗：使用NavDestination组件的Dialog模式实现与前一个页面的联动的图文评论弹窗。

### 效果预览图

![](../../product/entry/src/main/resources/base/media/custom_dialog.gif)

**使用说明**
1. 进入首页，在视频流界面，点击右侧“红包”会弹出一个子窗口弹窗，点×关闭弹窗。
2. 在视频流界面，点击侧边栏“头像下关注”、“点赞”、“收藏”、“分享”会显示自定义弹窗，点击取消关闭。
3. 在视频流界面，点击侧边栏“评论”图标，会显示评论区，上下滑动可以浏览评论，点击空白处或者关闭按钮可以关闭评论组件，再次点击评论按钮则恢复上一次浏览评论位置。
4. 在视频流界面，点击底部(页面右下角)上升热点栏“xx万人在看>”图标，即可拉起评论区弹窗，同时图文页面自适应缩小，此时在图文区域（或者滚动到顶部的评论区）可以通过手势向下滑动，缩小评论区高度的同时，增加图文页面的高度，实现联动效果。点击关闭或向下滑超过一半可以关闭评论区。

### 下载安装
```typescript
ohpm install @ohos-cases/custom_dialog
```

### 快速使用
1. 自定义弹窗快速使用
   
(1) 通过点击事件更改弹窗显隐控制
```typescript
// 点击修改visible变量后，visible的值可以被Dialog组件监听并响应
.onClick(() => this.visible = !this.visible)
```
(2) 构建自定义弹窗
```typescript
/**
 * 通过双向绑定visible变量，开启自定义弹窗封装组件
 * visible: 弹窗是否展示
 */
Dialog({
visible: $visible,
})
```
2. 子窗口弹窗快速使用

(1) 初始化对象
```typescript
// 获取windowStage并初始化SubWindowApi对象
@StorageLink('windowStage') windowStage: window.WindowStage | undefined = AppStorage.get('windowStage');
private SubWindowApi: api.SubWindowApi | null = null;
```
(2) 调用接口展示子窗口弹窗
```typescript
// TODO: 知识点：使用子窗口弹窗
// 通过点击事件触发弹窗
onClick(() => {
if (this.windowStage) {
   this.SubWindowApi = new api.SubWindowApi();
  }
/**
* 创建并展示弹窗
* SubWindowApi: SubWindowApi对象
* windowStage: WindowStage对象
*/
showApiSubWindow(this.SubWindowApi, this.windowStage);
})
```
3. 全局状态保留弹窗快速使用

(1) 根据全局弹窗配置项构造布局及内容
```typescript
// 内容
commentData: CommentDataSource

// 布局
@Builder
function commentBuilder(commentData: CommentDataSource): void {
  CommentComponent({ commentData: commentData })
}
```

(2) 将内容布局并填充内容传入构造控制全局弹窗
```typescript
/**
 * 控制全局弹窗的显隐及内容布局并填充内容
 * GlobalStateDialogConfigOfModule: 配置全局弹窗
 */
GlobalStateDialogManagerOfModule.operateGlobalStateDialog({
  wrapBuilder: wrapBuilder(commentBuilder),
  params: this.commentData
});
```
(3) 开启弹窗
```typescript
// TODO: 知识点：使用全局状态保留能力弹窗
// 开启弹窗
GlobalStateDialogManagerOfModule.operateGlobalStateDialog({ isShowGlobalStateDialogOfModule: true });
```
4. NavDialog弹窗快速使用

(1) 子实现窗口组件UI，为其配置路由，在主页面配置使用NavDestination组件作为子页面根容器
```typescript
// NavDialogComment组件配置路由
@AppRouter({ name: "customdialog/NavDialogComment" })
@Component
export struct NavDialogComment{
  ...
}

// 配置全局pageMap，源码可参考: ../product/entry/src/main/ets/pages/EntryView.ets
@Entry
@Component
struct EntryView {
  // 组件模块路径
  private readonly customdialog: string = "customdialog/NavDialogComment";
}
  ...
  @Builder
  pageMap(name: string, param: ESObject) {
    ...
  } else if (this.customdialog === name) {
    // customdialog需要设置成dialog
    NavDestination() {
      // 根据模块名，获取WrappedBuilder对象，通过builder接口创建页面
      DynamicsRouter.getBuilder(name).builder(param);
    }
    // 需要背景透明，设置为DIALOG
    .mode(NavDestinationMode.DIALOG)
    ...
  }
}
```
(2) 准备点击页面和弹窗页面的尺寸关联，通过@LocalStorageLink装饰器配置的状态变量实现联动
```typescript
// 点击页面
@Component
export struct VideoSwiper {
  @LocalStorageLink('ndDialogHeight') ndDialogHeight: number = 0;
  @LocalStorageLink('ndPageHeight') ndPageHeight: number = 0;
  ...
  // 如需实现主页面大小随弹窗变化，需参考VideoSwiper.ets配置组件高度
}
// 弹窗页面
@Component
export struct NavDialogComment{
  @LocalStorageProp('ndPageHeight') ndPageHeight: number = 0;
  @LocalStorageLink('ndDialogHeight') ndDialogHeight: number = 0;
  ...
}
```
(3) 在使用组件页面设置点击评论button时回调，并添加跟手动画及动态路由
```typescript
// 主页面调用使用NavDialog弹窗的组件，回调时将组件页面push到动态路由
this.hotspotBar(() => {
  animateTo({ duration: Constants.COMMENT_DIALOG_TRANS_DURATION, curve: Curve.Ease }, () => {
    this.ndDialogHeight = this.ndPageHeight * Constants.COMMENT_DIALOG_SCALE;
  })
  DynamicsRouter.pushUri("customdialog/NavDialogComment") // TODO: 新路由没有push方法
  logger.info(TAG, `open dialog`);
})
// 设置使用NavDialog弹窗的组件点击时触发回调
@Builder
hotspotBar(callback: () => void) {
  ...
  // TODO: 知识点：使用NavDialog弹窗
  .onClick(callback) // 开启navDialog
  ...
}
```
### 属性(接口)说明
Dialog组件属性

|     属性     |    类型    |   释义    | 默认值 |
|:----------:|:--------:|:-------:|:---:|
|  visible   | boolean  | 展示自定义弹窗 |  -  |

SubWindowFunction包装类

|        属性        |                                     类型                                     |       释义       |   默认值   |
|:----------------:|:--------------------------------------------------------------------------:|:--------------:|:-------:|
| showApiSubWindow | (SubWindowApi: api.SubWindowApi, windowStage: window.WindowStage) => void  |    创建并展示弹窗     |    -    |
| hideApiSubWindow |                  (SubWindowApi: api.SubWindowApi) => void                  |      隐藏弹窗      |    -    |

GlobalStateDialogManagerOfModule类

|            属性             |                                       类型                                        |              释义               |   默认值   |
|:-------------------------:|:-------------------------------------------------------------------------------:|:-----------------------------:|:-------:|
| operateGlobalStateDialog  |   (GlobalStateDialogConfigOfModule: GlobalStateDialogConfigOfModule) => void    |        控制全局弹窗的显隐及内容布局         |    -    |

GlobalStateDialogConfigOfModule接口

|                 属性                 |             类型             | 释义  |         默认值         |
|:----------------------------------:|:--------------------------:|:---:|:-------------------:|
|  isShowGlobalStateDialogOfModule   |          boolean           | 显隐  |      undefined      |
|            wrapBuilder             | WrappedBuilder<[ESObject]> | 布局  |      undefined      |
|               params               |          ESObject          | 内容  |      undefined      |

NavDialogComment组件

|          属性           |        类型        |            释义            |     默认值     |
|:---------------------:|:----------------:|:------------------------:|:-----------:|
|     ndPageHeight      |      number      |        关联主页面的子窗高度        |      0      |
|    ndDialogHeight     |      number      |       关联主页面的子窗评论高度       |      0      |

### 实现思路
本示例主要介绍四种弹窗实现，UI实现参考[短视频切换](../shortvideo/README.md)，四种弹窗分别为：自定义弹窗、子窗口弹窗、全局状态保留能力弹窗、NavDialog弹窗。

1. 自定义弹窗封装成自定义组件的方式使用。

(1) 创建自定义弹窗组件。源码参考[CustomDialogView.ets](src/main/ets/components/CustomDialogView.ets)。
```typescript
@CustomDialog
export struct CustomDialogView {
  // visible控制显隐
  @Link visible: boolean;
  // 绑定弹窗组件
  controller: CustomDialogController;
  // 弹窗交互事件参数，点击确认和取消按钮时的回调函数
  onCancel?: () => void;
  onConfirm?: () => void;

  build() {
    Row() {
      Button()
        .onClick(() => {
          this.visible = false;
          this.onCancel?.();
        })
    }
  }
}
```
(2) 自定义组件Dialog，对自定义弹窗组件进行二次封装。源码参考[Dialog.ets](src/main/ets/components/Dialog.ets)。
```typescript
@Component
export struct Dialog {
  // 监听外部传入的visible变量，visible值发生变化时触发onChange回调函数
  @Watch("onChange") @Link visible: boolean;
  onCancel?: () => void;
  onConfirm?: () => void;
  // 通过CustomDialogController的builder参数绑定弹窗组件CustomDialogView
  private controller = new CustomDialogController({
    builder: CustomDialogView({
      visible: $visible,
      onCancel: this.onCancel,
      onConfirm: this.onConfirm,
    }),
  })

  /**
   * 当visible的值变化时触发回调
   */
  onChange(): void{
    if (this.visible) {
      this.controller.open();
    } else {
      this.controller.close();
    }
  }

  // 二次封装的Dialog组件主要通过控制器控制弹窗，不需要任何界面
  build() {
  }
}
```
(3) 使用自定义弹窗。源码参考[Side.ets](src/main/ets/view/Side.ets)。
```typescript
@Component
export struct Side {
  // TODO: 知识点：使用自定义弹窗
  // 外部定义visible变量作为弹窗组件入参，控制弹窗显隐
  @State visible: boolean = false;

  build() {
    ...
      Button()
        // TODO: 知识点：使用自定义弹窗
        // 点击修改visible变量后，visible的值可以被Dialog组件监听并响应
        .onClick(() => this.visible = !this.visible)

      // TODO: 知识点：使用自定义弹窗
      // 通过双向绑定visible变量，开启自定义弹窗封装组件
      Dialog({
        visible: $visible,
      })
    }
  }
}
```

2. 使用子窗口的方式实现弹窗

(1) 创建子窗口。源码参考[SubWindowApi.ets](src/main/ets/components/SubWindowApi.ets)。
```typescript
  // 创建子窗口
  private createSubWindow(windowStage: window.WindowStage | null) {
    try {
      if (!windowStage) {
        return;
      }
      windowStage.createSubWindow('mySubWindow', (err: BusinessError, data) => {
        if (err.code) {
          console.error("Failed to create the subwindow, Cause: " + JSON.stringify(err));
          return;
        }
      });
    } catch (exception) {
      console.error("Failed to create the window, Cause: " + JSON.stringify(exception));
    }
  }
```
(2) 为子窗口单独加载命名路由页面。源码参考[SubWindowApi.ets](src/main/ets/components/SubWindowApi.ets)。
```typescript
  // 为当前WindowStage加载命名路由页面
  private loadContent(path: string) {
    if (this.subWindow) {
      // TODO: 知识点: 用loadContentByName为当前窗口加载命名路由页面，通过LocalStorage传递状态属性给加载的页面
      this.subWindow.loadContentByName(path, this.Storage, (err: BusinessError) => {
        if (this.subWindow) {
          try {
            this.subWindow.setWindowBackgroundColor(maskColor);
          } catch (exception) {
            console.error('Failed to set the background color. Cause: ' + JSON.stringify(exception));
          };
        }
        if (err.code) {
          console.error("Failed to load the content. Cause:" + JSON.stringify(err));
          return;
        }
      });
    }
  }
```
(3) 展示子窗口。源码参考[SubWindowApi.ets](src/main/ets/components/SubWindowApi.ets)。
```typescript
  // 显示当前窗口
  private showSubWindow() {
    if (this.subWindow) {
      this.subWindow.showWindow((err: BusinessError) => {
        if (err.code) {
          console.error('Fail to show window, Cause: ' + JSON.stringify(err));
        }
      })
    }
  }
```
(4) 销毁子窗口。源码参考[SubWindowApi.ets](src/main/ets/components/SubWindowApi.ets)。
```typescript
  // 销毁当前窗口
  private destroySubWindow() {
    if (this.subWindow) {
      this.subWindow.destroyWindow((err) => {
        if (err.code) {
          console.error('Fail to destroy the window. Cause:' + JSON.stringify(err));
          return;
        }
        this.subWindow = null;
      });
    }
  }
```
(5) 使用子窗口弹窗。源码参考[Side.ets](src/main/ets/view/Side.ets)及[RedEnvelopeSubWindow.ets](src/main/ets/view/RedEnvelopeSubWindow.ets)。
```typescript
// TODO: 知识点：使用子窗口弹窗
// 获取windowStage并初始化SubWindowApi对象
@StorageLink('windowStage') windowStage: window.WindowStage | undefined = AppStorage.get('windowStage');
private SubWindowApi: api.SubWindowApi | null = null;

// TODO: 知识点：使用子窗口弹窗
// 通过点击事件触发弹窗
onClick(() => {
if (this.windowStage) {
   this.SubWindowApi = new api.SubWindowApi();
  }
showApiSubWindow(this.SubWindowApi, this.windowStage);
})
```
3. 使用[全局状态保留能力弹窗](../../common/utils/src/main/ets/component/README.md)弹窗方式实现弹窗

(1) 使用GlobalStateDialogManagerOfModule来操作全局状态保留能力弹窗的布局内容以及显隐。源码参考[Side.ets](src/main/ets/view/Side.ets)。
首先程序入口页对全局弹窗初始化，在全局入口页设置弹窗位置GlobalStateDialog()。
```typescript
// 初始化
aboutToAppear(): void {
  GlobalStateDialogManagerOfModule.getGlobalStateDialogNodeControllerOfModule().setUIContext(this.getUIContext());
}

// 设置全局状态保留能力弹窗
  ...
  GlobalStateDialogOfModule()
```
(2) 初始化及评论内容更改时，使用operateGlobalStateDialog函数配置弹窗内容布局，如下：
```typescript
  @Link @Watch('changeCommentData') commentData: CommentDataSource; // 当评论内容更改时刷新全局弹窗

  changeCommentData() {
    GlobalStateDialogManagerOfModule.operateGlobalStateDialog({
      wrapBuilder: wrapBuilder(commentBuilder),
      params: this.commentData
    });
  }

  aboutToAppear(): void {
    this.changeCommentData();
  }
  
  @Builder
  function commentBuilder(commentData: CommentDataSource): void {
    CommentComponent({ commentData: commentData })
  }
```
(3) 按钮点击时引入GlobalStateDialogManagerOfModule通过operateGlobalStateDialog函数配置弹窗显示，如下：
```typescript
.onClick(() => {
  // TODO: 知识点：使用全局状态保留能力弹窗
  // 开启全局弹窗
  GlobalStateDialogManagerOfModule.operateGlobalStateDialog({ isShowGlobalStateDialogOfModule: true });
})
```
(4) 使用全局状态保留能力弹窗弹窗。源码参考[Side.ets](src/main/ets/view/Side.ets)。
```typescript
// TODO: 知识点：使用全局状态保留能力弹窗
// 准备数据(示例中为评论数据)
@Builder
function commentBuilder(commentData: CommentDataSource): void {
  CommentComponent({ commentData: commentData })
}

// TODO: 知识点：使用全局状态保留能力弹窗
// 控制全局弹窗的显隐及内容布局并填充内容
GlobalStateDialogManagerOfModule.operateGlobalStateDialog({
  wrapBuilder: wrapBuilder(commentBuilder),
  params: this.commentData
});

// TODO: 知识点：使用全局状态保留能力弹窗
// 开启弹窗
GlobalStateDialogManagerOfModule.operateGlobalStateDialog({ isShowGlobalStateDialogOfModule: true });
```
4. 使用NavDestination组件的Dialog模式实现NavDialog弹窗

(1) NavDialog弹窗，通过Navigation组件作为路由导航根容器，使用NavDestination组件作为评论区子页面的根容器，页面UI参考[VideoSwiper.ets](src/main/ets/view/VideoSwiper.ets)
```typescript
// VideoSwiper主页面
// TODO: 知识点：使用NavDialog弹窗
this.hotspotBar(() => {
  animateTo({ duration: Constants.COMMENT_DIALOG_TRANS_DURATION, curve: Curve.Ease }, () => {
    this.ndDialogHeight = this.ndPageHeight * Constants.COMMENT_DIALOG_SCALE;
  })
  DynamicsRouter.pushUri("customdialog/NavDialogComment") // TODO: 新路由没有push方法
  logger.info(TAG, `open dialog`);
})
        
// 底部栏自定义组件实现
@Builder
hotspotBar(callback: () => void) {
  // 上升热点
  Row() {
    ...
  }
  // TODO: 知识点：使用NavDialog弹窗
  .onClick(callback) // 开启navDialog
  ...
}
```
(2) 创建评论区子页面。源码参考[NavDialogComment.ets](src/main/ets/components/NavDialogComment.ets)

使用NavDestination组件子页面的根容器，设置mode属性为NavDestinationMode.DIALOG。
此模式默认透明，进出页面栈不影响下层NavDestination的生命周期，不支持系统转场动画，所以可以实现评论区和商品页面同时展现，同时需要自己定义转场动画。

> 除了弹窗的转场动画，同时还需要设置图文缩小的动画，以实现衔接（此内容在上一步中已经实现），并保持转场动画时长略大于主页缩小动画，避免出现衔接空白。
>
> 如果显示评论区时不想显示底部信息栏，可以设置弹窗高度直接覆盖，可以简化实现代码。
```typescript
Column() {
  // 评论弹窗上部的蒙版，用于附加手势和确定评论弹窗高度
  Column()
    .width($r('app.string.custom_dialog_navdialog_full_size'))
    .height(this.ndPageHeight - this.ndDialogHeight - Constants.INFO_BAR_HEIGHT)
    .backgroundColor(Color.Transparent)
    ...

  Column() {
    NavComment({
      isGesture: this.isGesture,
      listScrollAble: this.listScrollAble,
      close: () => {
        this.closeDialog();
      }
    })
  }
  .width($r('app.string.custom_dialog_navdialog_full_size'))
    .height(this.ndDialogHeight + Constants.INFO_BAR_HEIGHT) // 提高弹窗的高度，用以覆盖底部信息栏
    .backgroundColor(Color.White)
    .transition(
      TransitionEffect
        .move(TransitionEdge.BOTTOM)// 动画时间要比上一个页面的动画快一点，避免出现空白衔接
        .animation({ duration: Constants.COMMENT_DIALOG_TRANS_DURATION, curve: Curve.FastOutSlowIn }))
    ...
}
  .width($r('app.string.custom_dialog_navdialog_full_size'))
  .height($r('app.string.custom_dialog_navdialog_full_size'))
```
(3) 设置手势实现动态联动效果。源码参考：[NavDialogComment.ets](src/main/ets/components/NavDialogComment.ets)及[NavComment.ets](src/main/ets/components/NavComment.ets)。

主页和弹窗页面的尺寸需要联动修改，通过@LocalStorageLink装饰器配置的状态变量，即可实现二者高度的联动，同时设置手势属性实现实时跟手联动效果。
```typescript
Column() {
  NavComment({
    isGesture: this.isGesture,
    listScrollAble: this.listScrollAble,
    close: () => {
      this.closeDialog();
    }
  })
}
.width($r('app.string.custom_dialog_navdialog_full_size'))
.height(this.ndDialogHeight + Constants.INFO_BAR_HEIGHT) // 提高弹窗的高度，用以覆盖底部信息栏
  ...
.parallelGesture(PanGesture({ direction: PanDirection.Vertical })
.onActionUpdate((event) => {
  if (!this.isGesture || this.ndDialogHeight <= 0) {
    return;
  }
  // 计算当前弹窗的高度
  const curDialogHeight = this.initDialogHeight - event.offsetY;
  if (curDialogHeight < 0) {
    this.ndDialogHeight = 0;
  } else if (curDialogHeight <= this.initDialogHeight) {
    this.ndDialogHeight = curDialogHeight;
  }
})
.onActionEnd(() => {
  if (!this.isGesture && this.ndDialogHeight === this.initDialogHeight) {
    return;
  }
  if (this.ndDialogHeight < Constants.COMMENT_DIALOG_MIN_HEIGHT) {
    this.closeDialog();
  } else {
    this.recoveryDialog();
  }
  // 手势结束后，重新允许列表滚动
  this.listScrollAble = true;
}), GestureMask.Normal)
```
通过onActionUpdate实时修改弹窗的高度，在抬手时通过onActionEnd回调实现关闭弹窗或者恢复弹窗以及相应的动画效果。

此处有一个注意点是同步评论区List组件的滑动手势和前面手动设置的自定义滑动手势。首先需要监听评论区的滑动位置，只有用户不在浏览状态（也就是List偏移不为0）
时才可以触发自定义手势。其次绑定自定义手势使用parallelGesture，使系统的List滑动手势和自定义绑定的手势都能够触发，避免滑动冒泡事件被阻塞。

```typescript
// comments list
List({ space: Constants.COMMENT_SPACE, scroller: this.scroller }) {
  // TODO: 高性能知识点: LazyForEach按需加载，提高加载性能。
  LazyForEach(this.data, (item: number, index: number) => {
    ListItem() {
      this.commentItem(index + 1) // index from 1
    }
  }, (item: number) => item.toString())
}
.width($r('app.string.custom_dialog_navdialog_full_size'))
  // TODO: 高性能知识点: 使用了cachedCount设置预加载的评论，提高快速滑动时的性能。
  .cachedCount(Constants.COMMENTS_LIST_CACHE)
  .padding({
    left: $r('app.integer.custom_dialog_navdialog_comment_padding'),
    right: $r('app.integer.custom_dialog_navdialog_comment_padding')
  })
  .edgeEffect(EdgeEffect.Spring)
  .onScroll(() => {
    const offsetY = this.scroller.currentOffset().yOffset;
    if (offsetY <= 0) {
      this.isGesture = true;
      this.scroller.scrollTo({ xOffset: 0, yOffset: 0 });
    } else {
      this.isGesture = false;
    }
  })
  .layoutWeight(1) // 自适应布局
```
(4) 使用NavDialog弹窗。源码参考[VideoSwiper.ets](src/main/ets/view/VideoSwiper.ets)。
```typescript
// TODO: 知识点：使用NavDialog弹窗
// NavDialogComment组件配置路由，组件使用NavDestination组件作为评论区子页面的根容器（需实现想要跳转弹窗的组件）
@AppRouter({ name: "customdialog/NavDialogComment" })
@Component
export struct NavDialogComment{...
}

// TODO: 知识点：使用NavDialog弹窗
// 配置全局pageMap：../product/entry/src/main/ets/pages/EntryView.ets
pageMap(name: string, param: ESObject) {
  ...
} else if (this.customdialog === name) {
  // customdialog需要设置成dialog
  NavDestination() {
    // 根据模块名，获取WrappedBuilder对象，通过builder接口创建页面
    DynamicsRouter.getBuilder(name).builder(param);
  }
  // 需要背景透明，设置为DIALOG
  .mode(NavDestinationMode.DIALOG)
  ...
}

// 图文页面使用点击评论button时回调：跟手动画及动态路由
@example
// TODO: 知识点：使用NavDialog弹窗
this.hotspotBar(() => {
  animateTo({ duration: Constants.COMMENT_DIALOG_TRANS_DURATION, curve: Curve.Ease }, () => {
    this.ndDialogHeight = this.ndPageHeight * Constants.COMMENT_DIALOG_SCALE;
  })
  DynamicsRouter.pushUri("customdialog/NavDialogComment") // TODO: 新路由没有push方法
  logger.info(TAG, `open dialog`);
})

@example
@Builder
hotspotBar(callback: () => void) {
  ...
  // TODO: 知识点：使用NavDialog弹窗
  .onClick(callback) // 开启navDialog
  ...
}

// TODO: 知识点：使用NavDialog弹窗
// 关联主页面和弹窗页面的尺寸关联，通过@LocalStorageLink装饰器配置的状态变量实现联动，并添加相应的手势
@example
@LocalStorageLink('ndDialogHeight') ndDialogHeight: number = 0;
@LocalStorageLink('ndPageHeight') ndPageHeight: number = 0;
```

### 高性能知识点

1. 本案例在Swiper和List中使用了[LazyForEach](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-rendering-control-lazyforeach-V5)，框架会根据滚动容器可视区域按需创建组件，当组件滑出可视区域外时，框架会进行组件销毁回收以降低内存占用。为了更好的列表滚动体验，减少列表滑动时出现白块，使用了List组件的cachedCount参数用于设置列表项缓存数，只在懒加载LazyForEach中生效。
2. 本案例使用了系统高频回调[onDidScroll](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-container-scrollable-common-V5#ondidscroll12)与[onActionUpdate](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-uigestureevent-V5#onactionupdate)，为提高性能应注意避免在其中使用冗余和耗时的操作。

### 工程结构&模块类型

   ```
   customdialog                               // har类型
   |---common
   |   |---Constants.ets                      // 公共层-常量
   |   |---Logger.ets                         // 公共层-日志
   |---components
   |   |---CustomDialogView.ets               // 组件-自定义弹窗组件
   |   |---Dialog.ets                         // 组件-自定义弹窗封装组件
   |   |---GlobalStateDialog.ets              // 组件-全局状态保留能力弹窗组件
   |   |---LoadContentWindow.ets              // 组件-子窗口
   |   |---NavComment.ets                     // 组件-Navdialog弹窗评论
   |   |---NavDialogComment.ets               // 组件-Navdialog弹窗
   |   |---SubWindowApi.ets                   // 组件-子窗口弹窗封装
   |   |---SubWindowFunction.ets              // 组件-子窗口方法调用
   |---mainpage
   |   |---MainPage.ets                       // 视图层-主页面
   |---model
   |   |---BasicDataSource.ets                // 模型层-懒加载数据源
   |   |---DataModel.ets                      // 数据模型层-视频数据、评论数据源
   |---view
   |   |---CommentView.ets                    // 视图层-短视频评论
   |   |---GraphView.ets                      // 视图层-图文页面
   |   |---RedEnvelopeSubWindow.ets           // 视图层-页面红包图标
   |   |---Side.ets                           // 视图层-短视频侧边栏
   |   |---VideoSwiper.ets                    // 视图层-短视频切换
   ```

### 模块依赖

- [**路由模块**](../../common/routermodule)：供entry模块实现路由导航
- [**动态路由模块**](../../common/routermodule/src/main/ets/router/DynamicsRouter.ets)来实现页面的动态加载
- common模块实现[**资源**](../../common/utils/src/main/resources/base/element)的调用


### 参考资料

- [**loadContentByName**](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/js-apis-window-V5#loadcontentbyname11)
- [**弹窗组件封装**](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/bpta-ui-component-encapsulation-and-reuse-0000001814743802-V5#section12821174710485)
- [**全局状态保留能力弹窗**](../../common/utils/src/main/ets/component/README.md)
- [**PanGesture**](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-basic-gestures-pangesture-V5)
- [**NavDestination**](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-basic-components-navdestination-V5)
- [**Navigation**](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-basic-components-navigation-V5)

# Navigation实现高性能页面跳转

## 问题背景
当前HarmonyOS支持两套路由机制（[Navigation](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-basic-components-navigation-V5)
和[Router](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/js-apis-router-V5)），
两者在用法和性能上有一定差异，此篇文章将详细为开发者比较这两种路由机制的区别以及如何使用Navigation实现高效路由。

## Router
简单实现两个页面的跳转与回退。

前页：
```js
import router from '@ohos.router';
import routerParams from './routerParam'

@Entry
@Component
struct Index {
    @State message: string = '我是page 1';
    @State @Watch('onParamChange') myParam: Object = router.getParams()

    onPageShow(): void {
        this.myParam = router.getParams()
    }
    onParamChange() {
        console.log('param变更：'+JSON.stringify(this.myParam))
    }

    build() {
        RelativeContainer() {
            Button('点我跳转').type(ButtonType.Capsule).onClick(() => {
                router.pushUrl({ url: 'pages/secondPage', params: new routerParams('123', [1, 2, 3]) })
            })
        }
        .height('100%')
            .width('100%')
    }
}
```

后页：
```js
import router from '@ohos.router';
import routerParams from './routerParam'
@Entry
@Component
struct secondPage {
    @State message: string = '我是page 2,前一页传过来的数值是：'+(router.getParams() as routerParams).text;

    build() {
        RelativeContainer() {
            Text(this.message)
            Button('返回上一页').onClick(()=>{
                router.back(1,{text:'从second页回退'})
            })
        }
        .height('100%')
        .width('100%')
    }
}
```
这里我们简单实现了跳转与传参，其他API不在本篇文章中赘述，开发者可查阅开发者文档中[router](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/js-apis-router-V5)的部分。
简洁来说，router虽使用简便，但提供的能力与性能表现上与Navigation有一定差异。


## Navigation
Navigation：路由导航的根视图容器，一般作为页面（@Entry）的根容器去使用，包括单页面（stack）、分栏（split）和自适应（auto）三种显示模式。Navigation组件适用于模块内和跨模块的路由切换，通过组件级路由能力实现更加自然流畅的转场体验，并提供多种标题栏样式来呈现更好的标题和内容联动效果。一次开发，多端部署场景下，Navigation组件能够自动适配窗口显示大小，在窗口较大的场景下自动切换分栏展示效果。

![](figures/navigation-structure.png)

### Navigation路由页面生命周期简介

Navigation由NavDestination组件组成页面路由，在实现过程中NavDestination组件会被封装在一个自定义组件中，从而作为一个页面被路由栈使用。当前支持的生命周期函数：aboutToAppear、onReady、onAppear、
onShow、onHide、onDisappear、aboutToDisappear 、onWillAppear、onWillDisappear

![img.png](images/navigation-life-cycle.png)
![img.png](images/navigation-life-cycle-list.png)

## 简单实现Navigetion跳转
```js
import routerParams from './routerParams'

@Entry
@Component
struct mainPageView {
    @Provide('pageStack') pageStack: NavPathStack = new NavPathStack()

    @Builder
    pageMap(pageName: string) {
        if (pageName === 'pages/secondPage') {
            secondPage()
        } else if (pageName === 'mainPage') {
            mainPageView()
        }
    }

    build() {
        Navigation(this.pageStack) {
            Button('login').onClick(ent => {
                let pathInfo: NavPathInfo = new NavPathInfo('pages/secondPage', new routerParams('123', [1, 2, 3]))
                this.pageStack.pushDestination(pathInfo, true);
            })
        }.navDestination(this.pageMap)
    }
}

interface secondPageParam {
    text: string
}

@Component
export struct secondPage {
    @Consume('pageStack') pageStack: NavPathStack;
    @State pageParam: routerParams | undefined = undefined
    // 页面构建的对象
    private loginParam: secondPageParam = { text: '我是secondPage的參數' };

    @Builder
    NavigationTitle() {
        Column() {
            Text('Navigation跳转demo')
                .fontColor('#182431')
                .fontSize(22)
                .lineHeight(22)
                .fontWeight(700)
            Text('subtitle')
                .fontColor('#182431')
                .fontSize(14)
                .lineHeight(19)
                .opacity(0.4)
                .margin({ top: 2, bottom: 20 })
        }.alignItems(HorizontalAlign.Start)
    }

    build() {
        NavDestination() {
            Text(this.pageParam?.text)
            Button('login').onClick(ent => {
                console.log('我点了第二页的按钮')
                // 将对象返回给起始页
                this.pageStack.pop(this.loginParam, true)
            })
        }
        .title(this.NavigationTitle)
            .onReady(cxt => {
                this.pageParam = cxt.pathInfo.param as routerParams
            })
    }
}


```
在上述demo中我们创建了状态变量共享pageStack，并在其他页面中消费它从而实现全局状态传递。用法上navigation更加便利，不仅如此，Navigation传递参数性能更优，Navigation通过引用传递，Router通过深拷贝完成，尤其是在层级深的数据结构场景下，
Navigation性能表现更为突出。

### 传递参数
构造相同的parma
```js
class innerSixParams {
    inner: string

    constructor(string: string) {
    this.inner = string
}
}

class innerFiveParams {
    inner: string
    myInner: innerSixParams

    constructor(string: string) {
    this.inner = string
    this.myInner = new innerSixParams('135')
}
}

class innerFourParams {
    inner: string
    myInner: innerFiveParams

    constructor(string: string) {
    this.inner = string
    this.myInner = new innerFiveParams('135')
}
}

class innerThreeParams {
    inner: string
    myInner: innerFourParams

    constructor(string: string) {
    this.inner = string
    this.myInner = new innerFourParams('135')
}
}

class innerTwoParams {
    inner: string
    myInner: innerThreeParams

    constructor(string: string) {
    this.inner = string
    this.myInner = new innerThreeParams('135')
}
}

class innerParams {
    array: number[]
    myInner: innerTwoParams

    constructor(tuple: number[]) {
    this.array = tuple
    this.myInner = new innerTwoParams('789')
}
}

export default class routerParams {
    text: string
    data: innerParams

    constructor(str: string, tuple: number[]) {
    this.text = str
    this.data = new innerParams(tuple)
}
}
```
在[动态加载](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/arkts-dynamic-import-V5)场景下对比看nav和router的跳转性能：

Router:
```js
Button('点我跳转').type(ButtonType.Capsule).onClick(() => {
    import('./secondPage').then(()=>{
        router.pushUrl({ url: 'pages/secondPage', params: new routerParams('123', [1, 2, 3]) })
    })
})
```
![img.png](images/router_jump_performance.png)
（实际效果会因版本有差异，仅供参考）

这里可以看到从touchEvent事件到第二页首帧结束的完成时延在6.5ms左右。

Navigation:
```js
Button('点我跳转').onClick(ent => {
    import('./secondPage').then(()=>{
        let pathInfo: NavPathInfo = new NavPathInfo('pages/secondPage',false)
        this.pageStack.pushDestination(pathInfo, true);
    })
})
```
![img.png](images/navigation_jump_performance.png)
（实际效果会因版本有差异，仅供参考）

相同的，在navigation中，从touchEvent事件到第二页首帧结束的完成时延在5.7ms左右。

## 总结

### Navigation vs Router
Navigation作为后续长期演进及推荐的路由选择方案，其与Router比较的优势如下：

#### 易用性层面：

Navigation天然具备标题、内容、回退按钮的功能联动，开发者可以直接使用此能力。Router若要实现此能力，需要自行定义；

Navigation的页面是由组件构成，易于实现共享元素的转场。

#### 功能层面：

Navigation天然支持一多，Router不支持；

Navigation没有路由数量限制，Router限制32个；

Navigation可以获取到路由栈NavPathStack，并对路由栈进行操作；

Navigation可以嵌套在模态对话框中，也就是说可以模态框中定义路由，Router不支持；

Navigation的组件全量由开发者自行控制，开发者可以自定义复杂的动效和属性的设置（背景、模糊等），Router的page对象不对外暴露，开发者无法对page进行处理。

#### 性能层面

Navigation传递参数性能更优，Navigation通过引用传递，Router通过深拷贝完成；

Navigation可以配合动态加载，实现组件动态加载，Router页面使用@Entry进行修饰，当前模块加载时会生成全量页面。
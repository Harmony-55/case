## 完成时延优化
### 图片闪屏优化
### 简介
图片组件一般会先使用占位符，然后异步从网络中下载图片，解码完成后刷新页面。会导致闪屏。
#### 优化方法
生效图片缓存，避免重复的网络请求。
#### 优秀实践
[图片缓存设置](https://gitee.com/openharmony/docs/blob/master/zh-cn/application-dev/reference/apis-arkui/js-apis-system-app.md)

### 合理安排网络请求时机，优化响应时延
#### 简介
从网络请求数据然后刷新页面是新闻类应用实现应用刷新常用方法之一。合理安排网络请求的时机，可以大大优化完成时延。

#### 优化方法
当前很多应用是在新页面的aboutToAppear请求网路数据后刷新页面，可以通过提前到页面切换动画开始时请求，以tab为例可以在onAnimationStart中实现。

#### 优秀实践
```js
// xxx.ets
import { BusinessError } from '@kit.BasicServicesKit'

@Entry
@Component
struct TabsPreloadItems {
  @State currentIndex: number = 1
  private tabsController: TabsController = new TabsController()

  build() {
    Column() {
      Tabs({ index: this.currentIndex, controller: this.tabsController }) {
        TabContent() {
          MyComponent({ color: '#00CB87' })
        }.tabBar(SubTabBarStyle.of('green'))

        TabContent() {
          MyComponent({ color: '#007DFF' })
        }.tabBar(SubTabBarStyle.of('blue'))

        TabContent() {
          MyComponent({ color: '#FFBF00' })
        }.tabBar(SubTabBarStyle.of('yellow'))

        TabContent() {
          MyComponent({ color: '#E67C92' })
        }.tabBar(SubTabBarStyle.of('pink'))
      }
      .width(360)
      .height(296)
      .backgroundColor('#F1F3F5')
      .onChange((index: number) => {
        this.currentIndex = index
      })
      .onAnimationStart((index: number, targetIndex: number, event: TabsAnimationEvent) => {
        /* 动画开始时立即请求页面数据，优化完成时延 */
        request()
      })
    }
  }
}

@Component
struct MyComponent {
  private color: string = ""

  aboutToAppear(): void {
    /* 新页面加载完成后请求页面数据，非最优实现 */
    request()
  }

  build() {
    Column()
      .width('100%')
      .height('100%')
      .backgroundColor(this.color)
  }
}
```


### 常用命令
#### Perf抓取
进程指令数：`hiperf stat -e hw-cpu-cycles,hw-instructions -p %pid% -d 10`
整机指令数：`hiperf stat -e hw-cpu-cycles,hw-instructions -a -d 10`
线程指令数：`hiperf record -e hw-instructions -s dwarf -p %pid% -d 10 -o /data/perf.data`
若提示无法创建文件：`setenforce 0`

#### Trace抓取
trace抓取：`hdc shell "bytrace -t 10 -b 20480 --overwrite --overwrite ohos ability ace app" > trace.ftrace`

label查询：`bytrace --list_categories`
查看网站：`https://www.ui.perfetto.dev/`

#### Arkui
布局开关：`hdc shell param set persist.ace.trace.layout.enable true`
状态变量：`hdc shell param set persist.ace.debug.enable 1`
属性开关：`hdc shell param set persist.ace.trace.build.enable true`

组件树.bat:
```
hdc shell param set persist.ace.debug.enable 1
hdc shell "hidumper -s WindowManagerService -a '-a'"
@set /p windowId=input WindowId:
for /F %%i in ('hdc shell "find /data -name arkui.dump"') do (
    hdc shell "rm %%i"
)
hdc shell "hidumper -s WindowManagerService -a '-w %windowId% -element -c'" > arkui.dump
hdc shell "hidumper -s WindowManagerService -a '-w %windowId% -inspector -c'" > inspector.dump
for /F %%i in ('hdc shell "find /data -name arkui.dump"') do (
    hdc file recv %%i
)
```

#### hiperf火焰图
[火焰图](https://gitee.com/zjucx/developtools_hiperf)
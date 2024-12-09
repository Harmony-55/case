# 小说阅读器案例 

### 介绍

本案例展示小说阅读器左右翻页，字体大小修改，切换主题。

### 效果图预览

![](../../product/entry/src/main/resources/base/media/read_case.gif)

### 使用说明

1.进入后即是小说阅读页面，默认左右翻页模式，点击屏幕中间区域弹出工具条。
2.点击工具条中对应的字体，翻页模式，字体大小修改对应阅读属性。
3.在左右翻页下，点击屏幕左侧1/4区域为上一章，点击屏幕右侧1/4区域为下一章。



### 实现思路：

#### 场景一: 左右翻页并动态计算每页字数

实现原理：
1. 获取屏幕高度，宽度。
2. 计算每行的字数和每一页的行数。
3. 计算每行的字数和每一页的行数。
4. 计算好的数据储存在readList中。
5. readList数据渲染在Swiper中，并使用LazyForEach懒加载。
6. Watch监听'fontSize'，当字体大小改变的时候，执行initReadListBefore方法动态计算出每一页的字数。
7. 添加防抖防止连续点击造成重复渲染。

```typescript
// 初始化左右翻页列表
  initReadList() {
    let wordW: number = this.fontSize
    //一行字数
    let rowNum: number = Math.floor(this.screenWidth / wordW)
    //一页行数
    let colNum: number = Math.floor(this.screenHeight / (this.fontSize * 2))
    // 文本临时数组
    let arr: string[] = this.ReadInfo.content.split("\n")
    // 当前页面的行数
    let pageRow: number = 0
    // 当前计算的页数
    let pageNum: number = 0
    // 当前页面结束index
    let endIndex: number = 0
    // 未分页数据
    let notSetData: string
    arr.forEach((item: string, index: number) => {
      // 最后一项
      if (index + 1 == arr.length) {
        let dataArr = arr.slice(endIndex, arr.length)
        this.readList.addData(pageNum, {
          text: dataArr.join("\n").replace(/^\n/, "")
        })
      }
      let itemRows = Math.ceil(item.length / rowNum);
      if (pageRow + itemRows > colNum) {
        let dataArr: string[] = arr.slice(endIndex, index)
        if (notSetData) {
          dataArr.unshift(notSetData)
          notSetData = ''
        }
        let nextColNum: number = pageRow + itemRows - colNum
        let thisColNum: number = itemRows - nextColNum
        dataArr.push(item.slice(0, thisColNum * rowNum))
        notSetData = item.slice(thisColNum * rowNum)
        this.readList.addData(pageNum, {
          text: dataArr.join("\n").replace(/^\n/, "")
        })
        pageRow = nextColNum
        nextColNum = 0
        endIndex = index + 1
        pageNum++
      } else if (pageRow + itemRows == colNum) {
        let dataArr = arr.slice(endIndex, index + 1)
        if (notSetData) {
          dataArr.unshift(notSetData)
          notSetData = ''
        }
        this.readList.addData(pageNum, {
          text: dataArr.join("\n").replace(/^\n/, "")
        })
        pageRow = 0
        endIndex = index + 1
        pageNum++
      } else {
        pageRow += itemRows
      }
    })
  }

// 字体大小
@Provide('fontSize')@Watch('initReadListBefore') fontSize: number = 20

// 初始化列表前
initReadListBefore(){
   if(this.filpType!==1){
      return
   }
   throttle(()=> {
      this.readList.resetData()
      setTimeout(()=>{
         this.initReadList()
      },10)
   })
}
```
#### 场景二: 主题颜色切换
1. 使用@Provide @Consume 实现组件中响应式传值。
2. 使用枚举定义颜色主题为white,primrose,pistachio,black
3. 使用常量定义各个主体色下的字体颜色，背景颜色，工具条子项颜色，工具条子项选中颜色
4. 改变@Provide监听的ThemeColor变量时候，样式会同步进行改变。
``` typescript
// 主题
export enum ThemeColor {
  white,
  primrose,
  pistachio,
  black
}


// 主题色
export const THEME:IcolorItem[]=[
  {
    fontColor:"#000000",
    backgroundColor:"#f6f6f6",
    ItemBackgroundColor:"#eeeeee",
    ItemBackgroundColorActive:"#ffffff"
  },
  {
    fontColor:"#2f2f2f",
    backgroundColor:"#e9e2cf",
    ItemBackgroundColor:"#dcd5c2",
    ItemBackgroundColorActive:"#eee7d4"
  },
  {
    fontColor:"#2f2f2f",
    backgroundColor:"#e4f0d8",
    ItemBackgroundColor:"#dce8d0",
    ItemBackgroundColorActive:"#e2eed6"
  },
  {
    fontColor:"#cbcbcb",
    backgroundColor:"#0e0e0e",
    ItemBackgroundColor:"#202020",
    ItemBackgroundColorActive:"#606060"
  }
]

// 主题色
@Provide('ThemeColor') ThemeColor: ThemeColor = ThemeColor.white

Text(item.text).fontColor(THEME[this.ThemeColor].fontColor)
Row(){｝.backgroundColor(THEME[this.ThemeColor].backgroundColor)
Row(){｝.backgroundColor(THEME[this.ThemeColor].ItemBackgroundColor)

```

### 高性能知识点
防抖:用于减少短时间内连续触发同一事件时的处理次数。当一个事件被频繁触发时，防抖函数会忽略后续的触发，直到一段时间内没有新的触发发生，再执行一次事件处理器。
在用户频繁点击字体切换时，防止重复渲染
```typescript
/**
 * 节流原理：在一定时间内，只能触发一次
 *
 * @param {Function} func 要执行的回调函数
 * @param {Number} wait 延时的时间
 * @param {Boolean} immediate 是否立即执行
 * @return null
 */
let timer:number;
let flag:boolean
export const throttle = (func: Function, wait = 500, immediate = true) => {
  if (immediate) {
    if (!flag) {
      flag = true
      // 如果是立即执行，则在wait毫秒内开始时执行
      typeof func === 'function' && func()
      timer = setTimeout(() => {
        flag = false
      }, wait)
    }
  } else if (!flag) {
    flag = true
    // 如果是非立即执行，则在wait毫秒内的结束处执行
    timer = setTimeout(() => {
      flag = false
      typeof func === 'function' && func()
    }, wait)
  }
}
```

### 部分工程结构&模块类型说明

```
|-- ets
    |-- FeatureComponent.ets
    |-- api
    |   |-- Book.ets                //模拟api请求
    |   |-- bookData
    |       |-- BookData.ets        //模拟api请求数据
    |-- common
    |   |-- Index.constants.ets     //定义常量
    |-- components
    |   |-- LeftRight.ets           //左右翻页组件
    |   |-- Tool.ets                //工具条
    |   |-- UpDown.ets              //上下翻页组件
    |-- generated
    |   |-- RouterBuilder.ets           
    |-- model
    |   |-- Index.type.ets          //类型定义
    |-- pages
    |   |-- ReadCaseMainPage.ets    //阅读页面
    |-- util                        
        |-- MyDataSource.ets        
        |-- utils.ets              

```

### 模块依赖

本示例依赖[动态路由模块](../../common/routermodule/src/main/ets/router/DynamicsRouter.ets)来实现页面的动态加载。

### 参考资料

[LazyForEach：数据懒加载](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/arkts-rendering-control-lazyforeach-V5)

[Swiper](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-container-swiper-0000001862607461)

[沉浸模式](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/js-apis-window-V5)
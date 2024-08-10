# 基于API12 - V1状态管理器 开发

---

## 🔊 简介

是一个 个性化 的tab栏，用来展示一些好玩的tabs。
<br/>
<br/>
目前抛出俩个组件样式 `nu_tabs_raisedCircle`、`nu_tabs_concaveCircle` 一个凸圆选中和一个凹圆选中

## 🔊 效果图
![效果图](Picture/example.gif)



## 🔊 开放性字段

| 字段                   | 是否必填 | 类型                                                  | 默认值                  | 说明                 |
|----------------------|------|-----------------------------------------------------|----------------------|--------------------|
| selectIndex          | 是    | number                                              | 无                    | 用来控制 tabs 的当前选项。   |
| TabsMenu             | 是    | TabMenusInterface_IRequired[]                       | 无                    | 用来展示 tabs 中的数据菜单集合 |
| TabHeight            | 否    | number                                              | 60                   | 用来控制 tabs 渲染的高度    |
| TabAnimationDuration | 否    | number                                              | 1000 / ms            | 用来控制 tabs 切换动画的时长  |
| TabsBgColor          | 否    | string \| number \| CanvasGradient \| CanvasPattern | Color.White          | 用来控制 tabs 渲染的背景颜色  |
| TabsSelectBgColor    | 否    | Color \| number \| string \| Resource               | rgba(92, 187, 183,1) | 用来控制 tabs 选中球的渲染颜色 |
| TabsFontColor        | 否    | Color \| number \| string \| Resource               | Color.Black          | 用来控制 tabs 菜单字体颜色   |
| TabsSelectFontColor  | 否    | Color \| number \| string \| Resource               | Color.Black;         | 用来控制 tabs 选中时字体的颜色 |

## 🔊 `注意：`

- `nu_tabs_raisedCircle`、`nu_tabs_concaveCircle` 皆无法运行在预览器`Previewer`中目前最低支持模拟器

## 🔊 使用案例：
- 具体示例代码可参考 `example/index.ets`
```ArkTs
@Component
export struct nu_tabs_view {
  @State currentIndex: number = 0
  @State TabsMenu: TabMenusInterface_IRequired[] = [
    {
      text: "首页",
      image: $r("app.media.tab_home"),
      selectImage: $r("app.media.tab_community")
    },
    {
      text: "商城",
      image: $r("app.media.tab_cart"),
      selectImage: $r("app.media.tab_community")
    },
    {
      text: "推荐",
      image: $r("app.media.tab_new"),
      selectImage: $r("app.media.tab_community")
    },
    {
      text: "我的",
      image: $r("app.media.tab_user"),
      selectImage: $r("app.media.tab_community")
    },
  ]

  build() {
      Column() {
        nu_tabs_raisedCircle({
          TabsMenu: this.TabsMenu,
          TabHeight: 60,
          selectIndex: this.currentIndex,
        })
        
        Divider()
          .margin(30)

        nu_tabs_concaveCircle({
          TabsMenu: this.TabsMenu,
          TabHeight: 60,
          selectIndex: this.currentIndex,
        });
      }
      .width('100%')
      .height("100%")
      .justifyContent(FlexAlign.Center)
      .backgroundImage($r("app.media.img"))
      .backgroundImageSize(ImageSize.FILL)
  }
}
```


## 🔊 开源协议

本项目基于 [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0.html) ，请自由地享受和参与开源。


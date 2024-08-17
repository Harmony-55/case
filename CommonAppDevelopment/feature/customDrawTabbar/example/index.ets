import { TabMenusInterfaceIRequired, TabsConcaveCircle, TabsRaisedCircle } from '../Index'

@Entry
@Component
export struct TabsView {
  @State currentIndex: number = 0
  @State TabsMenu: TabMenusInterfaceIRequired[] = [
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
    }
  ]

  build() {
    Column() {
      TabsRaisedCircle({
        tabsMenu: this.TabsMenu,
        tabHeight: 60,
        selectIndex: this.currentIndex,
      })
      Divider()
        .margin(30)
      TabsConcaveCircle({
        tabsMenu: this.TabsMenu,
        tabHeight: 60,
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
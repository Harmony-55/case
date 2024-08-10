import { nu_tabs_concaveCircle } from '../src/main/ets/components/nu_tabs_concaveCircle/nu_tabs_concaveCircle'
import { nu_tabs_raisedCircle } from '../src/main/ets/components/nu_tabs_raisedCircle/nu_tabs_raisedCircle'
import {  TabMenusInterface_IRequired } from '../src/main/ets/Types/TabMenusInterface'

@Entry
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
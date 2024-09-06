import { AppRouter } from '@ohos/dynamicsrouter';
import { TabsConcaveCircle } from '../components/tabsConcaveCircle/TabsConcaveCircle';
import { TabsRaisedCircle } from '../components/tabsRaisedCircle/TabsRaisedCircle';
import { TabMenusInterfaceIRequired } from '../types/TabMenusInterface';

@AppRouter({ name: "customdrawtabbar/CustomDrawTabbar" })
@Component
export struct CustomDrawTabbar {
  @State currentIndex: number = 0;
  @State TabsMenu: TabMenusInterfaceIRequired[] = [
    {
      text: $r("app.string.custom_tab_home"),
      image: $r("app.media.tab_home"),
      selectImage: $r("app.media.tab_community")
    },
    {
      text: $r("app.string.custom_tab_shopping_cart"),
      image: $r("app.media.tab_cart"),
      selectImage: $r("app.media.tab_community")
    },
    {
      text: $r("app.string.custom_tab_news"),
      image: $r("app.media.tab_new"),
      selectImage: $r("app.media.tab_community")
    },
    {
      text: $r("app.string.custom_tab_mine"),
      image: $r("app.media.tab_user"),
      selectImage: $r("app.media.tab_community")
    }
  ];

  build() {
    Column() {
      TabsRaisedCircle({
        tabsMenu: this.TabsMenu,
        selectIndex: this.currentIndex,
      })
      Divider()
        .margin(30)
      TabsConcaveCircle({
        tabsMenu: this.TabsMenu,
        selectIndex: this.currentIndex,
      });
    }
    .width('100%')
    .height("100%")
    .justifyContent(FlexAlign.Center)
    .linearGradient({
      direction: GradientDirection.Left,
      repeating: false,
      colors: [[Color.White, 0.0], [Color.Pink, 1]]
    })
  }
}
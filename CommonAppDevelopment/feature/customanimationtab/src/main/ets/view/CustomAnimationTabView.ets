/*
 * Copyright (c) 2024 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */
import { AnimationAttribute } from '../model/AnimationAttribute';
import { AppRouter } from '@ohos/dynamicsrouter';
import { BaseInterface } from '../model/BaseInterface';
import { baseBuilder } from './BasePage';
import { CustomAnimationTab } from '../utils/CustomAnimationTab';
import { CustomAnimationController } from '../model/CustomAniamtionTabController';
import { CustomAnimationTabConfigure } from './CustomAnimationTabConfigure'
import { dyEffectBuilder } from './DyEffectPage';
import { IndicatorBarAttribute } from '../model/IndicatorBarAttribute';
import { nativeBuilder } from './NativePage';
import { otherBuilder } from './OtherPage';
import { thirdPartyBuilder } from './ThirdPartyPage';
import { TabBarItemInterface } from '../model/TabBarItemInterface';
import { TabBarAttribute } from '../model/TabBarAttribute';
import { TabInfo } from '../model/TabInfo';
import { uiBuilder } from './UIPage';

@Builder
function tabBar($$: TabBarItemInterface) {
  Text($$.title)
    .fontSize($$.curIndex === $$.index ? $r("app.float.custom_animation_tab_list_select_font_size") : $r("app.float.custom_animation_tab_list_unselect_font_size"))
    .fontColor($r("app.color.custom_animation_tab_list_font_color"))
    .fontWeight($$.curIndex === $$.index ? FontWeight.Bold : FontWeight.Medium)
    .textAlign(TextAlign.Center)
    .height("100%")
    .width("100%")
}

@AppRouter({ name: "customanimationtab/CustomAnimationTabView" })
@Component
export struct CustomAnimationTabView {
  // 动效属性
  @State animationAttribute: AnimationAttribute = new AnimationAttribute(CustomAnimationTabConfigure.INDICATOR_WIDTH);
  // tab数据
  tabsInfo: TabInfo[] = [];
  // tabController
  tabController: CustomAnimationController = new CustomAnimationController();
  // indicatorBar
  indicatorBarAttribute: IndicatorBarAttribute = new IndicatorBarAttribute(this.indicatorBar);
  // tabBar
  tabBarAttribute: TabBarAttribute = new TabBarAttribute(CustomAnimationTabConfigure.LIST_ITEM_WIDTH);
  // scroller
  scroller: Scroller = new Scroller();

  aboutToAppear(): void {
    this.indicatorBarAttribute.maxIndicatorBarLeft = CustomAnimationTabConfigure.INDICATOR_MAX_LEFT;
    this.tabsInfo = [
      new TabInfo(CustomAnimationTabConfigure.DEFAULT_BASE_TAB, wrapBuilder(baseBuilder), wrapBuilder(tabBar)),
      new TabInfo(CustomAnimationTabConfigure.DEFAULT_UI_TAB, wrapBuilder(uiBuilder), wrapBuilder(tabBar)),
      new TabInfo(CustomAnimationTabConfigure.DEFAULT_DYEFFECT_TAB, wrapBuilder(dyEffectBuilder), wrapBuilder(tabBar)),
      new TabInfo(CustomAnimationTabConfigure.DEFAULT_THIRTYPARTY_TAB, wrapBuilder(thirdPartyBuilder), wrapBuilder(tabBar)),
      new TabInfo(CustomAnimationTabConfigure.DEFAULT_NATIVE_TAB, wrapBuilder(nativeBuilder), wrapBuilder(tabBar)),
      new TabInfo(CustomAnimationTabConfigure.DEFAULT_OTHER_TAB, wrapBuilder(otherBuilder), wrapBuilder(tabBar))
    ]
  }

  build() {
    Column() {
      this.titleBar();
      this.body();
    }
    .backgroundColor($r("app.color.custom_animation_tab_background_color"))
    .height('100%')
    .width('100%')
  }

  @Builder
  titleBar() {
    Row() {
      Search({})
        .width($r("app.string.custom_animation_tab_search_width"))
        .height($r("app.float.custom_animation_tab_search_height"))
        .backgroundColor($r("app.color.custom_animation_tab_search_background_color"))
    }
    .width("100%")
    .backgroundColor($r("app.color.custom_animation_tab_title_background_color"))
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  body() {
    // 构建自定义动效Tab
    // tabsInfo: tab基本信息
    // indicatorBarAttribute: 背景条属性
    // tabBarAttribute: 页签条属性
    // animationAttribute: 动效属性
    // tabController： 控制器
    CustomAnimationTab({
      tabsInfo: this.tabsInfo,
      indicatorBarAttribute: this.indicatorBarAttribute,
      tabBarAttribute: this.tabBarAttribute,
      animationAttribute: this.animationAttribute,
      tabController: this.tabController,
      scroller: this.scroller
    })
  }


  @Builder
  indicatorBar($$: BaseInterface) {
    Column()
      .height($r("app.float.custom_animation_tab_indicator_height"))
      .width("100%")
      .backgroundColor($r("app.color.custom_animation_tab_indicator_color"))
      .borderRadius($r("app.float.custom_animation_tab_indicator_border_radius"))
  }
}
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

import { TopTabContent } from '../model/DataModel';
import { promptAction } from '@kit.ArkUI';
import { VideoSwiper } from '../view/VideoSwiper';
import { GlobalStateDialogOfModule, GlobalStateDialogManagerOfModule } from '../components/GlobalStateDialog';

/**
 * 功能描述：本示例介绍四种弹窗方式的实现，分别为 1.自定义弹窗封装 2.子窗口方式弹窗 3.全局状态保留能力弹窗 4.NavDestination组件的Dialog模式弹窗（简称NavDialog弹窗）
 *
 * 推荐场景：
 * 1. 自定义弹窗封装的弹窗、子窗口方式弹窗可用于点击后提示、中心弹出小窗口等弹窗
 * 2. 全局状态保留能力弹窗和NavDialog弹窗可用于评论弹窗，其中NavDialog弹窗可实现内容联动转场
 *
 * 核心组件：
 * 1. Dialog 自定义弹窗组件封装组件
 * 2. CustomDialogView 自定义弹窗组件
 * 3. SubWindowApi 子窗口弹窗对象
 * 4. SubWindowFunction 子窗口弹窗函数
 * 5. LoadContentWindow 子窗口命名路由
 * 5. GlobalStateDialogManager 全局状态保留能力弹窗
 * 6. NavDialogComment NavDialog弹窗
 *
 * 实现步骤：
 * 1. 页面UX实现：主页面视图采用List组件组成页签并实现切换，页面内容分别用VideoSwiper和GraphView组件实现，页面侧边栏使用Side组件实现
 * (1) VideoSwiper使用Swiper组件创建一个竖直的可上下滑动的框架，结合LazyForEach使用，懒加载资源，并在Swiper组件中使用Video组件承载视频
 * (2) Side组件实现侧边栏，其中红包功能视图由RedEnvelopeSubWindow实现，评论功能视图由CommentView实现
 * (2) GraphView组件需组合手势动画转场，侧边栏视图在组件内实现，评论功能视图由NavDialogComment实现
 * 2. 弹窗功能实现：自定义弹窗、子窗口、全局状态保留能力弹窗、NavDialog弹窗详见VideoSwiper组件
 */
@Component
export struct DialogMainPageComponent {
  @State currentIndex: number = 1; // 当前tab下标
  scroller: Scroller = new Scroller(); // scroller控制器初始化
  private topTabListData: TopTabContent = new TopTabContent(); // 初始化顶部tab数据

  aboutToAppear(): void {
    // TODO：知识点: 初始化全局状态保留能力弹窗
    GlobalStateDialogManagerOfModule.getGlobalStateDialogNodeControllerOfModule().setUIContext(this.getUIContext());
  }

  build() {
    Stack() {
      Stack({ alignContent: Alignment.Top }) {
        if (this.currentIndex === 1) {
          /**
           * 组件实现以下四种弹窗形式：
           * 1. 提示弹窗，通过自定义弹窗实现，弹窗内容为登录提示（内容可由开发者编写CustomDialogView组件实现）使用时仅需控制显隐即可，使用方式详见VideoSwiper.ets
           * 2. 全屏子窗口，通过子窗口弹窗实现，弹窗内容为红包领取（内容由开发者编写LoadContent组件实现）使用时通过调用SubWindowApi即可，使用方式详见VideoSwiper.ets，
           * 3. 视频评论弹窗，通过全局状态保留能力弹窗实现，弹窗内容为视频评论（内容可由开发者编写CommentView组件实现或新建组件编写UI）使用时通过GlobalStateDialogManager开启弹窗，使用方式详见VideoSwiper.ets
           * 4. 热点评论弹窗，通过NavDialog弹窗实现，弹窗内容为视频评论（内容可由开发者编写NavComment组件实现）使用时通过事件回调时的跟手动画及动态路由开启弹窗，使用方式详见VideoSwiper.ets
           */
          VideoSwiper() // 视频滑动组件
            .height('100%')
        }

        Row() {
          Image($r("app.media.shortvideo_search_icon"))
            .width($r("app.integer.custom_dialog_shortvideo_search_icon_width"))
            .height($r("app.integer.custom_dialog_shortvideo_search_icon_height"))
            .onClick(() => {
              // 调用Toast显示提示：此样式仅为案例演示
              promptAction.showToast({ message: $r("app.string.custom_dialog_shortvideo_demo_toast_tips")});
            })
          List({ scroller: this.scroller }) {
            /*
             *TODO 性能知识点：列表中数据较多且不确定的情况下，使用LazyForEach进行数据循环渲染。
             *当组件滑出可视区域外时，框架会进行组件销毁回收以降低内存占用。
             *文档参考链接：https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V2/arkts-rendering-control-lazyforeach-0000001524417213-V2
             */
            LazyForEach(this.topTabListData, (item: string, index) => {
              ListItem() {
                Column() {
                  Text(item)
                    .fontColor(this.currentIndex === index ? Color.White : $r("app.color.custom_dialog_shortvideo_ont_color"))
                    .fontSize($r("app.integer.custom_dialog_shortvideo_tab_font_size"))
                    .onClick(() => {
                      promptAction.showToast({ message: $r("app.string.custom_dialog_shortvideo_demo_toast_tips")})
                    })
                  Divider()
                    .width(this.currentIndex === index ? $r("app.integer.custom_dialog_shortvideo_tab_divider_width") : $r("app.integer.custom_dialog_shortvideo_tab_divider_width_0"))
                    .strokeWidth(2)
                    .color(this.currentIndex === index ? Color.White : Color.Gray)
                    .margin({
                      top: $r("app.integer.custom_dialog_shortvideo_divider_margin_top")
                    })
                }
                .padding({ top: $r("app.integer.custom_dialog_shortvideo_tab_padding_top") })
                .width('25%')
              }
            }, (item: string, index) => JSON.stringify(item))
          }
          .listDirection(Axis.Horizontal) // 顶部tab列表横向排列
          .height('100%')
          .width('60%')

          Image($r("app.media.shortvideo_add1"))
            .width($r("app.integer.custom_dialog_shortvideo_add_icon_width"))
            .height($r("app.integer.custom_dialog_shortvideo_add_icon_width"))
            .onClick(() => {
              // 调用Toast显示提示：此样式仅为案例演示
              promptAction.showToast({ message: $r("app.string.custom_dialog_shortvideo_demo_toast_tips")})
            })
        }
        .height($r("app.integer.custom_dialog_shortvideo_tab_list_height"))
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.SpaceAround)
      }
      .width('100%')
      .height('100%')

      // TODO：知识点: 初始化全局状态保留能力弹窗后设置位置
      GlobalStateDialogOfModule() // 全局状态保留能力弹窗
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.BottomEnd)
    .expandSafeArea([SafeAreaType.KEYBOARD, SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
  }
}
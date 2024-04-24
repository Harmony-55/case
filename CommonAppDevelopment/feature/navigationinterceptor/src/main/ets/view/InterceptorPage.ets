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

import { DynamicsRouter, RouterInfo } from '@ohos/dynamicsrouter/Index';
import promptAction from '@ohos.promptAction';
import { IconList, IconType, IconList2, IconListType, IconList3, IconListsType } from '../model/DataModel';

const SPACE_DISTANCE = 12; // 子元素的间距

/**
 * Navigation路由拦截：
 * 实现步骤：
 * 1、注册需要拦截的页面+初始化登陆状态（true：已登录过，false：未登录）。
 * 2、在路由模块增加路由拦截器interceptor，定义拦截方法。（此方法定义在har包-routermodule/interceptor中。）
 * 3、在路由模块的动态路由.push()中调用拦截方法，如果未登陆且跳转页面为需要拦截的页面，则跳转到登录页。
 * 4、在登录页点击：一键登录后，登陆成功，登陆状态置为true，且跳转到主页。
 * 5、详情页中点击：注销登录，登录状态置为false，退出登录。
 * Navigation参考文档:https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ts-basic-components-navigation-0000001815927580
 */

@Component
export struct InterceptorPage {
  @StorageLink('login') hasLogin: boolean = true; // 记录登陆状态，true：已登录过。
  scorller: Scroller = new Scroller();

  build() {
    Column() {
      GridRow({ columns: { sm: 4, md: 8, lg: 12 } }) {
        GridCol({ span: { sm: 2, md: 4, lg: 8 }, order: { sm: 1, md: 1, lg: 1 } }) {
          Row({ space: SPACE_DISTANCE }) {
            Image($r("app.media.naviagtion_interceptor_back"))
              .width(30)
              .aspectRatio(1)
              .onClick(() => {
                DynamicsRouter.pop();
              })
          }
          .justifyContent(FlexAlign.Start)
          .padding($r('app.integer.naviagtion_interceptor_back_padding'))
          .width($r('app.string.naviagtion_interceptor_row_width'))
        }

        GridCol({ span: { sm: 2, md: 1, lg: 4 }, order: { sm: 2, md: 2, lg: 3 } }) {
          Row({ space: SPACE_DISTANCE }) {
            Image($r("app.media.naviagtion_interceptor_setting"))
              .width(30)
              .aspectRatio(1)
              .onClick(() => {
                // 点击后显示提示文本框
                promptAction.showToast({
                  message: $r('app.string.naviagtion_interceptor_prompt_text')
                });
              })
          }
          .justifyContent(FlexAlign.End)
          .padding($r('app.integer.naviagtion_interceptor_back_padding'))
          .width($r('app.string.naviagtion_interceptor_row_width'))
        }
      }.width($r('app.string.naviagtion_interceptor_row_width'))

      Image($r("app.media.naviagtion_interceptor_head_image"))
        .width($r('app.integer.naviagtion_interceptor_setting_head_image_width'))
        .height($r('app.integer.naviagtion_interceptor_setting_head_image_width'))
        .borderRadius($r('app.integer.naviagtion_interceptor_setting_my_icon_border_radius'))
        .position({
          x: $r('app.integer.naviagtion_interceptor_head_image_position_x'),
          y: $r('app.integer.naviagtion_interceptor_head_image_position_y')
        })
        .onClick(() => {
          // 点击后显示提示文本框
          promptAction.showToast({
            message: $r('app.string.naviagtion_interceptor_prompt_text')
          });
        })
      Text($r('app.string.naviagtion_interceptor_myself'))
        .fontSize($r('app.integer.naviagtion_interceptor_setting_name_font_size'))
        .fontColor(Color.Black)
        .fontFamily($r('app.string.naviagtion_interceptor_harmony_hei_ti'))
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Start)
        .lineHeight($r('app.integer.naviagtion_interceptor_setting_name_line_height'))
        .position({
          x: $r('app.integer.naviagtion_interceptor_myself_position_x'),
          y: $r('app.integer.naviagtion_interceptor_myself_position_y')
        })
        .margin({ left: $r('app.integer.naviagtion_interceptor_myself_margin_left') })
        .onClick(() => {
          // 点击后显示提示文本框
          promptAction.showToast({
            message: $r('app.string.naviagtion_interceptor_prompt_text')
          });
        })

      Text($r('app.string.naviagtion_interceptor_self_page'))
        .fontSize($r('app.integer.naviagtion_interceptor_self_page_font_size'))
        .fontColor($r('app.color.naviagtion_interceptor_setting_text_color'))
        .fontFamily($r('app.string.naviagtion_interceptor_harmony_hei_ti'))
        .fontWeight(FontWeight.Medium)
        .lineHeight($r('app.integer.naviagtion_interceptor_setting_name_line_height'))
        .position({
          x: $r('app.string.naviagtion_interceptor_text_position_x'),
          y: $r('app.integer.naviagtion_interceptor_text_position_y')
        })
        .margin({ left: $r('app.integer.naviagtion_interceptor_self_page_margin_left') })
        .onClick(() => {
          // 点击后显示提示文本框
          promptAction.showToast({
            message: $r('app.string.naviagtion_interceptor_prompt_text')
          });
        })

      List({ scroller: this.scorller }) {
        ListItem() {
          AppCate3() // 渲染基础数据组件
        }
        .borderRadius(10)
        .margin({ top: $r('app.integer.naviagtion_interceptor_appcast3_margin_top') })

        ListItem() {
          AppCate() // 渲染基础服务组件
        }
        .backgroundColor($r('app.color.naviagtion_interceptor_burble_bgc_color'))
        .borderRadius(10)
        .margin({ bottom: $r('app.integer.naviagtion_interceptor_appcast_margin_bottom') })

        ListItem() {
          GridRow({ columns: { sm: 4, md: 8, lg: 12 } }) {
            GridCol({ span: { sm: 2, md: 4, lg: 8 }, order: { sm: 1, md: 1, lg: 1 } }) {
              Row({ space: SPACE_DISTANCE }) {
                Text($r('app.string.naviagtion_interceptor_new_thing'))
                  .width($r('app.integer.naviagtion_interceptor_text_width'))
                  .fontSize($r('app.integer.naviagtion_interceptor_text_font_size'))
                  .margin({ top: $r('app.integer.naviagtion_interceptor_text_margin_top') })
                  .onClick(() => {
                    // 点击后显示提示文本框
                    promptAction.showToast({
                      message: $r('app.string.naviagtion_interceptor_prompt_text')
                    });
                  })
              }
              .justifyContent(FlexAlign.Start)
              .padding($r('app.integer.naviagtion_interceptor_row_padding'))
              .width($r('app.string.naviagtion_interceptor_row_width'))
            }

            GridCol({ span: { sm: 2, md: 1, lg: 4 }, order: { sm: 2, md: 2, lg: 3 } }) {
              Row({ space: SPACE_DISTANCE }) {
                Button($r('app.string.naviagtion_interceptor_send'), { type: ButtonType.Capsule })
                  .fontSize($r('app.integer.naviagtion_interceptor_btn_font_size'))
                  .fontColor(Color.Red)
                  .width($r('app.integer.naviagtion_interceptor_btn_width'))
                  .height($r('app.integer.naviagtion_interceptor_btn_height'))
                  .border({ width: $r('app.integer.naviagtion_interceptor_btn_border_width'), color: Color.Red })
                  .margin({ left: $r('app.integer.naviagtion_interceptor_btn_margin_left') })
                  .backgroundColor($r('app.color.naviagtion_interceptor_burble_bgc_color'))
                  .onClick(() => {
                    // 点击后显示提示文本框
                    promptAction.showToast({
                      message: $r('app.string.naviagtion_interceptor_prompt_text')
                    });
                  })
              }
              .justifyContent(FlexAlign.End)
              .padding($r('app.integer.naviagtion_interceptor_row_padding'))
              .width($r('app.string.naviagtion_interceptor_row_width'))
            }
          }
        }
        .backgroundColor($r('app.color.naviagtion_interceptor_burble_bgc_color'))
        .borderRadius(10)
        .margin({ bottom: $r('app.integer.naviagtion_interceptor_back_padding') })

        ListItem() {
          AppCate2({ cateName: $r('app.string.naviagtion_interceptor_more_service') })
        }
        .backgroundColor($r('app.color.naviagtion_interceptor_burble_bgc_color'))
        .borderRadius(10)
        .margin({ bottom: $r('app.integer.naviagtion_interceptor_back_padding') })
      }

      Button($r('app.string.naviagtion_interceptor_loginout'))
        .fontColor(Color.White)
        .fontWeight(FontWeight.Normal)
        .borderRadius($r('app.integer.naviagtion_interceptor_border_radius'))
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.naviagtion_interceptor_red'))
        .onClick(() => {
          this.hasLogin = false; // 注销登录，登录状态置为false，退出登录。
          DynamicsRouter.pop();
          promptAction.showToast({ message: $r('app.string.naviagtion_interceptor_logout') });
        })
        .width($r('app.string.naviagtion_interceptor_row_width'))
    }
    .backgroundColor($r('app.color.naviagtion_interceptor_bgc_color'))
    .width($r('app.string.naviagtion_interceptor_layout_100'))
    .height($r('app.string.naviagtion_interceptor_layout_100'))
    .padding({
      left: $r('app.integer.naviagtion_interceptor_setting_padding_left'),
      right: $r('app.integer.naviagtion_interceptor_setting_padding_left')
    })
    .alignItems(HorizontalAlign.Start)
  }
}

// 基础服务的组件
@Component
struct AppCate {
  build() {
    // Column() {
    GridRow({ columns: { sm: 8, md: 8, lg: 8 } }) {
      ForEach(IconList, (item: IconType, index) => {
        GridCol({ span: { sm: 2, md: 2, lg: 2 } }) {
          Column() {
            Image(item.icon)
              .width($r('app.integer.naviagtion_interceptor_cate_img_width'))
              .height($r('app.integer.naviagtion_interceptor_cate_img_width'))

            Text(item.name)
              .fontSize($r('app.integer.naviagtion_interceptor_cate_text_font_size'))
              .margin({ top: $r('app.integer.naviagtion_interceptor_cate_text_margin_top') })
          }
        }
        .margin({
          top: $r('app.integer.naviagtion_interceptor_cate_margin_top'),
          bottom: $r('app.integer.naviagtion_interceptor_cate_margin_top')
        })
        .onClick(() => {
          // 点击后显示提示文本框
          promptAction.showToast({
            message: $r('app.string.naviagtion_interceptor_prompt_text')
          });
        })
      })
    }.padding($r('app.integer.naviagtion_interceptor_cate_padding'))
    // }.padding(8)
  }
}

// 更多服务的组件
@Component
struct AppCate2 {
  private cateName: ResourceStr = ''; // 标题

  build() {
    Column() {
      Text(this.cateName)
        .fontSize(16)
        .width('100%')
        .fontWeight(FontWeight.Bold)
        .margin({ left: 5 })
      GridRow({ columns: { sm: 8, md: 8, lg: 8 } }) {
        ForEach(IconList2, (item: IconListType, index) => {
          GridCol({ span: { sm: 2, md: 2, lg: 2 } }) {
            Column() {
              Image(item.icon)
                .width($r('app.integer.naviagtion_interceptor_cate_img_width'))
                .height($r('app.integer.naviagtion_interceptor_cate_img_width'))

              Text(item.name)
                .fontSize($r('app.integer.naviagtion_interceptor_cate_text_font_size'))
                .margin({ top: $r('app.integer.naviagtion_interceptor_cate_text_margin_top') })
            }
          }
          .margin({ top: $r('app.integer.naviagtion_interceptor_cate_margin_top'), bottom: $r('app.integer.naviagtion_interceptor_cate_margin_top') })
          .onClick(() => {
            // 点击后显示提示文本框
            promptAction.showToast({
              message: $r('app.string.naviagtion_interceptor_prompt_text')
            });
          })
        })
      }
    }.padding($r('app.integer.naviagtion_interceptor_cate_padding'))
  }
}

// 基础数据的组件
@Component
struct AppCate3 {
  build() {
    // Column() {
    GridRow({ columns: { sm: 8, md: 8, lg: 8 } }) {
      /* 性能知识点：当数据量较大时，推荐使用懒加载加载数据。
       * 参考使用数据懒加载文章：
       * https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/arkts-performance-improvement-recommendation.md
       */
      ForEach(IconList3, (item: IconListsType, index) => {
        GridCol({ span: { sm: 2, md: 2, lg: 2 } }) {
          Column() {
            Text(item.num)
              .width($r('app.integer.naviagtion_interceptor_cate_img_width'))
              .height($r('app.integer.naviagtion_interceptor_cate_img_width'))
              .margin({ left: $r('app.integer.naviagtion_interceptor_cate_margin_left') })

            Text(item.name)
              .fontSize($r('app.integer.naviagtion_interceptor_cate_text_font_size'))
              .margin({ top: $r('app.integer.naviagtion_interceptor_cate_text_margin_top') })
          }
        }
        .margin({ top: $r('app.integer.naviagtion_interceptor_cate_margin_top'), bottom: $r('app.integer.naviagtion_interceptor_cate_margin_top') })
        .onClick(() => {
          // 点击后显示提示文本框
          promptAction.showToast({
            message: $r('app.string.naviagtion_interceptor_prompt_text')
          });
        })
      })
    }.padding($r('app.integer.naviagtion_interceptor_cate_padding'))

    // }.padding(8)
  }
}

// 创建WrappedBuilder对象，动态路由跳转时构建页面
@Builder
export function getInterceptorPageView(): void {
  InterceptorPage();
}

// 动态路由第一次加载当前页面时调用，创建WrappedBuilder对象，并注册到路由中
DynamicsRouter.registerRouterPage(RouterInfo.NAVIGATION_INTERCEPTOR, wrapBuilder(getInterceptorPageView));
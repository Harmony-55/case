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

import web_webview from '@ohos.web.webview';
import pasteboard from '@ohos.pasteboard';
import { common, Want } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { logger } from '@ohos/base/Index';
import webview from '@ohos.web.webview';
import { DynamicsRouter, RouterInfo } from '@ohos/dynamicsrouter/Index';

/**
 * 实现思路：
 * 1. 添加Web组件，再加载HTML网页。
 * 2. 通过onContextMenuShow事件，获取当前元素的属性。
 * 3. 创建MenuItem组件，拉起自定义菜单，对当前元素创建动作，执行复制，打开等操作。
 */

const TAG = 'ContextMenu: ';

@Component
export struct WebCustomPressMenu {
  controller: web_webview.WebviewController = new web_webview.WebviewController();
  // web 长按弹窗相应事件
  private result: WebContextMenuResult | undefined = undefined;
  // web 长按弹窗相关弹窗
  private param: WebContextMenuParam | undefined = undefined;
  private context = getContext(this) as common.UIAbilityContext;
  private inputType: ContextMenuInputFieldType = ContextMenuInputFieldType.None;
  // 长按元素的链接
  @State linkUrl: string | undefined = undefined;
  // 是否打开弹窗的标志位
  @State showMenu: boolean = false;

  aboutToAppear() {
    // TODO: 高性能知识点: 提前初始化WebView内核
    webview.WebviewController.initializeWebEngine();
  }

  /**
   * 构建自定义菜单及触发功能接口。
   */
  @Builder
  menuBuilder() {
    //以垂直列表形式显示的菜单。
    Menu() {
      // 如果元素存在图片
      if (this.param?.existsImageContents()) {
        MenuItem({
          content: $r('app.string.copy_image'),
        })
          .width($r('app.string.common_menu_item_width'))
          .height($r('app.string.common_menu_item_height'))
          .onClick(() => {
            this.result?.copyImage();
            this.showMenu = false;
          })
      }
      // 如果元素可剪切
      if (this.param?.getEditStateFlags() === ContextMenuEditStateFlags.CAN_CUT) {
        MenuItem({
          content: $r('app.string.cut'),
        })
          .width($r('app.string.common_menu_item_width'))
          .height($r('app.string.common_menu_item_height'))
          .onClick(() => {
            this.result?.cut();
            this.showMenu = false;
          })
      }
      // 如果元素可拷贝
      if (this.param?.getEditStateFlags() === ContextMenuEditStateFlags.CAN_PASTE) {
        MenuItem({
          content: $r('app.string.copy'),
        })
          .width($r('app.string.common_menu_item_width'))
          .height($r('app.string.common_menu_item_height'))
          .onClick(() => {
            this.result?.copy();
            this.showMenu = false;
          })
      }
      // 如果元素可粘贴
      if (this.param?.getEditStateFlags() === ContextMenuEditStateFlags.CAN_PASTE) {
        MenuItem({
          content: $r('app.string.paste'),
        })
          .width($r('app.string.common_menu_item_width'))
          .height($r('app.string.common_menu_item_height'))
          .onClick(() => {
            this.result?.paste();
            this.showMenu = false;
          })
      }
      // 如果元素可全选
      if (this.param?.getEditStateFlags() === ContextMenuEditStateFlags.CAN_PASTE) {
        MenuItem({
          content: $r('app.string.select_all'),
        })
          .width($r('app.string.common_menu_item_width'))
          .height($r('app.string.common_menu_item_height'))
          .onClick(() => {
            this.result?.selectAll();
            this.showMenu = false;
          })
      }
      // 如果元素为链接
      if (this.linkUrl) {
        // 浏览器打开链接
        MenuItem({
          content: $r('app.string.open_link'),
        })
          .width($r('app.string.long_menu_item_width'))
          .height($r('app.string.common_menu_item_height'))
          .onClick(() => {
            let wantInfo: Want = {
              action: 'ohos.want.action.viewData',
              entities: ['entity.system.browsable'],
              uri: this.linkUrl
            };
            this.context.startAbility(wantInfo).then(() => {
              logger.info(TAG, 'startAbility succeed');
            }).catch((err: BusinessError) => {
              logger.error(TAG, `startAbility failed, code is ${err.code}, message is ${err.message}`);
              return;
            });
            this.showMenu = false;
          })
        // 复制链接
        MenuItem({
          content: $r('app.string.copy_link'),
        })
          .width($r('app.string.common_menu_item_width'))
          .height($r('app.string.common_menu_item_height'))
          .onClick(() => {
            let pasteData = pasteboard.createData('text/plain', this.linkUrl);
            pasteboard.getSystemPasteboard().setData(pasteData, (error) => {
              if (error) {
                logger.error(TAG, 'Failed to set PasteData. Cause: ' + error.message);
                return;
              }
              logger.info(TAG, 'Succeeded in setting PasteData.');
            });
            this.showMenu = false;
          })
      }
      // 判断是否输入框
      if (this.inputType !== ContextMenuInputFieldType.None) {
        MenuItem({
          content: $r('app.string.input_field'),
        })
          .width($r('app.string.long_menu_item_width'))
          .height($r('app.string.common_menu_item_height'))
          .onClick(() => {
            this.showMenu = false;
          })
      }
    }
  }

  build() {
    Column() {
      Web({ src: $rawfile('index.html'), controller: this.controller })
        // TODO: 知识点: 长按或者鼠标右键触发该事件，当前只对图片、链接有效。
        .onContextMenuShow((event) => {
          if (event) {
            this.result = event.result;
            this.param = event.param;
            logger.debug(TAG, "x coord = " + event.param.x());
            logger.debug(TAG, "y coord = " + event.param.y());
            logger.info(TAG, "link url = " + event.param.getLinkUrl());
            this.linkUrl = event.param.getLinkUrl();
            this.inputType = this.param.getInputFieldType();
          }
          this.showMenu = true;
          return true;
        })
        // TODO: 知识点: 通过bindPopup绑定自定义的弹窗。
        .bindPopup(this.showMenu,
          {
            builder: this.menuBuilder(),
            enableArrow: false,
            placement: Placement.LeftTop,
            mask: false,
            onStateChange: (e) => {
              if (!e.isVisible) {
                this.showMenu = false;
                this.result!.closeContextMenu();
              }
            }
          })
    }
    .width($r('app.string.full_size'))
    .height($r('app.string.full_size'))
  }
}

// 创建WrappedBuilder对象，动态路由跳转时构建页面
@Builder
export function getEventPropagation(): void {
  WebCustomPressMenu();
}

// 动态路由第一次加载当前页面时调用，创建WrappedBuilder对象，并注册到路由中
DynamicsRouter.registerRouterPage(RouterInfo.WEB_CUSTOM_MENU,wrapBuilder(getEventPropagation));
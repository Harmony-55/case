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
import { AppRouter, DynamicsRouter } from '@ohos/dynamicsrouter/Index';
import { CONFIGURATION, STRINGCONFIGURATION } from '../../common/Constants';
import { BottomView } from '../../view/BottomView';
import { CoverFlipPage } from '../../view/CoverFlipPage';
import { emitter } from '@kit.BasicServicesKit';
import { LeftRightPlipPage } from '../../view/LeftRightFlipPage';
import { UpDownFlipPage } from '../../view/UpDownFlipPage';
import { common } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';

/**
 * 创建一个Stack组件，上下菜单通过zIndex在阅读页面之上。
 * 通过底部点击的按钮名来确定翻页方式，创建翻页组件。
 */
@AppRouter({ name: "pageflip/PageFlip" })
@Component
export struct PageFlip {
  @State isMenuViewVisible: boolean = false; // 用来判断上下菜单视图是否显示。
  @State buttonClickedName: string = '左右翻页'; // 点击按钮的名称。
  @State filledName: string = '';
  @State isVisible: boolean = false; // 用来判断翻页方式视图是否显示。
  @State isCommentVisible: boolean = false; // 用来判断评论视图是否显示。
  @State currentPageNum: number = 1; // 书籍在第几页。
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  setSystemBarHidden() {
    window.getLastWindow(this.context).then((data: window.Window) => {
      let windowClass = data;
      // 设置沉浸式全屏
      windowClass.setWindowLayoutFullScreen(true)
        .then(() => {
          // 设置导航栏，状态栏不可见
          windowClass.setWindowSystemBarEnable([]);
          this.registerEmitter(windowClass);
        })
    });
  }

  /*
   * 添加事件订阅
   */
  registerEmitter(windowClass: window.Window) {
    // 定义返回主页时发送的事件id
    let innerEvent: emitter.InnerEvent = { eventId: 2 };
    emitter.on(innerEvent, (data: emitter.EventData) => {
      // 收到返回事件，显示状态栏和导航栏，退出全屏模式，再返回主页
      if (data?.data?.backPressed) {
        windowClass.setWindowSystemBarEnable(['status', 'navigation'])
          .then(() => {
            windowClass.setWindowLayoutFullScreen(false);
            DynamicsRouter.popAppRouter();
          });
      }
    })
  }

  /*
   * 取消事件订阅
   */
  deleteEmitter() {
    emitter.off(1);
  }

  aboutToAppear(): void {
    this.setSystemBarHidden();
  }

  aboutToDisappear(): void {
    this.deleteEmitter();
  }

  build() {
    Stack() {
      if (this.buttonClickedName === STRINGCONFIGURATION.LEFTRIGHTFLIPPAGENAME) {
        LeftRightPlipPage({
          isMenuViewVisible: this.isMenuViewVisible,
          isCommentVisible: this.isCommentVisible,
          currentPageNum: this.currentPageNum
        });
      } else if (this.buttonClickedName === STRINGCONFIGURATION.UPDOWNFLIPPAGENAME) {
        UpDownFlipPage({
          isMenuViewVisible: this.isMenuViewVisible,
          isCommentVisible: this.isCommentVisible,
          currentPageNum: this.currentPageNum
        });
      } else {
        CoverFlipPage({
          isMenuViewVisible: this.isMenuViewVisible,
          isCommentVisible: this.isCommentVisible,
          currentPageNum: this.currentPageNum
        });
      }
      Column() {
        BottomView({
          isMenuViewVisible: this.isMenuViewVisible,
          buttonClickedName: this.buttonClickedName,
          filledName: this.filledName,
          isVisible: this.isVisible,
          isCommentVisible: this.isCommentVisible,
        })
          .zIndex(CONFIGURATION.FLIPPAGEZINDEX)
      }
      .height($r('app.string.pageflip_full_size'))
      .justifyContent(FlexAlign.End)
      .onClick(() => {
        /**
         * 弹出上下菜单视图时，由于Column中间无组件，
         * 点击事件会被下一层的LeftRightPlipPage或UpDownFlipPage或CoverFlipPage的点击事件取代。
         */
        this.isMenuViewVisible = false;
        this.filledName = '';
        this.isVisible = false;
      })
    }
  }
}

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
import { CommentDialog } from '../viewmodel/CommentDialog';
import { ShopBar } from '../viewmodel/ShopBar';
import Consts from '../common/Constants';
import { logger } from '@ohos/base/Index';

/**
 * 实现思路：
 * 1. 常见商品内容Navigation主页面。
 * 2. 添加评论区NavDestination的Dialog类型页面，并添加进页面路由栈中。
 * 3. 关联主页面和弹窗页面的尺寸关联，并添加相应的手势。
 */

const TAG: string = Consts.MAIN_PAGE_TAG;

@Component
export struct NavDestinationDialog {
  @Provide('NdPageStacks') ndPageStacks: NavPathStack = new NavPathStack(); // nd为案例缩写，避免与其他案例冲突
  @State dialogHeight: number = 0;
  @State pageHeight: number = 0;
  @StorageProp('screenHeight') screenHeight: number = 0;
  @StorageProp('statusHeight') statusHeight: number = 0;
  @StorageProp('bottomHeight') bottomHeight: number = 0;

  aboutToAppear() {
    // 计算窗口高度
    this.pageHeight = px2vp(this.screenHeight - this.statusHeight - this.bottomHeight);
    logger.debug(TAG, `window's height: ${this.pageHeight}vp`);
  }

  build() {
    Navigation(this.ndPageStacks) {
      this.goodsItem()
    }
    .navDestination(this.pageMap)
    .hideTitleBar(true)
  }

  @Builder pageMap(name: string) {
    if (name === Consts.DIALOG_PAGE_NAME) {
      CommentDialog({ windowHeight: this.pageHeight , dialogHeight: this.dialogHeight });
    }
  }

  @Builder goodsItem() {
    Column() {
      Image($rawfile('ad.png'))
        .width($r('app.string.navdialog_full_size'))
        .height($r('app.string.navdialog_comment_ad_image_height'))
        .objectFit(ImageFit.Contain)

      // 底部栏
      ShopBar({
        commentClick: () => {
          animateTo({ duration: Consts.COMMENT_DIALOG_TRANS_DURATION, curve: Curve.Ease }, () => {
            this.dialogHeight = this.pageHeight * Consts.COMMENT_DIALOG_SCALE;
          })

          this.ndPageStacks.pushPath({ name: Consts.DIALOG_PAGE_NAME });
          logger.info(TAG, `open dialog`);
        }
      })

    }
    .width($r('app.string.navdialog_full_size'))
    .height(this.pageHeight - this.dialogHeight)
    .backgroundColor(Color.Gray)
    .justifyContent(FlexAlign.SpaceBetween)
  }
}

// 创建WrappedBuilder对象，动态路由跳转时构建页面
@Builder
export function getEventPropagation(): void {
  NavDestinationDialog();
}

// 动态路由第一次加载当前页面时调用，创建WrappedBuilder对象，并注册到路由中
DynamicsRouter.registerRouterPage(RouterInfo.NAVDESTINATION_DIALOG,wrapBuilder(getEventPropagation));

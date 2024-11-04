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
import { CommonConstants } from '../common/CommonConstants';

/**
 * 自定义页签条属性
 *
 */
export class TabBarAttribute {
  // 页签宽度
  private innerBarItemWidth: Length;
  // 页签条边缘滑动效果
  private innerBarEdgeEffect: EdgeEffect = EdgeEffect.Spring;
  // 页签条高度
  private innerBarHeight: Length = CommonConstants.DEFAULT_BAR_HEIGHT;
  // 是否可以滚动页签条(等分所有页签宽度，值为false则barItemWidth失效)
  private innerScrollable: boolean = true;
  // 页签条位置
  private innerBarVertical: BarPosition = BarPosition.Start;
  // 页签条背景颜色
  private innerBarBackgroundColor: ResourceColor = Color.Transparent;

  constructor(barItemWidth: Length = CommonConstants.DEFAULT_LIST_ITEM_WIDTH, barHeight: Length = CommonConstants.DEFAULT_BAR_HEIGHT,
    scrollable: boolean = true, barEdgeEffect: EdgeEffect = EdgeEffect.Spring, barVertical: BarPosition = BarPosition.Start,
    barBackgroundColor: ResourceColor = Color.Transparent) {
    this.innerBarItemWidth = barItemWidth;
    this.innerBarHeight = barHeight;
    this.innerScrollable = scrollable;
    this.innerBarEdgeEffect = barEdgeEffect;
    this.innerBarVertical = barVertical;
    this.innerBarBackgroundColor = barBackgroundColor;
  }

  get barItemWidth(): Length {
    return this.innerBarItemWidth;
  }

  get barHeight(): Length {
    return this.innerBarHeight;
  }

  get scrollable(): boolean {
    return this.innerScrollable;
  }

  get barEdgeEffect(): EdgeEffect {
    return this.innerBarEdgeEffect;
  }

  get barVertical(): BarPosition {
    return this.innerBarVertical;
  }

  get barBackgroundColor(): ResourceColor {
    return this.innerBarBackgroundColor;
  }
}
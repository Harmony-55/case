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
import { BaseInterface } from './BaseInterface';
import { CommonConstants } from '../common/CommonConstants';

/**
 * 自定义背景条属性
 *
 * @since 1.0
 */
export class IndicatorBarAttribute {
  // background模式背景条
  static readonly BACKGROUNDBAR: IndicatorBarAttribute = new IndicatorBarAttribute(backgroundBar, -1, VerticalAlign.Center);
  // thinstrip模式背景条
  static readonly THINSTRIP: IndicatorBarAttribute = new IndicatorBarAttribute(thinStrip, -1, VerticalAlign.Bottom);

  // 自定义背景条
  private innerIndicatorBar: (index: BaseInterface) => void;
  // 背景条最大偏移(<0: 无上限, >=0: innerMaxIndicatorBarLeft)
  private innerMaxIndicatorBarLeft: number;
  // 背景条垂直布局
  private innerBarAlign: VerticalAlign;

  constructor(indicatorBar: (index: BaseInterface) => void, maxIndicatorBarLeft: number = -1, barAlign: VerticalAlign = VerticalAlign.Center) {
    this.innerIndicatorBar = indicatorBar;
    this.innerBarAlign = barAlign;
    this.innerMaxIndicatorBarLeft = maxIndicatorBarLeft;
  }

  get indicatorBar(): (index: BaseInterface) => void {
    return this.innerIndicatorBar;
  }

  set maxIndicatorBarLeft(left: number) {
    this.innerMaxIndicatorBarLeft = left;
  }

  get maxIndicatorBarLeft(): number {
    return this.innerMaxIndicatorBarLeft;
  }

  get barAlign(): VerticalAlign {
    return this.innerBarAlign;
  }
}

@Builder
function backgroundBar() {
  Column()
    .height(CommonConstants.BACKGROUND_INDICATOR_HEIGHT)
    .width(CommonConstants.FULL_PERCENT)
    .backgroundColor(CommonConstants.BACKGROUND_INDICATOR_COLOR)
    .borderRadius(CommonConstants.BACKGROUND_INDICATOR_BORDER_RADIUS)
}

@Builder
function thinStrip() {
  Column()
    .height(CommonConstants.THINSTRIP_INDICATOR_HEIGHT)
    .width(CommonConstants.FORTY_PERCENT)
    .backgroundColor(CommonConstants.THINSTRIP_INDICATOR_COLOR)
    .borderRadius(CommonConstants.THINSTRIP_INDICATOR_BORDER_RADIUS)
}
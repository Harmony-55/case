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

/**
 * 动效属性，提供了必需的动效属性，后续添加属性可通过继承该类实现
 *
 * @since 1.0
 */
export class AnimationAttribute {
  // 背景条位置(无需设置)
  public left: number;
  // 背景条宽度(-1: 背景条宽度等于页签宽度, >=0: indicatorBarWidth)
  public indicatorBarWidth: number;

  /**
   * 构造器
   * @param indicatorBarWidth - 背景条宽度
   */
  constructor(indicatorBarWidth: number) {
    this.left = 0;
    this.indicatorBarWidth = indicatorBarWidth;
  }
}
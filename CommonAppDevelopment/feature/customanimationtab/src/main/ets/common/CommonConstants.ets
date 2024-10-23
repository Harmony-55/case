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
 * 内置默认属性值
 *
 * @since 1.0
 */
export class CommonConstants {
  // 默认背景条伸缩比例
  static readonly DEFAULT_INDICATOR_EXPAND = 1.5;
  // 默认动画时长
  static readonly DEFAULT_ANIMATION_DURATION = 240;
  // 默认页签项宽度(单位: px)
  static readonly DEFAULT_LIST_ITEM_WIDTH = 70;
  // 默认页签条到达边界后继续移动的偏移相对于手滑偏移的比例
  static readonly DEFAULT_LIST_RELATIVE_RATIO = 0.25;
  // 页签条放手回弹时间
  static readonly DEFAULT_TAB_SPRING_DURATION = 180;
  // 页签条高度
  static readonly DEFAULT_BAR_HEIGHT = 40;
  // 100%
  static readonly FULL_PERCENT = "100%";
  // 40%
  static readonly FORTY_PERCENT = "40%";
  // 默认页签内容选中字体大小
  static readonly DEFAULT_TAB_BAR_SELECT_FONT_SIZE = 14;
  // 默认页签内容未选中字体大小
  static readonly DEFAULT_TAB_BAR_UNSELECT_FONT_SIZE = 13;
  // 默认页签内容字体颜色
  static readonly DEFAULT_TAB_BAR_font_color = "0x000000";
  // Background模式的背景条颜色
  static readonly BACKGROUND_INDICATOR_COLOR = 0xC0C0C0;
  // Background模式的背景条高度
  static readonly BACKGROUND_INDICATOR_HEIGHT = "80%";
  // Background模式的背景条边框圆角
  static readonly BACKGROUND_INDICATOR_BORDER_RADIUS = "40%";
  // Background模式的背景条对齐模式
  static readonly BACKGROUND_INDICATOR_ALIGN = VerticalAlign.Center;
  // thinStrip模式的背景条颜色
  static readonly THINSTRIP_INDICATOR_COLOR = 0xFF4500;
  // Background模式的背景条高度
  static readonly THINSTRIP_INDICATOR_HEIGHT = 3;
  // Background模式的背景条的边框圆角
  static readonly THINSTRIP_INDICATOR_BORDER_RADIUS = "40%";
  // Background模式的背景条对齐模式
  static readonly THINSTRIP_INDICATOR_ALIGN = VerticalAlign.Bottom;
}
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

export class CommonConstants {
  // water flow cached count.
  public static readonly WATER_FLOW_CACHED_COUNT: number = 5;
  // number default value: 0
  public static readonly NUMBER_DEFAULT_VALUE: number = 0;
  // toast show time
  public static readonly ANIMATION_DURATION_TIME: number = 300;
  // space
  public static readonly SPACE_HEIGHT: number = 8;
  // font weight
  public static readonly TEXT_FONT_WEIGHT_LARGE: number = 600;
  public static readonly TEXT_FONT_WEIGHT_MIDDLE: number = 500;
  public static readonly TEXT_FONT_WEIGHT_NORMAL: number = 400;
  // font size
  public static readonly TEXT_FONT_NORMAL: number = 14;
  public static readonly TEXT_FONT_MEDIUM: number = 12;
  public static readonly TEXT_FONT_SMALL: number = 10;
  // text max lines
  public static readonly TEXT_MAX_LINES: number = 2;
  // phone critical value
  public static readonly CRITICAL_VALUE: number = 500;
  // water flow two columns
  public static readonly WATER_FLOW_TWO_COLUMNS: number = 2;
  // layout weight
  public static readonly LAYOUT_WEIGHT: number = 1;
  // border radius
  public static readonly BORDER_RADIUS_MORE: number = 8;
  public static readonly BORDER_RADIUS_NORMAL: number = 4;
}

// 瀑布流子项类别
export class ItemTypeConstants {
  static readonly TYPE_UNIVERSAL: string = 'universal';
  static readonly TYPE_RAIDERS: string = 'raiders';
  static readonly TYPE_TRAVEL_IMAGE: string = 'travelImage';
  static readonly TYPE_TRAVEL_VIDEO: string = 'travelVideo';
  static readonly TYPE_SCENE: string = 'scene';
  static readonly TYPE_HOTEL: string = 'hotel';
  static readonly TYPE_RENT: string = 'rent';
}
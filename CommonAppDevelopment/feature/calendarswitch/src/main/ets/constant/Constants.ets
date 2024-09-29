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
 * 常量类
 */
export default class Constants {
  // 月份
  public static readonly MONTHS: string[] =
    ["1月", "2月", "3月", "4月", "5月", "6月", "7月", "8月", "9月", "10月", "11月", "12月"];
  // 星期
  public static readonly WEEKS: string[] = ["日", "一", "二", "三", "四", "五", "六"];
  // 农历月份的中文表示
  public static readonly CHINESE_MONTH: string[] =
    ['正', '二', '三', '四', '五', '六', '七', '八', '九', '十', '十一', '腊'];
  // 农历日期的中文表示
  public static readonly CHINESE_DAY: string[] =
    ['初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
      '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
      '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十'];
  // 一天的总毫秒数。1000 * 60 * 60 * 24
  public static readonly TOTAL_MILLISECONDS_IN_DAY: number = 86400000;
  // 一周的天数
  public static readonly DAYS_IN_WEEK: number = 7;
  // 公历字体大小
  public static readonly DAY_FONT_SIZE: number = 16;
  // 农历字体大小
  public static readonly LUNAR_DAY_FONT_SIZE: number = 10;
  // 字体倍数
  public static readonly FONT_MULTIPLIER: number = 1;
  // 选中日期边框宽度
  public static readonly SELECT_DATE_BORDER_WIDTH: number = 1;
  // 默认值
  public static readonly DEFAULT: number = 0;
}
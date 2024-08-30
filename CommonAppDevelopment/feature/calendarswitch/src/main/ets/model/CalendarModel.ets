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
 * 颜色配置。这里只用于简单展示，可自行新增配置
 */
export interface ColorType {
  backgroundColor?: Color | number | string | Resource; // 日历背景色
  monthDayColor?: Color | number | string | Resource; // 本月公历日期颜色
  noMonthDayColor?: Color | number | string | Resource; // 非本月公历日期颜色
  lunarColor?: Color | number | string | Resource; // 农历的文字颜色
}

/**
 * 日历配置
 */
export interface CalendarStyle {
  textScaling?: number; // 公历农历文字缩放比例
}

/**
 * 日历类型。0月视图,1周视图
 */
export interface CalendarType {
  calendarStateType?: number // 日历类型枚举
}

/**
 * 切换月份枚举
 */
export enum CalendarStateType {
  MONTH, // 月视图
  WEEK, // 周视图
}

/**
 * 一天的信息。包含农历
 */
export interface Day {
  dayNum: number, // 日期
  lunarDay: string, // 农历中文日期
  dayInfo: DayInfo // 一天的年月日信息
}

/**
 * 日期信息。用于选择日期回调
 */
export interface CalendarData {
  year: number,
  month: number,
  date: number,
}

/**
 * 一天的信息。包含月视图周信息
 */
@Observed
export class DayInfo {
  year: number;
  month: number;
  date: number;
  week: number; // 月视图上点击上个月日期进行月份切换时需要用到

  constructor(year: number, month: number, date: number, week: number) {
    this.year = year;
    this.month = month;
    this.date = date;
    this.week = week;
  }
}

/**
 * 年月信息
 */
@Observed
export class YearMonthInfo {
  year: number;
  month: number;

  constructor(year: number, month: number) {
    this.year = year;
    this.month = month;
  }
}
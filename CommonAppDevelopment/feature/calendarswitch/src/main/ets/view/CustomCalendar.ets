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

import {
  CalendarData,
  CalendarStateType,
  CalendarStyle,
  CalendarType,
  ColorType,
  Day,
  DayInfo,
  YearMonthInfo
} from '../model/CalendarModel';
import Constants from '../constant/Constants'; // 常量类
import { TimeUtils } from '../utils/TimeUtils'; // 日期计算工具类

@Component
export struct CustomCalendar {
  @State monthDays: Day[][] = []; // 月视图日期数据
  @State @Watch("updateWeekDays") weekDays: Day[][] = []; // 周视图日期数据
  @Link @Watch("updateWeekData") weekNum: number; // 需要使用@Link。@Prop无法触发updateWeekData监听
  @ObjectLink @Watch("updateMonthViewData") yearMonthInfo: YearMonthInfo; // 月视图年月信息
  @ObjectLink currentSelectDay: DayInfo;
  @State today: number = new Date().getDate();
  @State todayMoth: number = new Date().getMonth() + 1;
  @State todayYear: number = new Date().getFullYear();
  @State calendarState: CalendarStateType = CalendarStateType.MONTH; // 日历的状态。0：月视图；1：周视图；
  CalendarType: CalendarType = {}; // 日历配置
  ColorType: ColorType = {}; // 颜色相关的配置
  CalendarStyle: CalendarStyle = {}; // 日历样式配置
  // 选择日期回调
  onCalendarClick: (item: CalendarData) => void = () => {
  };
  // 周视图数据切换回调，返回一周中第一天的数据
  onWeekSwitch: (item: CalendarData) => void = () => {
  };

  /**
   * 周视图切换时，将第一天（周日）日期数据传出去
   */
  updateWeekDays() {
    if (this.weekDays && this.weekDays[0][0].dayInfo) {
      this.onWeekSwitch({
        date: this.weekDays[0][0].dayInfo.date,
        month: this.weekDays[0][0].dayInfo.month,
        year: this.weekDays[0][0].dayInfo.year
      })
    }
  }

  /**
   * weekNum变化时，更新周数据
   */
  updateWeekData() {
    this.getWeekViewData();
  }

  /**
   * 切换月份时，更新月视图数据
   */
  updateMonthViewData() {
    if (this.yearMonthInfo.month === -1) {
      return;
    }
    // 获取月视图月份数据，更新月视图日期选中状态
    this.getMonthViewData();
  }

  /**
   * 获取月视图月份数据
   */
  getMonthViewData() {
    this.monthDays = [...TimeUtils.byMonthDayForYear(this.yearMonthInfo.year, this.yearMonthInfo.month)];
  }

  /**
   * 获取周视图月份数据
   */
  getWeekViewData() {
    this.weekDays = [...TimeUtils.getWeekDays(this.weekNum)];
  }

  /**
   * 月视图切换月份
   * @param is true为下月，false为上一月
   */
  nextMouth(is: boolean) {
    if (is) {
      this.yearMonthInfo.year =
        (this.yearMonthInfo.month + 1 > 12) ? this.yearMonthInfo.year + 1 : this.yearMonthInfo.year;
      this.yearMonthInfo.month = (this.yearMonthInfo.month + 1 > 12) ? 1 : this.yearMonthInfo.month + 1;
    } else {
      this.yearMonthInfo.year =
        (this.yearMonthInfo.month - 1 < 1) ? this.yearMonthInfo.year - 1 : this.yearMonthInfo.year;
      this.yearMonthInfo.month = (this.yearMonthInfo.month - 1 < 1) ? 12 : this.yearMonthInfo.month - 1;
    }
  }

  /**
   * 获取公历日期字体颜色
   * @param day
   * @returns
   */
  getColor(day: Day): Color | number | string | Resource {
    const IS_SELECT_DAY: boolean =
      this.currentSelectDay.year === day.dayInfo.year && this.currentSelectDay.month === day.dayInfo.month &&
        this.currentSelectDay.date === day.dayInfo.date;
    const IS_TODAY: boolean = day.dayInfo.year === this.todayYear && day.dayInfo.month === this.todayMoth &&
      day.dayInfo.date === this.today;
    const IS_CURRENT_MONTH: boolean = (this.yearMonthInfo.month === day.dayInfo.month);
    if (!IS_CURRENT_MONTH && (this.calendarState === CalendarStateType.MONTH)) {
      return this.ColorType.noMonthDayColor ? this.ColorType.noMonthDayColor : Color.Gray;
    } else if (IS_SELECT_DAY && IS_TODAY) {
      return Color.White;
    } else if (!IS_SELECT_DAY && IS_TODAY) {
      return Color.Red;
    } else {
      return this.ColorType.monthDayColor ? this.ColorType.monthDayColor : Color.Black;
    }
  }

  /**
   * 获取日期农历字体颜色
   * @param day
   * @returns
   */
  getLunarDayColor(day: Day): Color | number | string | Resource {
    const IS_SELECT_DAY: boolean =
      this.currentSelectDay.year === day.dayInfo.year && this.currentSelectDay.month === day.dayInfo.month &&
        this.currentSelectDay.date === day.dayInfo.date;
    const IS_TODAY: boolean = day.dayInfo.year === this.todayYear && day.dayInfo.month === this.todayMoth &&
      day.dayInfo.date === this.today;
    if (IS_SELECT_DAY && IS_TODAY) {
      return Color.White;
    } else if (!IS_SELECT_DAY && IS_TODAY) {
      return Color.Red;
    } else {
      return this.ColorType.lunarColor ? this.ColorType.lunarColor : Color.Gray;
    }
  }

  /**
   * 获取日期背景色
   * @param day
   * @returns
   */
  getBackgroundColor(day: Day): Color | number | string | Resource {
    const IS_SELECT_DAY: boolean =
      this.currentSelectDay.year === day.dayInfo.year && this.currentSelectDay.month === day.dayInfo.month &&
        this.currentSelectDay.date === day.dayInfo.date;
    const IS_TODAY: boolean = day.dayInfo.year === this.todayYear && day.dayInfo.month === this.todayMoth &&
      day.dayInfo.date === this.today;
    if (IS_TODAY && IS_SELECT_DAY) {
      return Color.Red;
    } else {
      return Color.Transparent;
    }
  }

  /**
   * 获取日期选中框宽度
   * @param day
   * @returns
   */
  getBorderWidth(day: Day): number {
    const IS_SELECT_DAY: boolean =
      this.currentSelectDay.year === day.dayInfo.year && this.currentSelectDay.month === day.dayInfo.month &&
        this.currentSelectDay.date === day.dayInfo.date;
    const IS_TODAY: boolean = day.dayInfo.year === this.todayYear && day.dayInfo.month === this.todayMoth &&
      day.dayInfo.date === this.today;
    if (!IS_TODAY && IS_SELECT_DAY) {
      return Constants.SELECT_DATE_BORDER_WIDTH;
    } else {
      return Constants.DEFAULT;
    }
  }

  aboutToAppear(): void {
    this.calendarState =
      this.CalendarType.calendarStateType === undefined ? CalendarStateType.MONTH : this.CalendarType.calendarStateType;
    // 刷新对应的月视图或周视图
    if (this.calendarState === CalendarStateType.MONTH) {
      this.getMonthViewData();
    } else if (this.calendarState === CalendarStateType.WEEK) {
      this.getWeekViewData();
    }
  }

  // 月视图一天的子组件
  @Builder
  monthDayBuilder(day: Day, week: number) {
    Column() {
      Text(day.dayNum + "")
        .fontColor(this.getColor(day))
        .fontSize(Constants.DAY_FONT_SIZE *
          (this.CalendarStyle.textScaling ? this.CalendarStyle.textScaling : Constants.FONT_MULTIPLIER))
        .fontWeight(FontWeight.Medium)
      Text(day.lunarDay)
        .fontColor(this.getLunarDayColor(day))
        .fontSize(Constants.LUNAR_DAY_FONT_SIZE *
          (this.CalendarStyle.textScaling ? this.CalendarStyle.textScaling : Constants.FONT_MULTIPLIER))
    }
    .width($r('app.integer.calendar_switch_size_forty'))
    .height($r('app.integer.calendar_switch_size_forty'))
    .borderRadius($r('app.integer.calendar_switch_size_forty'))
    .borderColor($r('app.color.calendar_switch_border_color'))
    .borderWidth(this.getBorderWidth(day))
    .backgroundColor(this.getBackgroundColor(day))
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => {
      this.currentSelectDay.year = day.dayInfo.year;
      this.currentSelectDay.month = day.dayInfo.month;
      this.currentSelectDay.date = day.dayInfo.date;
      // 必须记录点击日期的week值。CalendarSwitch的onSelectDayChange监听中需要根据week值点击的是上个月还是下个月的日期，从而进行相应的月份切换
      this.currentSelectDay.week = day.dayInfo.week;
      // 选中了上个月的日期，切换到上个月。1表示月视图第一周
      if (week == 1 && day.dayNum > Constants.DAYS_IN_WEEK) {
        this.nextMouth(false);
      }
      // 选中了下个月的日期，切换到下个月。2表示月视图第二周
      if (week > 2 && day.dayNum < Constants.DAYS_IN_WEEK) {
        this.nextMouth(true);
      }
      this.onCalendarClick({
        year: this.currentSelectDay.year,
        month: this.currentSelectDay.month,
        date: this.currentSelectDay.date
      })
    })
  }

  // 周视图一天的子组件
  @Builder
  weekDayBuilder(day: Day) {
    Column() {
      Text(day.dayNum + "")
        .fontColor(this.getColor(day))
        .fontSize(Constants.DAY_FONT_SIZE *
          (this.CalendarStyle.textScaling ? this.CalendarStyle.textScaling : Constants.FONT_MULTIPLIER))
        .fontWeight(FontWeight.Medium)
      Text(day.lunarDay)
        .fontColor(this.getLunarDayColor(day))
        .fontSize(Constants.LUNAR_DAY_FONT_SIZE *
          (this.CalendarStyle.textScaling ? this.CalendarStyle.textScaling : Constants.FONT_MULTIPLIER))
    }
    .width($r('app.integer.calendar_switch_size_forty'))
    .height($r('app.integer.calendar_switch_size_forty'))
    .borderRadius($r('app.integer.calendar_switch_size_forty'))
    .borderColor($r('app.color.calendar_switch_border_color'))
    .borderWidth(this.getBorderWidth(day))
    .backgroundColor(this.getBackgroundColor(day))
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => {
      this.currentSelectDay.year = day.dayInfo.year;
      this.currentSelectDay.month = day.dayInfo.month;
      this.currentSelectDay.date = day.dayInfo.date;
      this.onCalendarClick({
        year: this.currentSelectDay.year,
        month: this.currentSelectDay.month,
        date: this.currentSelectDay.date
      })
    })
  }

  build() {
    Column() {
      // TODO 知识点：自定义日历组件CustomCalendar。这里参考[日历三方库@xsqd/calendar](https://ohpm.openharmony.cn/#/cn/detail/@xsqd%2Fcalendar)的部分源码使用两个ForEach循环实现日历的月视图和周视图的日期布局效果。通过CalendarStateType条件渲染对应的月视图或周视图。
      if (this.calendarState === CalendarStateType.MONTH) {
        // 月视图
        ForEach(this.monthDays, (items: Day[], index: number) => {
          Row() {
            ForEach(items, (item: Day) => {
              this.monthDayBuilder(item, index + 1)
            }, (item: Day, index: number) => {
              return item.dayNum + "" + index
            })
          }
          .width($r('app.string.calendar_switch_full_size'))
          .justifyContent(FlexAlign.SpaceBetween)
        }, (item: Day[], index: number) => {
          return item.reduce((item1, item2) => {
            return item1 + item2.dayInfo.year + item2.dayInfo.month + item2.dayInfo.date
          }, '') + index
        })
      } else if (this.calendarState === CalendarStateType.WEEK) {
        // 周视图
        ForEach(this.weekDays, (items: Day[], index: number) => {
          Row() {
            ForEach(items, (item: Day) => {
              this.weekDayBuilder(item)
            }, (item: Day, index: number) => {
              return item.dayNum + "" + index;
            })
          }
          .width($r('app.string.calendar_switch_full_size'))
          .justifyContent(FlexAlign.SpaceBetween)
        }, (item: Day[], index: number) => {
          return item.reduce((item1, item2) => {
            return item1 + item2.dayInfo.year + item2.dayInfo.month + item2.dayInfo.date
          }, '') + index
        })
      }
    }
    .padding({
      left: $r('app.integer.calendar_switch_size_ten'),
      right: $r('app.integer.calendar_switch_size_ten'),
      top: $r('app.integer.calendar_switch_size_three'),
      bottom: $r('app.integer.calendar_switch_size_three')
    })
    .width($r('app.string.calendar_switch_full_size'))
    .backgroundColor(this.ColorType.backgroundColor ? this.ColorType.backgroundColor : Color.Transparent)
  }
}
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
  DayInfo
} from '../model/CalendarModel';
import Constants from '../constant/Constants'; // 常量类
import { OffscreenCanvas } from '../model/OffscreenCanvas'; // 离屏画布类
import { TimeUtils } from '../utils/TimeUtils'; // 日期计算工具类

const TODAY: number = new Date().getDate(); // 今天日期
const TODAY_MONTH: number = new Date().getMonth() + 1; // 本月
const TODAY_YEAR: number = new Date().getFullYear(); // 本年

@Component
export struct CustomCalendar {
  @State monthDays: Day[][] = []; // 月视图日期数据
  @State @Watch("updateWeekDays") weekDays: Day[][] = []; // 周视图日期数据
  @Link @Watch("updateWeekData") weekNum: number; // 表示周视图第几周。需要使用@Link。@Prop无法触发updateWeekData监听
  @Link @Watch("updateMonthViewData") yearMonthInfo: string; // 年月信息
  @ObjectLink currentSelectDay: DayInfo; // 当前选中的日期（年月日）
  @State yearViewList: Array<OffscreenCanvas> = []; // 年视图离屏画布列表
  private calendarState: CalendarStateType = CalendarStateType.MONTH; // 日历的类型。0：年视图；1：月视图；2：周视图；
  private year: number = 0;
  private month: number = 0;
  CalendarType: CalendarType = {}; // 日历配置
  ColorType: ColorType = {}; // 颜色相关的配置
  CalendarStyle: CalendarStyle = {}; // 日历样式配置
  // 选择日期回调
  onCalendarClick: (item: CalendarData) => void = () => {
  };
  // 周视图数据切换回调，返回一周中第一天的数据
  onWeekSwitch: (item: CalendarData) => void = () => {
  };
  // 年视图点击月回调，返回点击的年月信息
  onClickMonthInYearView: (item: CalendarData) => void = () => {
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
   * 监听weekNum，更新周数据
   */
  updateWeekData() {
    this.getWeekViewData();
  }

  /**
   * 切换月份时，更新月视图数据
   */
  updateMonthViewData() {
    // 获取年月信息
    const PARTS: string[] = this.yearMonthInfo.split('-');
    this.year = Number(PARTS[0]);
    this.month = Number(PARTS[1]);
    if (this.calendarState === CalendarStateType.MONTH) {
      // 获取月视图月份数据，刷新月视图日期选中状态
      this.getMonthViewData();
    } else if (this.calendarState === CalendarStateType.YEAR) {
      this.yearViewList = [];
      for (let i = 1; i <= Constants.MONTHS_NUM; i++) {
        // 添加年视图中每个月的离屏画布对象。一个画布对象绘制一个月数据。
        this.yearViewList.push(new OffscreenCanvas(this.year, i));
      }
    }
  }

  /**
   * 获取月视图月份数据
   */
  getMonthViewData() {
    this.monthDays = [...TimeUtils.byMonthDayForYear(this.year, this.month)];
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
      this.year =
        (this.month + 1 > 12) ? this.year + 1 : this.year;
      this.month = (this.month + 1 > 12) ? 1 : this.month + 1;
    } else {
      this.year =
        (this.month - 1 < 1) ? this.year - 1 : this.year;
      this.month = (this.month - 1 < 1) ? 12 : this.month - 1;
    }
    // 用于月视图刷新
    this.yearMonthInfo = this.year + '-' + this.month;
  }

  /**
   * 获取公历日期字体颜色（仅用于月视图和周视图）
   * @param day
   * @returns
   */
  getColor(day: Day): Color | number | string | Resource {
    const IS_SELECT_DAY: boolean =
      this.currentSelectDay.year === day.dayInfo.year && this.currentSelectDay.month === day.dayInfo.month &&
        this.currentSelectDay.date === day.dayInfo.date;
    const IS_TODAY: boolean = day.dayInfo.year === TODAY_YEAR && day.dayInfo.month === TODAY_MONTH &&
      day.dayInfo.date === TODAY;
    const IS_CURRENT_MONTH: boolean = (this.month === day.dayInfo.month);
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
   * 获取日期农历字体颜色（仅用于月视图和周视图）
   * @param day
   * @returns
   */
  getLunarDayColor(day: Day): Color | number | string | Resource {
    const IS_SELECT_DAY: boolean =
      this.currentSelectDay.year === day.dayInfo.year && this.currentSelectDay.month === day.dayInfo.month &&
        this.currentSelectDay.date === day.dayInfo.date;
    const IS_TODAY: boolean = day.dayInfo.year === TODAY_YEAR && day.dayInfo.month === TODAY_MONTH &&
      day.dayInfo.date === TODAY;
    const IS_CURRENT_MONTH: boolean = (this.month === day.dayInfo.month);
    if (!IS_CURRENT_MONTH && (this.calendarState === CalendarStateType.MONTH)) {
      return Color.Gray;
    } else if (IS_SELECT_DAY && IS_TODAY) {
      return Color.White;
    } else if (!IS_SELECT_DAY && IS_TODAY) {
      return Color.Red;
    } else {
      return this.ColorType.lunarColor ? this.ColorType.lunarColor : Color.Gray;
    }
  }

  /**
   * 获取日期背景色（仅用于月视图和周视图）
   * @param day
   * @returns
   */
  getBackgroundColor(day: Day): Color | number | string | Resource {
    const IS_SELECT_DAY: boolean =
      this.currentSelectDay.year === day.dayInfo.year && this.currentSelectDay.month === day.dayInfo.month &&
        this.currentSelectDay.date === day.dayInfo.date;
    const IS_TODAY: boolean = day.dayInfo.year === TODAY_YEAR && day.dayInfo.month === TODAY_MONTH &&
      day.dayInfo.date === TODAY;
    if (IS_TODAY && IS_SELECT_DAY) {
      return Color.Red;
    } else {
      return Color.Transparent;
    }
  }

  /**
   * 获取日期选中框宽度（仅用于月视图和周视图）
   * @param day
   * @returns
   */
  getBorderWidth(day: Day): number {
    const IS_SELECT_DAY: boolean =
      this.currentSelectDay.year === day.dayInfo.year && this.currentSelectDay.month === day.dayInfo.month &&
        this.currentSelectDay.date === day.dayInfo.date;
    const IS_TODAY: boolean = day.dayInfo.year === TODAY_YEAR && day.dayInfo.month === TODAY_MONTH &&
      day.dayInfo.date === TODAY;
    // 判断是否为选定日期且非今天
    const IS_SELECTED_AND_NOT_TODAY = !IS_TODAY && IS_SELECT_DAY;
    switch (this.calendarState) {
      case CalendarStateType.MONTH:
        // 如果处于月视图，并且日期是选定且非今天，且月份匹配
        if (IS_SELECTED_AND_NOT_TODAY && day.dayInfo.month === this.month) {
          return Constants.SELECT_DATE_BORDER_WIDTH;
        }
        break;
      case CalendarStateType.WEEK:
        // 如果处于周视图，并且日期是选定且非今天
        if (IS_SELECTED_AND_NOT_TODAY) {
          return Constants.SELECT_DATE_BORDER_WIDTH;
        }
        break;
      default:
        break;
    }
    // 如果不满足上述任何条件，返回默认值
    return Constants.DEFAULT;
  }

  /**
   * 判断日期是否是今天
   * @param year
   * @param month
   * @param day
   * @returns
   */
  isToday(year: number, month: number, day: number): boolean {
    return year === TODAY_YEAR && month === TODAY_MONTH && day === TODAY;
  }

  aboutToAppear(): void {
    this.calendarState =
      this.CalendarType.calendarStateType === undefined ? CalendarStateType.MONTH : this.CalendarType.calendarStateType;
    const PARTS: string[] = this.yearMonthInfo.split('-');
    this.year = Number(PARTS[0]);
    this.month = Number(PARTS[1]);
    // 初始化年视图，月视图，周视图数据
    if (this.calendarState === CalendarStateType.YEAR) {
      for (let i = 1; i <= Constants.MONTHS_NUM; i++) {
        this.yearViewList.push(new OffscreenCanvas(this.year, i));
      }
    } else if (this.calendarState === CalendarStateType.MONTH) {
      this.getMonthViewData();
    } else if (this.calendarState === CalendarStateType.WEEK) {
      this.getWeekViewData();
    }
  }

  // 月视图一天的子组件
  @Builder
  monthDayBuilder(day: Day, week: number) {
    Column() {
      Text(day.dayNum + '')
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
      Text(day.dayNum + '')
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

  // 年视图。每个GridItem对应一个离屏画布对象，用于绘制一个月的数据
  @Builder
  yearView() {
    Grid() {
      ForEach(this.yearViewList, (monthItem: OffscreenCanvas) => {
        GridItem() {
          // TODO: 高性能知识点: 年视图使用Canvas绘制显示年视图中每个月，以减少节点数量，同时使用OffscreenCanvasRenderingContext2D离屏绘制，将需要绘制的内容先绘制在缓存区，然后将其转换成图片，一次性绘制到canvas上，以加快绘制速度。
          Canvas(monthItem.context)
            .width($r('app.string.calendar_switch_full_size'))
            .height($r('app.string.calendar_switch_full_size'))
            .onReady(() => {
              // 绘制年视图中一个月的数据
              let isTodayMoth: boolean = monthItem.year === TODAY_YEAR && monthItem.month === TODAY_MONTH;
              // 画月
              monthItem.offContext.font = Constants.YEAR_VIEW_MONTH_FONT;
              monthItem.offContext.fillStyle = isTodayMoth ? Color.Red : Color.Black;
              monthItem.offContext.fillText(Constants.MONTHS[monthItem.month-1], Constants.YEAR_VIEW_INIT_THREE,
                Constants.YEAR_VIEW_MONTH_HEIGHT);
              // 水平偏移
              let horizontalOffset = Constants.YEAR_VIEW_INIT_THREE;
              // 画星期
              monthItem.offContext.font = Constants.YEAR_VIEW_WEEK_FONT;
              for (let i = 0; i < Constants.WEEKS.length; i++) {
                // 星期六，日字体颜色设置灰色
                if (i === 0 || i === 6) {
                  monthItem.offContext.fillStyle = Constants.YEAR_VIEW_FONT_COLOR;
                }
                monthItem.offContext.fillText(Constants.WEEKS[i], horizontalOffset, Constants.YEAR_VIEW_WEEK_HEIGHT);
                monthItem.offContext.fillStyle = Color.Black;
                horizontalOffset += Constants.YEAR_VIEW_HORIZONTAL_OFFSET;
              }
              // 获取月份日期前占位个数
              const INTERVAL_COUNT: number = TimeUtils.getWeekDay(monthItem.year, monthItem.month, 1);
              // 画日期
              monthItem.offContext.font = Constants.YEAR_VIEW_DAY_FONT;
              monthItem.offContext.fillStyle = Color.Black;
              // 获取每个月的总天数
              const TOTAL_DAYS_IN_MONTH: number = TimeUtils.getMonthDays(monthItem.year, monthItem.month);
              // 获取一个月占几周。向上取整
              const WEEK_LENGTH = Math.ceil((INTERVAL_COUNT + TOTAL_DAYS_IN_MONTH) / 7);
              // 初始化绘制日期。从1号开始绘制
              let dayIndex = 1;
              // 日期垂直偏移
              let verticalOffset = Constants.YEAR_VIEW_DAY_HEIGHT;
              for (let i = 0; i < WEEK_LENGTH; i++) {
                horizontalOffset = Constants.YEAR_VIEW_INIT_THREE;
                // 画一周
                for (let j = 1; j <= Constants.DAYS_IN_WEEK; j++) {
                  if (i === 0 && j <= INTERVAL_COUNT) {
                    // 月份日期前占位
                  } else {
                    // 判断绘制的日期是不是今天。如果是今天，日期绘制圆圈红色背景，白色字体。如果不是今天，黑色字体
                    if (isTodayMoth && TODAY === dayIndex) {
                      // 画圆圈
                      monthItem.offContext.fillStyle = Color.Red;
                      // 绘制弧线路径。这里绘制圆圈。arc入参分别是弧线圆心的x坐标值，弧线圆心的y坐标值，弧线的圆半径，弧线的起始弧度，弧线的终止弧度。5和3是圆圈x，y坐标绘制位置的微调值
                      monthItem.offContext.arc(horizontalOffset + 5, verticalOffset - 3,
                        Constants.YEAR_VIEW_TODAY_RADIUS, Constants.DEFAULT, Constants.YEAR_VIEW_TODAY_END_ANGLE);
                      // 对封闭路径进行填充。
                      monthItem.offContext.fill();
                      // 设置白色字体
                      monthItem.offContext.fillStyle = Color.White;
                    } else {
                      if (j === 1 || j === 7) {
                        // 星期日和星期六字体设置灰色
                        monthItem.offContext.fillStyle = Constants.YEAR_VIEW_FONT_COLOR;
                      } else {
                        monthItem.offContext.fillStyle = Color.Black;
                      }
                    }
                    // 画日期
                    if (dayIndex < 10) {
                      // 日期1-9号，字体水平位置微调3vp
                      monthItem.offContext.fillText(dayIndex.toString(), 3 + horizontalOffset, verticalOffset);
                    } else {
                      monthItem.offContext.fillText(dayIndex.toString(), horizontalOffset, verticalOffset);
                    }
                    // 画线。如果是农历初一，则日期底部加下划线
                    if (TimeUtils.isLunarFirstDayOfMonth(monthItem.year, monthItem.month, dayIndex)) {
                      monthItem.offContext.font = Constants.YEAR_VIEW_UNDERLINE;
                      monthItem.offContext.fillStyle = Color.Red;
                      monthItem.offContext.fillText('_', 1 + horizontalOffset, verticalOffset);
                      monthItem.offContext.font = Constants.YEAR_VIEW_DAY_FONT;
                    }
                    // 重置日期字体颜色
                    monthItem.offContext.fillStyle = Color.Black;
                    dayIndex++;
                  }
                  // 日期绘制水平偏移
                  horizontalOffset += Constants.YEAR_VIEW_HORIZONTAL_OFFSET;
                  if (dayIndex > TOTAL_DAYS_IN_MONTH) {
                    break;
                  }
                }
                // 周绘制垂直偏移
                verticalOffset += Constants.YEAR_VIEW_VERTICAL_OFFSET;
              }
              // 从OffscreenCanvas组件中最近渲染的图像创建一个ImageBitmap对象
              const IMAGE = monthItem.offContext.transferToImageBitmap();
              // 显示给定的ImageBitmap对象
              monthItem.context.transferFromImageBitmap(IMAGE);
            })
        }
        .height($r('app.string.calendar_switch_size_twenty_three'))
        .width($r('app.string.calendar_switch_size_twenty_five'))
        .onClick(() => {
          this.onClickMonthInYearView({
            date: Constants.DEFAULT,
            month: monthItem.month,
            year: monthItem.year
          })
        })
      }, (monthItem: OffscreenCanvas) => monthItem.year + '' + monthItem.month)
    }
    .height($r('app.string.calendar_switch_full_size'))
    .scrollBar(BarState.Off)
    .columnsTemplate('1fr 1fr 1fr')
    .columnsGap($r('app.integer.calendar_switch_columns_gap'))
    .rowsGap($r('app.integer.calendar_switch_rows_gap'))
  }

  build() {
    Column() {
      // TODO 知识点：自定义日历组件CustomCalendar。这里参考[日历三方库@xsqd/calendar](https://ohpm.openharmony.cn/#/cn/detail/@xsqd%2Fcalendar)的部分源码使用两个ForEach循环实现日历的月视图和周视图的日期布局效果。通过CalendarStateType条件渲染对应的年视图，月视图或周视图。
      if (this.calendarState === CalendarStateType.YEAR) {
        // 年视图
        this.yearView()
      } else if (this.calendarState === CalendarStateType.MONTH) {
        // 月视图
        ForEach(this.monthDays, (items: Day[], index: number) => {
          Row() {
            ForEach(items, (item: Day) => {
              this.monthDayBuilder(item, index + 1)
            }, (item: Day, index: number) => {
              return item.dayNum + '' + index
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
        ForEach(this.weekDays, (items: Day[]) => {
          Row() {
            ForEach(items, (item: Day) => {
              this.weekDayBuilder(item)
            }, (item: Day, index: number) => {
              return item.dayNum + '' + index;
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
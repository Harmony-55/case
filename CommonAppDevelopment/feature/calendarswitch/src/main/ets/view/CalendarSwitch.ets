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

import { CustomCalendar } from '../view/CustomCalendar'; // 自定义日历组件
import { CalendarStateType, CalendarData, DayInfo, YearMonthInfo } from '../model/CalendarModel'; // 日历参数配置
import Constants from '../constant/Constants'; // 常量类
import { hilog } from '@kit.PerformanceAnalysisKit';
import {
  ItemRestriction,
  SegmentButton,
  SegmentButtonOptions,
  SegmentButtonTextItem
} from '@kit.ArkUI'; // 分段按钮,用于切换周视图和月视图。如果报错模块找不到，可以从@ohos.arkui.advanced.SegmentButton引入模块或者安装最新IDE版本https://developer.huawei.com/consumer/cn/download/
import { TimeUtils } from '../utils/TimeUtils';
import { AppRouter } from '@ohos/dynamicsrouter';

/**
 * 实现步骤
 * 1.自定义日历组件CustomCalendar。这里参考[日历三方库@xsqd/calendar](https://ohpm.openharmony.cn/#/cn/detail/@xsqd%2Fcalendar)
 * 的部分源码使用两个ForEach循环实现日历的月视图和周视图的日期布局效果。通过CalendarStateType条件渲染对应的月视图或周视图。
 * 2.为了实现月视图和周视图的左右切换月或周的效果，通过在Swiper里分别使用三个自定义日历组件CustomCalendar实现。以月视图为例，Swiper中索引0，1，2
 * 分别对应上个月，本月，下个月份的数据，通过yearMonthInfo进行指定。周视图类似，通过weekNum指定上一周，本周，下一周的数据。
 * 3.月视图和周视图都是根据Swiper的onAnimationStart事件（切换动画开始时触发该回调）进行月份或周的切换。以月视图为例，通过oldMonthViewIndex存储上一次
 * 的Swiper索引值，然后跟本次切换的索引进行比较，来识别月份是左滑还是右滑。然后根据当前切换后的索引值去刷新所需的月份。例如，假设swiper索引0（7月），
 * swiper索引1（8月），swiper索引2（9月），当前Swiper显示的索引为1。当Swiper右滑从索引1（8月）切换到索引0（7月）时，需要把Swiper里索引2（9月）
 * 的月份更新为6月的数据。周视图的onAnimationStart也是类似处理逻辑，这里不再赘述。
 * 4.月视图和周视图之间的切换通过changeIndex控制Tabs切换到指定月视图或周视图的页签。从周视图切换到月视图时，月视图需要刷新的月份数据根据目前选中的
 * 日期currentSelectDay中的年月信息设置CustomCalendar的yearMonthInfo，然后通过触发yearMonthInfo的updateMonthViewData监听进行月份数据刷
 * 新（getMonthViewData）。从月视图切换到周视图时，周视图需要刷新的周数据，也是根据目前选中的日期currentSelectDay中的年月日信息。通过计算选中日期
 * 到今天相差几周，来计算需要传入CustomCalendar的weekNum，触发updateWeekData监听，进行周数据刷新（getWeekViewData）。
 */

const TAG: string = 'CalendarSwitch';
const TEXT_SCALE: number = 0.95; // 字体缩放倍数
const LAYOUT_WEIGHT: number = 1;

@AppRouter({ name: "calendarswitch/CalendarSwitch" })
@Component
export struct CalendarSwitch {
  // 分段按钮，用于切换月视图和周视图
  @State tabOptions: SegmentButtonOptions = SegmentButtonOptions.tab({
    buttons: [{ text: "月" }, { text: "周" }] as ItemRestriction<SegmentButtonTextItem>,
    backgroundBlurStyle: BlurStyle.BACKGROUND_THICK,
    selectedFontColor: Color.Black,
    selectedBackgroundColor: Color.White,
    backgroundColor: $r('app.color.calendar_switch_segment_button_bgcolor')
  })
  // 监听SegmentButton组件selectedIndexes值变化，[0]表示设置默认选中项编号为月视图
  @State @Watch('onTabSelectedChange') tabSelectedIndexes: number[] = [0];
  @State swiperMonthIndex: number = 1;
  @State swiperWeekIndex: number = 1;
  // 当前选中的日期（年月日）。初始值默认为今天
  @State @Watch('onSelectDayChange') currentSelectDay: DayInfo =
    new DayInfo(new Date().getFullYear(), new Date().getMonth() + 1, new Date().getDate(), 0);
  private tabController: TabsController = new TabsController();
  // 用于记录周视图每个CustomCalendar第一天（周日）的年月
  private weekYearOne: number = 0;
  private weekYearTwo: number = 0;
  private weekYearThree: number = 0;
  private weekMonthOne: number = 0;
  private weekMonthTwo: number = 0;
  private weekMonthThree: number = 0;
  // 用于控制周视图每个CustomCalendar指定显示哪一周的数据
  @State weekNumOne: number = -1; // 上一周
  @State weekNumTwo: number = 0; // 本周
  @State weekNumThree: number = 1; // 下一周
  @State weekNumDefault: number = 0; // 默认本周
  // 用于在yearMonthTitle上显示年月信息
  @State selectMonth: number = 0;
  @State selectYear: number = 0;
  // 设置日历年月信息
  @State lastYearMonth: YearMonthInfo = new YearMonthInfo(0, 0);
  @State currentYearMonth: YearMonthInfo = new YearMonthInfo(0, 0);
  @State nextYearMonth: YearMonthInfo = new YearMonthInfo(0, 0);
  @State weekYearMonth: YearMonthInfo = new YearMonthInfo(new Date().getFullYear(), new Date().getMonth() + 1);
  @State currentShowYear: number = 0; // 记录当前日历显示的年份
  @State currentShowMonth: number = 0; // 记录当前日历显示的月份
  @State currentShowWeekNum: number = 0; // 记录当前日历显示的周
  @State oldMonthViewIndex: number = 1; // 月视图swiper中当前显示的子组件索引
  @State oldWeekViewIndex: number = 1; // 周视图swiper中当前显示的子组件索引

  /**
   * 监听选中日期改变时，刷新年月显示
   */
  onSelectDayChange() {
    // 刷新年月信息yearMonthTitle
    this.selectYear = this.currentSelectDay.year;
    this.selectMonth = this.currentSelectDay.month;
    this.currentShowYear = this.selectYear;
    this.currentShowMonth = this.selectMonth;
    /**
     * 月视图中点击非当月日期时，会切换相应的月份，根据日期中的this.currentSelectDay.week值进行判断是切换上个月（week等于-1）还是
     * 下个月（week等于1）。在TimeUtils的byMonthDayForYear中月视图中上个月的日期week会写入-1，下个月的日期写入1。
     */
    if (this.currentSelectDay.week === -1) {
      // 月视图中如果点击了上个月的日期，即切换到上个月，类似右滑切换月份，只是swiper索引不变，所以需要刷新两个月
      if (this.oldMonthViewIndex === 0) {
        // 月视图当前swiper显示的是索引0，则刷新索引1和2的月份
        this.currentYearMonth.year = this.getNextYear();
        this.currentYearMonth.month = this.getNextMonth();
        this.nextYearMonth.year = this.getLastYear();
        this.nextYearMonth.month = this.getLastMonth();
      } else if (this.oldMonthViewIndex === 1) {
        // 月视图当前swiper显示的是索引1，则刷新索引0和2的月份
        this.lastYearMonth.year = this.getLastYear();
        this.lastYearMonth.month = this.getLastMonth();
        this.nextYearMonth.year = this.getNextYear();
        this.nextYearMonth.month = this.getNextMonth();
      } else if (this.oldMonthViewIndex === 2) {
        // 月视图当前swiper显示的是索引2，则刷新索引0和1的月份
        this.lastYearMonth.year = this.getNextYear();
        this.lastYearMonth.month = this.getNextMonth();
        this.currentYearMonth.year = this.getLastYear();
        this.currentYearMonth.month = this.getLastMonth();
      }

    } else if (this.currentSelectDay.week === 1) {
      // 月视图中如果点击了下个月的日期，即切换到下个月，类似左滑切换月份，只是swiper索引不变，所以需要刷新两个月
      if (this.oldMonthViewIndex === 0) {
        //刷新索引1和2
        this.currentYearMonth.year = this.getNextYear();
        this.currentYearMonth.month = this.getNextMonth();
        this.nextYearMonth.year = this.getLastYear();
        this.nextYearMonth.month = this.getLastMonth();
      } else if (this.oldMonthViewIndex === 1) {
        //刷新索引0和2
        this.lastYearMonth.year = this.getLastYear();
        this.lastYearMonth.month = this.getLastMonth();
        this.nextYearMonth.year = this.getNextYear();
        this.nextYearMonth.month = this.getNextMonth();
      } else if (this.oldMonthViewIndex === 2) {
        //刷新索引0和1
        this.lastYearMonth.year = this.getNextYear();
        this.lastYearMonth.month = this.getNextMonth();
        this.currentYearMonth.year = this.getLastYear();
        this.currentYearMonth.month = this.getLastMonth();
      }
    }
  }

  /**
   * 月视图和周视图切换监听
   */
  onTabSelectedChange(): void {
    // 根据月视图中选中的日期，刷新年月信息yearMonthTitle。
    this.selectMonth = this.currentSelectDay.month;
    this.selectYear = this.currentSelectDay.year;
    // TODO 知识点：月视图和周视图之间的切换通过changeIndex控制Tabs切换到指定月视图或周视图的页签。从周视图切换到月视图时，月视图需要刷新的月份数据根据目前选中的日期currentSelectDay中的年月信息设置CustomCalendar的yearMonthInfo，然后通过触发yearMonthInfo的updateMonthViewData监听进行月份数据刷新（getMonthViewData）。从月视图切换到周视图时，周视图需要刷新的周数据，也是根据目前选中的日期currentSelectDay中的年月日信息。通过计算选中日期到今天相差几周，来计算需要传入CustomCalendar的weekNum，触发updateWeekData监听，进行周数据刷新（getWeekViewData）。
    if (this.tabSelectedIndexes[0] === 0) {
      // 切到月视图
      this.tabController.changeIndex(0);
      // 月视图swiper索引重置为1
      this.swiperMonthIndex = 1;
      this.oldMonthViewIndex = 1;
      // 刷新年月数据
      this.currentShowYear = this.currentSelectDay.year;
      this.currentShowMonth = this.currentSelectDay.month;
      this.currentYearMonth.year = this.currentSelectDay.year;
      // month设置-1是为了在周视图选择过日期后，切换回月视图时触发月视图的刷新
      this.currentYearMonth.month = -1;
      this.currentYearMonth.month = this.currentSelectDay.month;
      this.lastYearMonth.year =
        (this.currentYearMonth.month - 1 < 1) ? this.currentYearMonth.year - 1 : this.currentYearMonth.year;
      this.lastYearMonth.month = (this.currentYearMonth.month - 1 < 1) ? 12 : this.currentYearMonth.month - 1;
      this.nextYearMonth.year =
        (this.currentYearMonth.month + 1 > 12) ? this.currentYearMonth.year + 1 : this.currentYearMonth.year;
      this.nextYearMonth.month = (this.currentYearMonth.month + 1 > 12) ? 1 : this.currentYearMonth.month + 1;
    } else if (this.tabSelectedIndexes[0] === 1) {
      // 切到周视图
      this.tabController.changeIndex(1);
      // 周视图swiper索引重置为1
      this.swiperWeekIndex = 1;
      const SELECT_DAY =
        new Date(this.currentSelectDay.year, this.currentSelectDay.month - 1, this.currentSelectDay.date);
      // 计算目前选中的日期selectDay距离今天相差的周数
      const WEEKS_BETWEEN = this.weeksBetweenDates(SELECT_DAY);
      this.weekNumOne = WEEKS_BETWEEN - 1; // 设置上一周
      this.weekNumTwo = WEEKS_BETWEEN; // 设置本周
      this.weekNumThree = WEEKS_BETWEEN + 1; // 设置下一周
    }
  }

  /**
   * 计算某个日期距离今天相差的周数，过去周用负数表示，未来周用正数表示
   */
  weeksBetweenDates(selectDay: Date): number {
    const TODAY = new Date();
    // 周视图中选中日期所属周的第一天（周日）
    let selectLastSunday: Date = TimeUtils.getLastSunday(selectDay);
    // 周视图中今天所属周的第一天（周日）
    let todayLastSunday: Date = TimeUtils.getLastSunday(TODAY);
    // 计算两个日期之间的毫秒差
    const DIFF = todayLastSunday.getTime() - selectLastSunday.getTime();
    // 将毫秒差转换为天数
    const DIFF_DAYS = DIFF / Constants.TOTAL_MILLISECONDS_IN_DAY;
    // 将天数差转换为周数，向下取整得到完整的周数
    const DIFF_WEEKS = Math.floor(DIFF_DAYS / Constants.DAYS_IN_WEEK);
    return -DIFF_WEEKS;
  }

  /**
   * 获取上个月的年份
   */
  getLastYear(): number {
    return (this.currentShowMonth - 1 < 1) ? this.currentShowYear - 1 : this.currentShowYear;
  }

  /**
   * 获取上个月的月份
   */
  getLastMonth(): number {
    return (this.currentShowMonth - 1 < 1) ? 12 : this.currentShowMonth - 1;
  }

  /**
   * 获取下个月的年份
   */
  getNextYear(): number {
    return (this.currentShowMonth + 1 > 12) ? this.currentShowYear + 1 : this.currentShowYear;
  }

  /**
   * 获取下个月的月份
   */
  getNextMonth(): number {
    return (this.currentShowMonth + 1 > 12) ? 1 : this.currentShowMonth + 1;
  }

  /**
   * 月视图右滑相关设置
   */
  setMonthViewRightSlide() {
    // 将当前月份设置为原来的上个月
    this.currentShowYear = this.getLastYear();
    this.currentShowMonth = this.getLastMonth();
    // 刷新年月信息yearMonthTitle
    this.selectYear = this.currentShowYear;
    this.selectMonth = this.currentShowMonth;
  }

  /**
   * 月视图左滑相关设置
   */
  setMonthViewLeftSlide() {
    this.currentShowYear = this.getNextYear();
    this.currentShowMonth = this.getNextMonth();
    this.selectYear = this.currentShowYear;
    this.selectMonth = this.currentShowMonth;
  }

  aboutToAppear(): void {
    // 初始化日历相关年月日信息
    this.currentYearMonth.month = new Date().getMonth() + 1;
    this.currentYearMonth.year = new Date().getFullYear();
    this.selectMonth = this.currentYearMonth.month;
    this.selectYear = this.currentYearMonth.year;
    this.currentShowMonth = this.currentYearMonth.month;
    this.currentShowYear = this.currentYearMonth.year;
    this.lastYearMonth.month = this.getLastMonth();
    this.lastYearMonth.year = this.getLastYear();
    this.nextYearMonth.month = this.getNextMonth();
    this.nextYearMonth.year = this.getNextYear();
  }

  /**
   * 年月信息标题。显示当前月视图或周视图的年月信息。如果选中了日期，则优先根据选中日期显示年月信息。
   */
  @Builder
  yearMonthTitle() {
    Row() {
      Text(`${this.selectYear}年 ${Constants.MONTHS[this.selectMonth-1]}`).fontSize(16)
      Blank()
    }
    .padding({
      left: $r('app.integer.calendar_switch_size_ten'),
      right: $r('app.integer.calendar_switch_size_ten'),
      top: $r('app.integer.calendar_switch_size_seven'),
      bottom: $r('app.integer.calendar_switch_size_seven'),
    })
    .width($r('app.string.calendar_switch_full_size'))
  }

  /**
   * 星期
   */
  @Builder
  weeks() {
    Row() {
      ForEach(Constants.WEEKS, (text: string, index: number) => {
        Text(text)
          .fontSize($r('app.integer.calendar_switch_size_ten'))
          .fontColor((index === 0 || index === 6) ? Color.Grey : Color.Black)
          .width($r('app.integer.calendar_switch_size_forty'))
          .textAlign(TextAlign.Center)
          .offset({ x: $r('app.integer.calendar_switch_offset') })
      }, (text: string, index: number) => {
        return text + index;
      })
    }
    .width($r('app.string.calendar_switch_full_size'))
    .justifyContent(FlexAlign.SpaceBetween)
    .margin({
      left: $r('app.integer.calendar_switch_margin_left'),
      bottom: $r('app.integer.calendar_switch_margin_bottom')
    })
    .padding({
      left: $r('app.integer.calendar_switch_size_ten'),
      right: $r('app.integer.calendar_switch_size_ten'),
      top: $r('app.integer.calendar_switch_size_three'),
      bottom: $r('app.integer.calendar_switch_size_three'),
    })
  }

  build() {
    Column() {
      // 年月信息标题
      this.yearMonthTitle()

      // 分段按钮，用于切换月视图和周视图
      SegmentButton({
        options: this.tabOptions,
        selectedIndexes: $tabSelectedIndexes
      }).margin({ bottom: $r('app.integer.calendar_switch_margin_size_twelve') })

      // 星期
      this.weeks()

      Tabs({ barPosition: BarPosition.End, controller: this.tabController }) {
        // 月视图
        TabContent() {
          Column() {
            // TODO 知识点：为了实现月视图和周视图的左右切换月或周的效果，通过在Swiper里分别使用三个自定义日历组件CustomCalendar实现。以月视图为例，Swiper中索引0，1，2分别对应上个月，本月，下个月份的数据，通过yearMonthInfo进行指定。周视图类似，通过weekNum指定上一周，本周，下一周的数据。
            Swiper() {
              CustomCalendar({
                currentSelectDay: this.currentSelectDay, // 必选项。选中的日期（年月日）
                yearMonthInfo: this.lastYearMonth, // 必选项。设置日历年月信息
                weekNum: this.weekNumDefault, // 必选项。仅用于周视图，weekNum需要使用@Link。月视图没有实际作用。
                onCalendarClick: (item: CalendarData) => {
                  // 可选项。日期点击监听
                  hilog.info(0x0000, TAG, `day: ${JSON.stringify(item)}`);
                },
                CalendarStyle: {
                  textScaling: TEXT_SCALE, // 可选项。公历，农历文字缩放比例
                },
                ColorType: {
                  backgroundColor: Color.Transparent, // 可选项。日历背景色
                  monthDayColor: Color.Black, // 可选项。本月公历日期颜色
                  noMonthDayColor: Color.Gray, // 可选项。非本月公历日期颜色
                  lunarColor: Color.Gray // 可选项。农历的文字颜色
                }
              })

              CustomCalendar({
                currentSelectDay: this.currentSelectDay,
                yearMonthInfo: this.currentYearMonth,
                weekNum: this.weekNumDefault,
                onCalendarClick: (item: CalendarData) => {
                  hilog.info(0x0000, TAG, `day: ${JSON.stringify(item)}`);
                },
                CalendarStyle: {
                  textScaling: TEXT_SCALE,
                },
                ColorType: {
                  backgroundColor: Color.Transparent,
                  monthDayColor: Color.Black,
                  noMonthDayColor: Color.Gray,
                  lunarColor: Color.Gray
                }
              })

              CustomCalendar({
                currentSelectDay: this.currentSelectDay,
                yearMonthInfo: this.nextYearMonth,
                weekNum: this.weekNumDefault,
                onCalendarClick: (item: CalendarData) => {
                  hilog.info(0x0000, TAG, `day: ${JSON.stringify(item)}`);
                },
                CalendarStyle: {
                  textScaling: TEXT_SCALE,
                },
                ColorType: {
                  backgroundColor: Color.Transparent,
                  monthDayColor: Color.Black,
                  noMonthDayColor: Color.Gray,
                  lunarColor: Color.Gray
                }
              })
            }
            .indicator(false)
            .loop(true)
            .index($$this.swiperMonthIndex)
            .onAnimationStart((index: number, targetIndex: number, extraInfo: SwiperAnimationEvent) => {
              // TODO 知识点：月视图和周视图都是根据Swiper的onAnimationStart事件（切换动画开始时触发该回调）进行月份或周的切换。以月视图为例，通过oldMonthViewIndex存储上一次的Swiper索引值，然后跟本次切换的索引进行比较，来识别月份是左滑还是右滑。然后根据当前切换后的索引值去刷新所需的月份。例如，假设swiper索引0（7月），swiper索引1（8月），swiper索引2（9月），当前Swiper显示的索引为1。当Swiper右滑从索引1（8月）切换到索引0（7月）时，需要把Swiper里索引2（9月）的月份更新为6月的数据。周视图的onAnimationStart也是类似处理逻辑，这里不再赘述。
              if (this.oldMonthViewIndex === targetIndex) {
                return;
              }
              // 判断是否右滑切换月份
              const IS_RIGHT_SLIDE: boolean =
                (this.oldMonthViewIndex === 1 && targetIndex === 0) ||
                  (this.oldMonthViewIndex === 0 && targetIndex === 2) ||
                  (this.oldMonthViewIndex === 2 && targetIndex === 1);
              this.oldMonthViewIndex = targetIndex;
              /**
               * TODO: 高性能知识点: 左右滑动切换日历月份时，每次切换月份只更新一个月数据，以优化月日历左右切换时的性能。
               */
              // 右滑切换月份
              if (IS_RIGHT_SLIDE) {
                if (targetIndex === 0) {
                  // swiper索引右滑到0时，修改swiper索引2的月份为当前月份（索引0）的上一个月。比如，假设swiper索引0（7月），swiper索引1（8月），swiper索引2（9月）。当右滑切换到索引0（7月）时，需要把索引2（9月）的月份改成6月。
                  this.setMonthViewRightSlide();
                  // 修改swiper索引2的月份为当前月份（索引0）的上一个月
                  this.nextYearMonth.year = this.getLastYear();
                  this.nextYearMonth.month = this.getLastMonth();
                } else if (targetIndex === 1) {
                  // swiper索引右滑到1时，修改swiper索引0的月份为当前月份（索引1）的上一个月。
                  this.setMonthViewRightSlide();
                  this.lastYearMonth.year = this.getLastYear();
                  this.lastYearMonth.month = this.getLastMonth();
                } else if (targetIndex === 2) {
                  // swiper索引右滑到2时，修改swiper索引1的月份为当前月份（索引2）的上一个月。
                  this.setMonthViewRightSlide();
                  this.currentYearMonth.year = this.getLastYear();
                  this.currentYearMonth.month = this.getLastMonth();
                }
              } else {
                // 左滑切换月份
                if (targetIndex === 0) {
                  // swiper索引左滑到0时，修改swiper索引1的月份为当前月份（索引0）的下一个月。
                  this.setMonthViewLeftSlide();
                  this.currentYearMonth.year = this.getNextYear();
                  this.currentYearMonth.month = this.getNextMonth();
                } else if (targetIndex === 1) {
                  // swiper索引左滑到1时，修改swiper索引2的月份为当前月份（索引1）的下一个月。
                  this.setMonthViewLeftSlide();
                  this.nextYearMonth.year = this.getNextYear();
                  this.nextYearMonth.month = this.getNextMonth();
                } else if (targetIndex === 2) {
                  // swiper索引左滑到2时，修改swiper索引0的月份为当前月份（索引2）的下一个月。
                  this.setMonthViewLeftSlide();
                  this.lastYearMonth.year = this.getNextYear();
                  this.lastYearMonth.month = this.getNextMonth();
                }
              }
            })
          }
          .width($r('app.string.calendar_switch_full_size'))
          .height($r('app.string.calendar_switch_full_size'))
        }

        // 周视图
        TabContent() {
          Column() {
            Swiper() {
              CustomCalendar({
                currentSelectDay: this.currentSelectDay,
                yearMonthInfo: this.weekYearMonth,
                weekNum: this.weekNumOne,
                CalendarType: {
                  calendarStateType: CalendarStateType.WEEK, // 周视图必选项。设置为周视图。不设置默认月视图
                },
                onCalendarClick: (item: CalendarData) => {
                  hilog.info(0x0000, TAG, `day: ${JSON.stringify(item)}`);
                },
                onWeekSwitch: (item: CalendarData) => {
                  // 周视图必选项。获取第一天（周日）日期数据
                  this.weekYearOne = item.year;
                  this.weekMonthOne = item.month;
                },
                ColorType: {
                  backgroundColor: Color.Transparent
                }
              })

              CustomCalendar({
                currentSelectDay: this.currentSelectDay,
                yearMonthInfo: this.weekYearMonth,
                weekNum: this.weekNumTwo,
                CalendarType: {
                  calendarStateType: CalendarStateType.WEEK,
                },
                onWeekSwitch: (item: CalendarData) => {
                  this.weekYearTwo = item.year;
                  this.weekMonthTwo = item.month;
                },
                ColorType: {
                  backgroundColor: Color.Transparent
                }
              })

              CustomCalendar({
                currentSelectDay: this.currentSelectDay,
                yearMonthInfo: this.weekYearMonth,
                weekNum: this.weekNumThree,
                CalendarType: {
                  calendarStateType: CalendarStateType.WEEK,
                },
                onWeekSwitch: (item: CalendarData) => {
                  this.weekYearThree = item.year;
                  this.weekMonthThree = item.month;
                },
                ColorType: {
                  backgroundColor: Color.Transparent
                }
              })
            }
            .indicator(false)
            .loop(true)
            .index($$this.swiperWeekIndex)
            .onAnimationStart((index: number, targetIndex: number, extraInfo: SwiperAnimationEvent) => {
              // 判断是否右滑切换周
              const IS_RIGHT_SLIDE: boolean =
                (this.oldWeekViewIndex === 1 && targetIndex === 0) ||
                  (this.oldWeekViewIndex === 0 && targetIndex === 2) ||
                  (this.oldWeekViewIndex === 2 && targetIndex === 1);
              this.oldWeekViewIndex = targetIndex;
              // 切换周时，刷新当前周视图第一天（周日）对应的年月信息
              this.selectYear =
                (this.oldWeekViewIndex === 0) ? this.weekYearOne :
                  ((this.oldWeekViewIndex === 1) ? this.weekYearTwo : this.weekYearThree);
              this.selectMonth =
                ((this.oldWeekViewIndex === 0) ? this.weekMonthOne :
                  ((this.oldWeekViewIndex === 1) ? this.weekMonthTwo : this.weekMonthThree));
              /**
               * TODO: 高性能知识点: 左右滑动切换周时，每次切换只更新一周的数据，以优化周日历左右切换时的性能。
               */
              // 右滑切换周
              if (IS_RIGHT_SLIDE) {
                if (targetIndex === 0) {
                  // 记录当前切换后的周
                  this.currentShowWeekNum = this.weekNumOne;
                  // swiper索引右滑到0时，修改swiper索引2的周为当前周（索引0）的上一周。
                  this.weekNumThree = this.currentShowWeekNum - 1;
                } else if (targetIndex === 1) {
                  this.currentShowWeekNum = this.weekNumTwo;
                  // swiper索引右滑到1时，修改swiper索引0的周为当前周（索引1）的上一周。
                  this.weekNumOne = this.currentShowWeekNum - 1;
                } else if (targetIndex === 2) {
                  this.currentShowWeekNum = this.weekNumThree;
                  // swiper索引右滑到2时，修改swiper索引1的周为当前周（索引2）的上一周。
                  this.weekNumTwo = this.currentShowWeekNum - 1;
                }
              } else {
                // 左滑切换周
                if (targetIndex === 0) {
                  this.currentShowWeekNum = this.weekNumOne;
                  // swiper索引左滑到0时，修改swiper索引1的周为当前周（索引0）的下一周。
                  this.weekNumTwo = this.currentShowWeekNum + 1;
                } else if (targetIndex === 1) {
                  this.currentShowWeekNum = this.weekNumTwo;
                  // swiper索引左滑到1时，修改swiper索引2的周为当前周（索引1）的下一周。
                  this.weekNumThree = this.currentShowWeekNum + 1;
                } else if (targetIndex === 2) {
                  this.currentShowWeekNum = this.weekNumThree;
                  // swiper索引右滑到2时，修改swiper索引0的周为当前周（索引2）的下一周。
                  this.weekNumOne = this.currentShowWeekNum + 1;
                }
              }
            })
          }
          .width($r('app.string.calendar_switch_full_size'))
          .height($r('app.string.calendar_switch_full_size'))
        }
      }
      .layoutWeight(LAYOUT_WEIGHT)
      .scrollable(false)
    }
    .width($r('app.string.calendar_switch_full_size'))
    .height($r('app.string.calendar_switch_full_size'))
    .padding($r('app.integer.calendar_switch_size_fifteen'))
    .focusable(false) // 避免SegmentButton组件在Navigator路由页面中获焦显示多余的选中框
  }
}
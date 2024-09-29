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
import { CalendarStateType, CalendarData, DayInfo } from '../model/CalendarModel'; // 日历参数配置
import Constants from '../constant/Constants'; // 常量类
import { display } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { TimeUtils } from '../utils/TimeUtils';
import { AppRouter } from '@ohos/dynamicsrouter';

/**
 * 实现步骤
 * 1.自定义日历组件CustomCalendar。这里参考[日历三方库@xsqd/calendar](https://ohpm.openharmony.cn/#/cn/detail/@xsqd%2Fcalendar)
 * 的部分源码使用两个ForEach循环实现日历的月视图和周视图的日期布局效果。通过CalendarStateType条件渲染对应的月视图或周视图。年视图使用Canvas绘
 * 制显示年视图中每个月。使用OffscreenCanvasRenderingContext2D在Canvas上进行离屏绘制（主要使用fillText绘制月份，星期，日期等文本数据），
 * 它会将需要绘制的内容先绘制在缓存区，然后使用transferToImageBitmap将其转换成图片，一次性绘制到canvas上，以加快绘制速度。
 * 2.为了实现年视图、月视图、周视图的左右切换年、月、周的效果，通过在Swiper里分别使用三个自定义日历组件CustomCalendar实现。以月视图为例，Swiper
 * 中索引0，1，2分别对应上个月，本月，下个月份的数据，通过yearMonthInfo进行指定。年视图和周视图也类似，这里不再赘述。
 * 3.年视图、月视图、周视图都是根据Swiper的onAnimationStart事件（切换动画开始时触发该回调）进行年、月、周的切换。以月视图为例，通过oldMonthViewIndex
 * 存储上一次的Swiper索引值，然后跟本次切换的索引进行比较，来识别月份是左滑还是右滑。然后根据当前切换后的索引值去刷新所需的月份。例如，假设swiper索
 * 引0（7月），swiper索引1（8月），swiper索引2（9月），当前Swiper显示的索引为1。当Swiper右滑从索引1（8月）切换到索引0（7月）时，需要把Swiper
 * 里索引2（9月）的月份更新为6月的数据。年视图和周视图也是类似的逻辑，这里不再赘述。
 * 4.年视图、月视图、周视图之间的切换通过changeIndex控制Tabs切换到指定页签。从周视图切换到月视图时，月视图需要刷新的月份数据根据目前选中的日期
 * currentSelectDay中的年月信息设置CustomCalendar的yearMonthInfo，然后通过触发yearMonthInfo的updateMonthViewData监听进行月份数据刷
 * 新（getMonthViewData）。从月视图切换到周视图时，周视图需要刷新的周数据，也是根据目前选中的日期currentSelectDay中的年月日信息。通过计算选
 * 中日期到今天相差几周，来计算需要传入CustomCalendar的weekNum，触发updateWeekData监听，进行周数据刷新（getWeekViewData）。在年视图中点
 * 击某个月，会根据点击的月份调用updateFromYearViewToMonthView切换到对应月份的月视图。从月视图或周视图切换到年视图，是根据选中日期所在的年份
 * 进行对应年份的年视图切换。
 */

const TAG: string = 'CalendarSwitch';

@AppRouter({ name: "calendarswitch/CalendarSwitch" })
@Component
export struct CalendarSwitch {
  @State swiperYearIndex: number = 1; // 年视图中当前在swiper中显示的子组件的索引值。
  @State swiperMonthIndex: number = 1; // 月视图中当前在swiper中显示的子组件的索引值。
  @State swiperWeekIndex: number = 1; // 周视图中当前在swiper中显示的子组件的索引值。
  // 当前选中的日期（年月日）。初始值默认为今天
  @State @Watch('onSelectDayChange') currentSelectDay: DayInfo =
    new DayInfo(new Date().getFullYear(), new Date().getMonth() + 1, new Date().getDate(), 0);
  // 用于控制周视图每个CustomCalendar指定显示哪一周的数据
  @State weekNumOne: number = -1; // 上一周
  @State weekNumTwo: number = 0; // 本周
  @State weekNumThree: number = 1; // 下一周
  @State weekNumDefault: number = 0; // 默认本周
  // 用于在yearMonthTitle上显示年月信息
  @State selectMonth: number = 0;
  @State selectYear: number = 0;
  // 设置日历年月信息。格式'2024-9'
  @State lastYear: string = '';
  @State currentYear: string = '';
  @State nextYear: string = '';
  @State lastYearMonth: string = '';
  @State currentYearMonth: string = '';
  @State nextYearMonth: string = '';
  @State weekYearMonth: string = new Date().getFullYear() + '-' + (new Date().getMonth() + 1);
  @State currentShowYear: number = 0; // 记录当前日历显示的年份
  @State currentShowMonth: number = 0; // 记录当前日历显示的月份
  @State currentShowWeekNum: number = 0; // 记录当前日历显示的周
  @State oldYearViewIndex: number = 1; // 年视图swiper中当前显示的子组件索引
  @State oldMonthViewIndex: number = 1; // 月视图swiper中当前显示的子组件索引
  @State oldWeekViewIndex: number = 1; // 周视图swiper中当前显示的子组件索引
  @State isSwitchYear: boolean = false; // 是否涉及年视图切换
  @State screenWidth: number = 0; // 屏幕宽度
  @State currentIndex: number = 1; // 当前选中的自定义分段按钮
  @State indicatorLeftMargin: number = 0; // 自定义分段按钮左侧边距
  @State indicatorWidth: number = 0; // 自定义分段按钮白色滑块宽度
  @State tabSelectedIndexes: number = 1; // 记录分段按钮切换的index。如果切换到年视图，隐藏年月信息标题中月份信息
  private animationDuration: number = 300; // 自定义分段按钮滑动动画时长
  private textInfos: [number, number][] = []; // 自定义分段按钮动画位置信息
  private isStartAnimateTo: boolean = false; // 自定义分段按钮动画标志位
  private tabController: TabsController = new TabsController();
  // 用于记录周视图每个CustomCalendar第一天（周日）的年月信息
  private weekYearOne: number = 0;
  private weekYearTwo: number = 0;
  private weekYearThree: number = 0;
  private weekMonthOne: number = 0;
  private weekMonthTwo: number = 0;
  private weekMonthThree: number = 0;

  /**
   * 自定义分段按钮项
   * @param index
   * @param name
   */
  @Builder
  customSegmentButtonItem(index: number, name: string) {
    Column() {
      Text(name)
        .width(Constants.CUSTOM_SEGMENT_Button_MONTH_WIDTH)
        .textAlign(TextAlign.Center)
        .height($r('app.integer.calendar_switch_size_thirty_five'))
        .fontSize($r('app.integer.calendar_switch_size_fourteen'))
        .fontColor(this.currentIndex === index ? Color.Black :
        $r('app.color.calendar_switch_segment_button_font_color'))
        .fontWeight(this.currentIndex === index ? Constants.FONT_WEIGHT_FIVE_HUNDRED :
        Constants.FONT_WEIGHT_FOUR_HUNDRED)
        .id(index.toString())
        .onAreaChange((oldValue: Area, newValue: Area) => {
          this.textInfos[index] = [newValue.globalPosition.x as number, newValue.width as number];
          if (this.currentIndex === index && !this.isStartAnimateTo) {
            this.indicatorLeftMargin = this.textInfos[index][0];
            this.indicatorWidth = this.textInfos[index][1];
          }
        })
    }
    .width($r('app.string.calendar_switch_full_size'))
    .height($r('app.integer.calendar_switch_size_thirty_five'))
    .layoutWeight(Constants.LAYOUT_WEIGHT)
    .onClick(() => {
      if (index === this.tabSelectedIndexes) {
        // 点击同一个自定义分段按钮项，不做切换，避免冗余操作
        return;
      }
      this.tabSelectedIndexes = index;
      this.tabController.changeIndex(index);
      // 从月视图或周视图切换到年视图时，隐藏星期weeks
      if (this.tabSelectedIndexes === CalendarStateType.YEAR) {
        this.isSwitchYear = true;
      }
      // 根据选中的日期，刷新年月信息yearMonthTitle。
      this.selectMonth = this.currentSelectDay.month;
      this.selectYear = this.currentSelectDay.year;
      if (this.tabSelectedIndexes === CalendarStateType.MONTH) {
        // 切到月视图
        // 月视图swiper索引重置
        this.swiperMonthIndex = 1;
        this.oldMonthViewIndex = 1;
        // 刷新年月数据
        this.currentShowYear = this.currentSelectDay.year;
        this.currentShowMonth = this.currentSelectDay.month;
        this.currentYearMonth = this.currentSelectDay.year + '-' + this.currentSelectDay.month;
        this.lastYearMonth =
          ((this.currentSelectDay.month - 1 < 1) ? this.currentSelectDay.year - 1 : this.currentSelectDay.year) + '-' +
            ((this.currentSelectDay.month - 1 < 1) ? 12 : this.currentSelectDay.month - 1);
        this.nextYearMonth =
          ((this.currentSelectDay.month + 1 > 12) ? this.currentSelectDay.year + 1 : this.currentSelectDay.year) + '-' +
            ((this.currentSelectDay.month + 1 > 12) ? 1 : this.currentSelectDay.month + 1);
      } else if (this.tabSelectedIndexes === CalendarStateType.WEEK) {
        // 切到周视图
        // 周视图swiper索引重置
        this.swiperWeekIndex = 1;
        this.oldWeekViewIndex = 1;
        const SELECT_DAY =
          new Date(this.currentSelectDay.year, this.currentSelectDay.month - 1, this.currentSelectDay.date);
        // 计算目前选中的日期selectDay距离今天相差的周数
        const WEEKS_BETWEEN = this.weeksBetweenDates(SELECT_DAY);
        this.weekNumOne = WEEKS_BETWEEN - 1; // 设置上一周
        this.weekNumTwo = WEEKS_BETWEEN; // 设置本周
        this.weekNumThree = WEEKS_BETWEEN + 1; // 设置下一周
      } else if (this.tabSelectedIndexes === CalendarStateType.YEAR) {
        if (this.currentSelectDay.year.toString() === this.currentYear && this.swiperYearIndex === 1) {
          return;
        }
        this.swiperYearIndex = 1;
        this.oldYearViewIndex = 1;
        // 刷新年视图数据
        this.currentYear = this.currentSelectDay.year.toString();
        this.lastYear = (this.currentSelectDay.year - 1).toString();
        this.nextYear = (this.currentSelectDay.year + 1).toString();
      }
    })
  }

  /**
   * 自定义分段按钮
   */
  @Builder
  customSegmentButton() {
    Stack({ alignContent: Alignment.TopStart }) {
      Row() {
      }
      .width($r('app.string.calendar_switch_full_size'))
      .height($r('app.integer.calendar_switch_size_thirty_five'))
      .backgroundColor($r('app.color.calendar_switch_segment_button_row_bgcolor'))
      .borderRadius($r('app.integer.calendar_switch_border_radius'))
      .layoutWeight(Constants.LAYOUT_WEIGHT_THREE)

      Column() {
        Row() {
        }
        .borderRadius($r('app.integer.calendar_switch_border_radius'))
        .height($r('app.string.calendar_switch_full_size'))
        .width(this.screenWidth / 3 - Constants.PADDING)
        .backgroundColor(Color.White)
      }
      .height($r('app.integer.calendar_switch_size_thirty_five'))
      .width(this.indicatorWidth)
      .margin({ left: this.indicatorLeftMargin - Constants.PADDING })
      .padding({
        top: $r('app.integer.calendar_switch_size_three'),
        bottom: $r('app.integer.calendar_switch_size_three')
      })

      Row() {
        this.customSegmentButtonItem(CalendarStateType.YEAR, '年')
        this.customSegmentButtonItem(CalendarStateType.MONTH, '月')
        this.customSegmentButtonItem(CalendarStateType.WEEK, '周')
      }
      .width($r('app.string.calendar_switch_full_size'))
      .height($r('app.integer.calendar_switch_size_thirty_five'))
      .backgroundColor(Color.Transparent)
      .borderRadius($r('app.integer.calendar_switch_border_radius'))
      .layoutWeight(Constants.LAYOUT_WEIGHT_THREE)
    }
    .width($r('app.string.calendar_switch_full_size'))
    .height($r('app.integer.calendar_switch_size_thirty_five'))
    .margin({ bottom: $r('app.integer.calendar_switch_margin_size_twelve') })
  }

  /**
   * 监听选中日期改变时，刷新年月显示
   */
  onSelectDayChange() {
    // 如果月视图或者周视图中选中日期的所在年份有改变，刷新年视图数据，避免切换年视图时再去加载年视图数据造成卡顿。
    if (Number(this.currentYear.split('-')[0]) !== this.currentSelectDay.year) {
      // 年视图swiper索引重置为1
      this.swiperYearIndex = 1;
      this.oldYearViewIndex = 1;
      // 刷新年月数据，会同步刷新年视图数据
      this.currentYear = this.currentSelectDay.year.toString();
      this.lastYear = (this.currentSelectDay.year - 1).toString();
      this.nextYear = (this.currentSelectDay.year + 1).toString();
    }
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
        this.currentYearMonth = this.getNextYear() + '-' + this.getNextMonth();
        this.nextYearMonth = this.getLastYear() + '-' + this.getLastMonth();
      } else if (this.oldMonthViewIndex === 1) {
        // 月视图当前swiper显示的是索引1，则刷新索引0和2的月份
        this.lastYearMonth = this.getLastYear() + '-' + this.getLastMonth();
        this.nextYearMonth = this.getNextYear() + '-' + this.getNextMonth();
      } else if (this.oldMonthViewIndex === 2) {
        // 月视图当前swiper显示的是索引2，则刷新索引0和1的月份
        this.lastYearMonth = this.getNextYear() + '-' + this.getNextMonth();
        this.currentYearMonth = this.getLastYear() + '-' + this.getLastMonth();
      }
    } else if (this.currentSelectDay.week === 1) {
      // 月视图中如果点击了下个月的日期，即切换到下个月，类似左滑切换月份，只是swiper索引不变，所以需要刷新两个月
      if (this.oldMonthViewIndex === 0) {
        //刷新索引1和2
        this.currentYearMonth = this.getNextYear() + '-' + this.getNextMonth();
        this.nextYearMonth = this.getLastYear() + '-' + this.getLastMonth();
      } else if (this.oldMonthViewIndex === 1) {
        //刷新索引0和2
        this.lastYearMonth = this.getLastYear() + '-' + this.getLastMonth();
        this.nextYearMonth = this.getNextYear() + '-' + this.getNextMonth();
      } else if (this.oldMonthViewIndex === 2) {
        //刷新索引0和1
        this.lastYearMonth = this.getNextYear() + '-' + this.getNextMonth();
        this.currentYearMonth = this.getLastYear() + '-' + this.getLastMonth();
      }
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

  /**
   * 获取自定义分段按钮偏移量
   */
  getCurrentIndicatorInfo(index: number, event: TabsAnimationEvent): Record<string, number> {
    let nextIndex = index;
    if (index > 0 && event.currentOffset > 0) {
      nextIndex--;
    } else if (index < 3 && event.currentOffset < 0) {
      nextIndex++;
    }
    let indexInfo = this.textInfos[index];
    let nextIndexInfo = this.textInfos[nextIndex];
    let currentLeft = indexInfo[0] + (nextIndexInfo[0] - indexInfo[0]);
    let currentWidth = indexInfo[1] + (nextIndexInfo[1] - indexInfo[1]);
    return { 'left': currentLeft, 'width': currentWidth };
  }

  /**
   * 自定义分段按钮切换动画
   */
  startAnimateTo(duration: number, leftMargin: number, width: number) {
    this.isStartAnimateTo = true;
    animateTo({
      duration: duration, // 动画时长
      curve: Curve.Linear, // 动画曲线
      iterations: 1, // 播放次数
      playMode: PlayMode.Normal, // 动画模式
      onFinish: () => {
        this.isStartAnimateTo = false;
      }
    }, () => {
      this.indicatorLeftMargin = leftMargin;
      this.indicatorWidth = width;
    })
  }

  /**
   * 在年视图上点击月份后切换到月视图，并在月视图显示点击的月份数据
   */
  updateFromYearViewToMonthView(item: CalendarData) {
    // 切到月视图
    this.tabController.changeIndex(1);
    // 月视图swiper索引重置为1
    this.swiperMonthIndex = 1;
    this.oldMonthViewIndex = 1;
    this.currentYearMonth = item.year + '-' + item.month;
    this.selectMonth = item.month;
    this.selectYear = item.year;
    // 刷新年月数据
    this.currentShowMonth = item.month;
    this.currentShowYear = item.year;
    this.lastYearMonth =
      ((item.month - 1 < 1) ? item.year - 1 : item.year) + '-' + ((item.month - 1 < 1) ? 12 : item.month - 1);
    this.nextYearMonth =
      ((item.month + 1 > 12) ? item.year + 1 : item.year) + '-' + ((item.month + 1 > 12) ? 1 : item.month + 1);
  }

  aboutToAppear() {
    // 获取屏幕宽度
    this.screenWidth = px2vp(display.getDefaultDisplaySync().width);
    // 初始化自定义分段按钮白色滑块的位置，本案例默认首次加载显示月视图。由于onAreaChange获取indicatorLeftMargin有延迟，首次加载会出现白色滑块跳变，所以这里计算indicatorLeftMargin的初始位置。
    this.indicatorLeftMargin = this.screenWidth / 2 - Constants.CUSTOM_SEGMENT_Button_MONTH_WIDTH / 2;
    // 初始化日历相关年月日信息
    this.currentShowMonth = new Date().getMonth() + 1;
    this.currentShowYear = new Date().getFullYear();
    this.selectMonth = this.currentShowMonth;
    this.selectYear = this.currentShowYear;
    this.currentYearMonth = this.currentShowYear + '-' + this.currentShowMonth;
    this.lastYearMonth = this.getLastYear() + '-' + this.getLastMonth();
    this.nextYearMonth = this.getNextYear() + '-' + this.getNextMonth();
    this.currentYear = new Date().getFullYear().toString();
    this.lastYear = (new Date().getFullYear() - 1).toString();
    this.nextYear = (new Date().getFullYear() + 1).toString();
  }

  /**
   * 年月信息标题。显示当前月视图或周视图的年月信息。如果选中了日期，则优先根据选中日期显示年月信息。
   */
  @Builder
  yearMonthTitle() {
    Row() {
      // 年视图只显示年，月视图，周视图显示年月
      Text(`${this.selectYear}年 ${this.tabSelectedIndexes === CalendarStateType.YEAR ? '' :
      Constants.MONTHS[this.selectMonth-1]}`).fontSize(16)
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
      }, (text: string) => text)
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
      // 自定义分段按钮
      this.customSegmentButton()
      if (!this.isSwitchYear) {
        // 星期
        this.weeks()
      }
      Tabs({ barPosition: BarPosition.End, index: CalendarStateType.MONTH, controller: this.tabController }) {
        // 年视图
        TabContent() {
          Column() {
            Swiper() {
              CustomCalendar({
                currentSelectDay: this.currentSelectDay, // 必选项。选中的日期（年月日）
                yearMonthInfo: this.lastYear, // 必选项。设置日历年月信息
                weekNum: this.weekNumDefault, // 必选项。仅用于周视图，weekNum需要使用@Link。月视图没有实际作用。
                CalendarType: {
                  calendarStateType: CalendarStateType.YEAR // 年视图必选项。设置为年视图。
                },
                onClickMonthInYearView: (item: CalendarData) => {
                  // 年视图必选项。点击年视图上某个月后会切换到对应月的月视图
                  this.updateFromYearViewToMonthView(item);
                }
              })

              CustomCalendar({
                currentSelectDay: this.currentSelectDay,
                yearMonthInfo: this.currentYear,
                weekNum: this.weekNumDefault,
                CalendarType: {
                  calendarStateType: CalendarStateType.YEAR
                },
                onClickMonthInYearView: (item: CalendarData) => {
                  this.updateFromYearViewToMonthView(item);
                }
              })

              CustomCalendar({
                currentSelectDay: this.currentSelectDay,
                yearMonthInfo: this.nextYear,
                weekNum: this.weekNumDefault,
                CalendarType: {
                  calendarStateType: CalendarStateType.YEAR // 年视图必选项。设置为年视图。
                },
                onClickMonthInYearView: (item: CalendarData) => {
                  this.updateFromYearViewToMonthView(item);
                }
              })
            }
            .indicator(false)
            .loop(true)
            .index($$this.swiperYearIndex)
            .onAnimationStart((index: number, targetIndex: number, extraInfo: SwiperAnimationEvent) => {
              // TODO 知识点：年视图，月视图和周视图都是根据Swiper的onAnimationStart事件（切换动画开始时触发该回调）进行年，月或周的切换。以月视图为例，通过oldMonthViewIndex存储上一次的Swiper索引值，然后跟本次切换的索引进行比较，来识别月份是左滑还是右滑。然后根据当前切换后的索引值去刷新所需的月份。例如，假设swiper索引0（7月），swiper索引1（8月），swiper索引2（9月），当前Swiper显示的索引为1。当Swiper右滑从索引1（8月）切换到索引0（7月）时，需要把Swiper里索引2（9月）的月份更新为6月的数据。年视图和周视图的onAnimationStart也是类似处理逻辑，这里不再赘述。
              if (this.oldYearViewIndex === targetIndex) {
                return;
              }
              // 判断是否右滑切换年
              const IS_RIGHT_SLIDE: boolean =
                (this.oldYearViewIndex === 1 && targetIndex === 0) ||
                  (this.oldYearViewIndex === 0 && targetIndex === 2) ||
                  (this.oldYearViewIndex === 2 && targetIndex === 1);
              this.oldYearViewIndex = targetIndex;
              // TODO: 高性能知识点: 左右滑动切换年时，每次切换年只更新一年数据，以优化年视图左右切换时的性能。月视图和周视图也类似，这里不再赘述。
              // 右滑切换年
              if (IS_RIGHT_SLIDE) {
                // 将当前年设置为原来的上一年
                this.currentShowYear = this.currentShowYear - 1;
                // 刷新年信息yearMonthTitle
                this.selectYear = this.currentShowYear;
                if (targetIndex === 0) {
                  // swiper索引右滑到0时，修改swiper索引2的年为当前年（索引0）的上一年。比如，假设swiper索引0（2023年），swiper索引1（2024年），swiper索引2（2025年）。当右滑切换到索引0（2023年）时，需要把索引2（2025年）改成2022年。
                  this.nextYear = (this.currentShowYear - 1).toString();
                } else if (targetIndex === 1) {
                  // swiper索引右滑到1时，修改swiper索引0的年为当前年（索引1）的上一年。
                  this.lastYear = (this.currentShowYear - 1).toString();
                } else if (targetIndex === 2) {
                  // swiper索引右滑到2时，修改swiper索引1的年为当前年（索引2）的上一年。
                  this.currentYear = (this.currentShowYear - 1).toString();
                }
              } else {
                // 左滑切换年
                // 将当前年设置为原来的下一年
                this.currentShowYear = this.currentShowYear + 1;
                // 刷新年信息yearMonthTitle
                this.selectYear = this.currentShowYear;
                if (targetIndex === 0) {
                  // swiper索引左滑到0时，修改swiper索引1的年为当前年（索引0）的下一年。
                  this.currentYear = (this.currentShowYear + 1).toString();
                } else if (targetIndex === 1) {
                  // swiper索引左滑到1时，修改swiper索引2的年为当前年（索引1）的下一年。
                  this.nextYear = (this.currentShowYear + 1).toString();
                } else if (targetIndex === 2) {
                  // swiper索引左滑到2时，修改swiper索引0的年为当前年（索引2）的下一年。
                  this.lastYear = (this.currentShowYear + 1).toString();
                }
              }
            })
          }
          .width($r('app.string.calendar_switch_full_size'))
          .height($r('app.string.calendar_switch_full_size'))
        }

        // 月视图
        TabContent() {
          Column() {
            if (this.isSwitchYear) {
              // 星期
              this.weeks()
            }
            Swiper() {
              CustomCalendar({
                currentSelectDay: this.currentSelectDay, // 必选项。选中的日期（年月日）
                yearMonthInfo: this.lastYearMonth, // 必选项。设置日历年月信息
                weekNum: this.weekNumDefault, // 必选项。仅用于周视图，weekNum需要使用@Link。月视图没有实际作用。
                CalendarType: {
                  calendarStateType: CalendarStateType.MONTH, // 月视图必选项。设置为月视图。
                },
                onCalendarClick: (item: CalendarData) => {
                  // 可选项。日期点击监听
                  hilog.info(0x0000, TAG, `day: ${JSON.stringify(item)}`);
                },
                CalendarStyle: {
                  textScaling: Constants.TEXT_SCALE, // 可选项。公历，农历文字缩放比例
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
                CalendarType: {
                  calendarStateType: CalendarStateType.MONTH, // 月视图必选项。设置为月视图。
                },
                onCalendarClick: (item: CalendarData) => {
                  hilog.info(0x0000, TAG, `day: ${JSON.stringify(item)}`);
                },
                CalendarStyle: {
                  textScaling: Constants.TEXT_SCALE,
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
                CalendarType: {
                  calendarStateType: CalendarStateType.MONTH, // 月视图必选项。设置为月视图。
                },
                onCalendarClick: (item: CalendarData) => {
                  hilog.info(0x0000, TAG, `day: ${JSON.stringify(item)}`);
                },
                CalendarStyle: {
                  textScaling: Constants.TEXT_SCALE,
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
              if (this.oldMonthViewIndex === targetIndex) {
                return;
              }
              // 判断是否右滑切换月份
              const IS_RIGHT_SLIDE: boolean =
                (this.oldMonthViewIndex === 1 && targetIndex === 0) ||
                  (this.oldMonthViewIndex === 0 && targetIndex === 2) ||
                  (this.oldMonthViewIndex === 2 && targetIndex === 1);
              this.oldMonthViewIndex = targetIndex;
              // 右滑切换月份
              if (IS_RIGHT_SLIDE) {
                if (targetIndex === 0) {
                  // swiper索引右滑到0时，修改swiper索引2的月份为当前月份（索引0）的上一个月。比如，假设swiper索引0（7月），swiper索引1（8月），swiper索引2（9月）。当右滑切换到索引0（7月）时，需要把索引2（9月）的月份改成6月。
                  this.setMonthViewRightSlide();
                  // 修改swiper索引2的月份为当前月份（索引0）的上一个月
                  this.nextYearMonth = this.getLastYear() + '-' + this.getLastMonth();
                } else if (targetIndex === 1) {
                  // swiper索引右滑到1时，修改swiper索引0的月份为当前月份（索引1）的上一个月。
                  this.setMonthViewRightSlide();
                  this.lastYearMonth = this.getLastYear() + '-' + this.getLastMonth();
                } else if (targetIndex === 2) {
                  // swiper索引右滑到2时，修改swiper索引1的月份为当前月份（索引2）的上一个月。
                  this.setMonthViewRightSlide();
                  this.currentYearMonth = this.getLastYear() + '-' + this.getLastMonth();
                }
              } else {
                // 左滑切换月份
                if (targetIndex === 0) {
                  // swiper索引左滑到0时，修改swiper索引1的月份为当前月份（索引0）的下一个月。
                  this.setMonthViewLeftSlide();
                  this.currentYearMonth = this.getNextYear() + '-' + this.getNextMonth();
                } else if (targetIndex === 1) {
                  // swiper索引左滑到1时，修改swiper索引2的月份为当前月份（索引1）的下一个月。
                  this.setMonthViewLeftSlide();
                  this.nextYearMonth = this.getNextYear() + '-' + this.getNextMonth();
                } else if (targetIndex === 2) {
                  // swiper索引左滑到2时，修改swiper索引0的月份为当前月份（索引2）的下一个月。
                  this.setMonthViewLeftSlide();
                  this.lastYearMonth = this.getNextYear() + '-' + this.getNextMonth();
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
            if (this.isSwitchYear) {
              // 星期
              this.weeks()
            }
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
      .animationDuration(this.animationDuration)
      .onAnimationStart((index: number, targetIndex: number, event: TabsAnimationEvent) => {
        // 点击年视图中的月，切换到月视图时，显示顶部标题中的月份信息
        if (index === CalendarStateType.YEAR && targetIndex === CalendarStateType.MONTH) {
          this.tabSelectedIndexes = CalendarStateType.MONTH;
        }
        // 切换动画开始时触发该回调。白色滑块跟着页面一起滑动。
        this.currentIndex = targetIndex;
        this.startAnimateTo(this.animationDuration, this.textInfos[targetIndex][0], this.textInfos[targetIndex][1]);
      })
      .onAnimationEnd((index: number, event: TabsAnimationEvent) => {
        // 切换动画结束时触发该回调。下划线动画停止。
        let currentIndicatorInfo = this.getCurrentIndicatorInfo(index, event);
        this.startAnimateTo(Constants.DEFAULT, currentIndicatorInfo.left, currentIndicatorInfo.width);
        // 切换动画结束时更新星期
        if (index === CalendarStateType.MONTH || index === CalendarStateType.WEEK) {
          this.isSwitchYear = false;
        }
      })
      .onAppear(() => {
        // TODO: 高性能知识点: 组件挂载显示后触发此回调,用于预加载年视图数据，避免首次切换到年视图时出现卡顿问题
        this.tabController.preloadItems([0]);
      })
      .layoutWeight(Constants.LAYOUT_WEIGHT)
      .scrollable(false)
      .barHeight($r('app.integer.calendar_switch_zero'))
    }
    .width($r('app.string.calendar_switch_full_size'))
    .height($r('app.string.calendar_switch_full_size'))
    .padding(Constants.PADDING)
  }
}
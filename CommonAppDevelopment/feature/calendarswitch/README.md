# 日历切换案例

### 介绍

本示例介绍使用Swiper实现自定义日历年视图、月视图、周视图左右滑动切换年、月、周的效果。同时使用Tabs实现年视图、月视图、周视图之间的切换效果。

### 效果图预览

![](../../product/entry/src/main/resources/base/media/calendar_switch.gif)

**使用说明**

1. 进入页面，在月视图上手指往右滑动，可切换到上个月，往左滑动可切换到下个月。

2. 在月视图上点击非当日日期，日期上显示绿色边框选中效果。选中当日日期，当日日期显示为红底白字。

3. 月视图上点击非当月的日期，可切换到对应月，同时日期显示选中效果。

4. 点击“周”按钮，可从月视图切换到周视图，周视图展示的周信息根据月视图之前选中的日期进行跳转。

5. 周视图左右滑动可切换下一周和上一周。

6. 周视图上选中日期后，点击“月”按钮，可从周视图切换到月视图，月视图展示的月份信息根据周视图之前选中的日期进行月份跳转。

7. 周视图切换时，默认根据周视图中第一天的年月信息刷新页面顶部的“xxxx年x月”数据。手动点击周视图日期时，则根据选中的年月信息刷新数据。

8. 点击“年”按钮，可从月视图或周视图切换到年视图，年视图展示的年数据根据月视图或周视图之前选中的日期（不选默认今天）所在年份显示对应的年视图数据。

9. 年视图左右滑动可切换下一年和上一年。

10. 点击年视图上某个月，会自动切换并显示对应月份的月视图。

11. 点击“月”或“周”按钮从年视图切换到月视图或周视图，会根据之前月视图或周视图选中的日期切换到对应月或周。

### 实现思路

1. 自定义日历组件CustomCalendar。这里参考[日历三方库@xsqd/calendar](https://ohpm.openharmony.cn/#/cn/detail/@xsqd%2Fcalendar)的部分源码使用两个ForEach循环实现日历的月视图和周视图的日期布局效果。通过CalendarStateType条件渲染对应的月视图或周视图。年视图使用Canvas绘制显示年视图中每个月。使用OffscreenCanvasRenderingContext2D在Canvas上进行离屏绘制（主要使用fillText绘制月份，星期，日期等文本数据），它会将需要绘制的内容先绘制在缓存区，然后使用transferToImageBitmap将其转换成图片，一次性绘制到canvas上，以加快绘制速度。源码参考[CustomCalendar.ets](./src/main/ets/view/CustomCalendar.ets)。

```typescript
@Builder
yearView() {
  Grid() {
    ForEach(this.yearViewList, (monthItem: OffscreenCanvas) => {
      GridItem() {
        Canvas(monthItem.context)
          .onReady(() => {
            // 绘制年视图中一个月的数据
            // ...
            // 画月
            monthItem.offContext.fillText(Constants.MONTHS[monthItem.month-1], Constants.YEAR_VIEW_INIT_THREE, Constants.YEAR_VIEW_MONTH_HEIGHT);
            // 画星期
            monthItem.offContext.fillText(Constants.WEEKS[i], horizontalOffset, Constants.YEAR_VIEW_WEEK_HEIGHT);
            // 画日期
            monthItem.offContext.fillText(dayIndex.toString(), horizontalOffset, verticalOffset);
            // ...
            // 从OffscreenCanvas组件中最近渲染的图像创建一个ImageBitmap对象
            const IMAGE = monthItem.offContext.transferToImageBitmap();
            // 显示给定的ImageBitmap对象
            monthItem.context.transferFromImageBitmap(IMAGE);
          })
      }
    }, (monthItem: OffscreenCanvas) => monthItem.year + '' + monthItem.month)
  }
}
// ...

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
```

2. 为了实现年视图、月视图、周视图的左右切换年、月、周的效果，通过在Swiper里分别使用三个自定义日历组件CustomCalendar实现。以月视图为例，Swiper中索引0，1，2分别对应上个月，本月，下个月份的数据，通过yearMonthInfo进行指定。年视图和周视图也类似，这里不再赘述。源码参考[CalendarSwitch.ets](./src/main/ets/view/CalendarSwitch.ets)。

```typescript
// 月视图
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
```

3. 年视图、月视图、周视图都是根据Swiper的onAnimationStart事件（切换动画开始时触发该回调）进行年、月、周的切换。以月视图为例，通过oldMonthViewIndex存储上一次的Swiper索引值，然后跟本次切换的索引进行比较，来识别月份是左滑还是右滑。然后根据当前切换后的索引值去刷新所需的月份。例如，假设swiper索引0（7月），swiper索引1（8月），swiper索引2（9月），当前Swiper显示的索引为1。当Swiper右滑从索引1（8月）切换到索引0（7月）时，需要把Swiper里索引2（9月）的月份更新为6月的数据。年视图和周视图也是类似的逻辑，这里不再赘述。源码参考[CalendarSwitch.ets](./src/main/ets/view/CalendarSwitch.ets)。

```typescript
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
```

4. 年视图、月视图、周视图之间的切换通过changeIndex控制Tabs切换到指定页签。从周视图切换到月视图时，月视图需要刷新的月份数据根据目前选中的日期currentSelectDay中的年月信息设置CustomCalendar的yearMonthInfo，然后通过触发yearMonthInfo的updateMonthViewData监听进行月份数据刷新（getMonthViewData）。从月视图切换到周视图时，周视图需要刷新的周数据，也是根据目前选中的日期currentSelectDay中的年月日信息。通过计算选中日期到今天相差几周，来计算需要传入CustomCalendar的weekNum，触发updateWeekData监听，进行周数据刷新（getWeekViewData）。在年视图中点击某个月，会根据点击的月份调用updateFromYearViewToMonthView切换到对应月份的月视图。从月视图或周视图切换到年视图，是根据选中日期所在的年份进行对应年份的年视图切换。源码参考[CalendarSwitch.ets](./src/main/ets/view/CalendarSwitch.ets)、[CustomCalendar.ets](./src/main/ets/view/CustomCalendar.ets)。

```typescript
// CalendarSwitch.ets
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

// CustomCalendar.ets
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
```

### 高性能知识点

本示例中月视图左右滑动切换日历月份时，只更新一个月数据。周视图每次切换周时，只更新一周的数据，以优化日历左右切换时的性能。年视图使用Canvas绘制显示年视图中每个月，以减少节点数量，同时使用OffscreenCanvasRenderingContext2D离屏绘制，将需要绘制的内容先绘制在缓存区，然后将其转换成图片，一次性绘制到canvas上，以加快绘制速度。

以下是使用DevEco Studio内置的Profiler中的帧率分析工具Frame抓取本案例性能的相关数据（性能耗时数据因设备版本而异，以实测为准）：

1. 响应时延。在cases工程案例列表中找到本案例模块，使用Frame抓取从点击案例模块到跳转进入案例页面绘制第一帧的耗时。如下图所示，可以看出点击响应时延为13.1ms。

![](./image/calendar_switch_response_latency.png)

2. 完成时延。在cases工程案例列表中找到本案例模块，使用Frame抓取从点击案例模块到跳转案例页面的转场动画结束的耗时，如下图所示，可以看出完成时延为791.9ms。

![](./image/calendar_switch_complete_latency.png)

3. 月视图左右滑动切换月份的帧率，如下图所示，可以看出月视图左右滑动切换月份的帧率为117.9fps。通过RenderFrame（执行GPU绘制）标签可以看出，滑动切换月份过程的平均渲染耗时为2.895ms。

![](./image/calendar_switch_frame_rate_month.png)

4. 周视图左右滑动切换周的帧率，如下图所示，可以看出周视图左右滑动切换周的帧率为119.9fps。通过RenderFrame（执行GPU绘制）标签可以看出，滑动切换周过程的平均渲染耗时为3.797ms。

![](./image/calendar_switch_frame_rate_week.png)

5. 最初年视图方案考虑使用两层Grid嵌套方式实现（外层Grid中放12个GridItem表示12个月，每个GridItem中再嵌套一个Grid，里面的每个GridItem放一个Text显示一个日期，使用的组件节点较多）。年视图左右滑动切换年的帧率，如下图所示，可以看出年视图左右滑动切换年份的帧率为112.8fps。通过RenderFrame（执行GPU绘制）标签可以看出，滑动切换月份过程的平均渲染耗时为8.781ms。

![](./image/calendar_switch_frame_rate_old_year.png)

6. 目前最新方案使用画布实现（使用一个Grid，在Grid里放12个GridItem表示12个月，每个GridItem月里的所有日期使用一个Canvas进行绘制，使用的组件节点相比使用两层Grid嵌套方式要少很多）。年视图左右滑动切换年的帧率，如下图所示，可以看出年视图左右滑动切换年份的帧率为119.8fps。通过RenderFrame（执行GPU绘制）标签可以看出，滑动切换月份过程的平均渲染耗时为3.725ms。

![](./image/calendar_switch_frame_rate_year.png)

### 工程结构&模块类型

```
calendarswitch                               // har类型
|---constant
|   |---Constants.ets                        // 常量定义
|---model
|   |---CalendarModel.ets                    // 日历配置
|   |---OffscreenCanvas.ets                  // 离屏画布类
|---utils
|   |---TimeUtils.ets                        // 日历工具类
|---view
|   |---CalendarSwitch.ets                   // 日历切换页面
|   |---CustomCalendar.ets                   // 自定义日历组件
```

### 模块依赖

本示例依赖路由模块来[注册路由](../routermodule/src/main/ets/router/DynamicsRouter.ets)。

### 参考资料

[日历三方库@xsqd/calendar](https://ohpm.openharmony.cn/#/cn/detail/@xsqd%2Fcalendar)

[国际化-I18n](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/js-apis-i18n-V5#i18nisrtl)

[离屏绘制](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-offscreencanvasrenderingcontext2d-V5)

[Canvas](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-components-canvas-canvas-V5)
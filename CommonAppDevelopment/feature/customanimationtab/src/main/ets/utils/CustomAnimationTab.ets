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

import { ComponentUtils } from '@kit.ArkUI';
import { CommonConstants } from '../common/CommonConstants';
import { AnimationAttribute } from '../model/AnimationAttribute';
import { BaseInterface } from '../model/BaseInterface';
import { ComponentFactory } from '../model/ComponentFactory';
import { CustomAnimationController } from '../model/CustomAniamtionTabController';
import { IndicatorBarAttribute } from '../model/IndicatorBarAttribute';
import { TabBarAttribute } from '../model/TabBarAttribute';
import { TabBarItemInterface } from '../model/TabBarItemInterface';
import { TabInfo } from '../model/TabInfo';

/**
 * 自定义动效Tab
 *
 * @param tabsInfo - tab信息(必需)
 * @param indicatorBarAttribute - 背景条属性(必需)
 * @param tabBarAttribute - 页签条属性(必需)
 * @param animationAttribute - 动效属性(必需)
 * @param tabController - tab控制器(必需)
 * @param scroller - 页签条控制器(必需)
 * @param animationDuration - 页签切换时长
 * @param startIndex - 起始页签索引
 * @param barBackgroundColor - 页签条背景颜色
 * @param gestureAnimation - 手势滑动动效
 * @param autoAnimation - 自动滑动动效
 * @param clickAnimation - 点击页签动效
 * @param getScrollInfo - 获取页签对应的背景条位置以及页签条偏移
 * @since 1.0
 */
@Component
export struct CustomAnimationTab {
  // -------------------对外暴露变量-----------------------
  // tab信息
  tabsInfo?: TabInfo[];
  // 背景条属性
  indicatorBarAttribute?: IndicatorBarAttribute;
  // 页签条属性
  tabBarAttribute?: TabBarAttribute;
  // 动效属性
  @Link animationAttribute: AnimationAttribute;
  // tab控制器
  tabController?: CustomAnimationController;
  // 页签条控制器
  scroller?: Scroller;
  // 页签切换时长
  animationDuration: number = CommonConstants.DEFAULT_ANIMATION_DURATION;
  // 起始页签索引
  startIndex: number = 0;
  // 页签条背景颜色
  barBackgroundColor: ResourceColor = Color.Transparent;
  /**
   * 手势滑动动效
   * @param index - 起始页签索引
   * @param targetIndex - 目标页签索引
   * @param elementsInfo - 页签信息[背景条左端位置, 页签条偏移]
   * @param ratio - 当前手势滑动比例
   * @returns
   */
  gestureAnimation: (index: number, targetIndex: number, elementsInfo: [number, number][], ratio: number) => void =
    (index: number, targetIndex: number, elementsInfo: [number, number][], ratio: number): void => {
      this.animationAttribute!.left = elementsInfo[index][0] + (elementsInfo[targetIndex][0] - elementsInfo[index][0]) * ratio;
      this.scroller!.scrollTo({xOffset: elementsInfo[index][1] + (elementsInfo[targetIndex][1] - elementsInfo[index][1]) * ratio, yOffset: 0});
      this.animationAttribute!.indicatorBarWidth = this.getIndicatorWidth(ratio);
    };
  /**
   * 自动滑动动效
   * @param index - 起始页签索引
   * @param targetIndex - 目标页签索引
   * @param elementsInfo - 页签动效信息[背景条左端位置, 页签条偏移]
   * @param ratio - 当前tab滑动比例
   * @returns
   */
  autoAnimation: (index: number, targetIndex: number, elementsInfo: [number, number][], ratio: number) => void =
    (index: number, targetIndex: number, elementsInfo: [number, number][], ratio: number): void => {
      this.animationAttribute!.left = elementsInfo[index][0] + (elementsInfo[targetIndex][0] - elementsInfo[index][0]) * ratio;
      this.scroller!.scrollTo({
        xOffset: elementsInfo[index][1] + (elementsInfo[targetIndex][1] - elementsInfo[index][1]) * ratio,
        yOffset: 0
      });
      this.animationAttribute!.indicatorBarWidth = this.getIndicatorWidth(ratio);
    };
  /**
   * 点击页签动效
   * @param index - 当前页签索引
   * @param targetIndex - 目标页签索引
   * @param indexInfo - 当前页签信息(center: 页签中心, width: 页签宽度)
   * @param targetIndexInfo - 目标页签信息(center: 页签中心, width: 页签宽度)
   * @param elementsInfo - 页签动效信息[背景条左端位置, 页签条偏移]
   * @returns
   */
  clickAnimation: (index: number, targetIndex: number, indexInfo: Record<string, number>,
    targetIndexInfo: Record<string, number>, elementsInfo: [number, number][]) => void =
    (index: number, targetIndex: number, indexInfo: Record<string, number>,
      targetIndexInfo: Record<string, number>, elementsInfo: [number, number][]): void => {
      // 根据targetIndex页签当前位置获取对应的背景条位置
      this.animationAttribute!.left = targetIndexInfo.center - this.indicatorBarWith / 2;
      this.scroller!.scrollTo({xOffset: elementsInfo[targetIndex][1], yOffset: 0, animation: {duration: this.animationDuration, curve: Curve.Linear}});
    };
  /**
   * 获取页签对应的背景条位置以及页签条偏移
   * @param center - 页签中心点
   * @param width - 页签条宽度
   * @returns: [背景条左端位置, 页签条偏移]
   */
  getScrollInfo: (center: number, width: number) => [number, number] =
    (center: number, width: number): [number, number] => {
      // 获取背景条位置
      let indicatorLeft: number = center - this.indicatorBarWith / 2;
      // TODO: 知识点: 当背景条位置大于默认的背景条最大位置时，选取背景条最大位置作为背景条实际位置
      let finalIndicatorLeft: number = this.maxIndicatorBarLeft >= 0 ? Math.min(indicatorLeft, this.maxIndicatorBarLeft) : indicatorLeft;
      // TODO: 知识点: 背景条产生的多余距离作为页签条滑动距离
      let listOffset: number = indicatorLeft - finalIndicatorLeft;
      // TODO: 知识点: 当页签条偏移大于页签条可偏移量，选取页签条可偏移量作为页签条实际偏移
      let finalListOffset: number = Math.min(listOffset, this.maxListOffset);
      // TODO: 知识点: 页签条多余的偏移作为背景条后续的滑动距离
      finalIndicatorLeft += listOffset - finalListOffset;
      return [finalIndicatorLeft, finalListOffset];
    };

  // --------------------私有属性----------------------------
  @State curIndex: number = 0;
  @State gestureOnBorderOffset: number = 0; // 页签条到达边界后手势继续滑动的距离
  @State factory: ComponentFactory = new ComponentFactory();

  private indicatorBarWith: number = 0;
  private componentUtils: ComponentUtils = this.getUIContext().getComponentUtils();
  private tabsWidth: number = 0;
  private listTouchState: number = 0; // 1：页签条点击事件, 2：页签条滑动事件, 0：else
  private maxListOffset: number = 0; // 页签条最大可偏移长度
  private isReachBorder: boolean = true; // 判断tab是否到达边界
  private elementsInfo: [number, number][] = []; // 页签对应的背景条位置以及页签条偏移
  private isAnimationStart: boolean = false;
  private isInitial: boolean = true;
  private barTitles: string[] = [];
  @BuilderParam private indicatorBar: (index: BaseInterface) => void; // 自定义背景条
  private maxIndicatorBarLeft: number = 0; // 背景条最大偏移(<0: 无上限, >=0: maxIndicatorBarLeft)
  private indicatorBarAlign: VerticalAlign = VerticalAlign.Top; // 背景条垂直布局
  private barItemWidth: Length = 0; // 页签宽度
  private barEdgeEffect: EdgeEffect = EdgeEffect.Spring; // 页签条边缘滑动效果(目前仅支持EdgeEffect.Spring和EdgeEffect.None)
  private barHeight: Length = 0; // 页签条高度
  private scrollable: boolean = true; // 是否可以滚动页签条(等分所有页签宽度，barItemWidth失效)

  aboutToAppear(): void {
    // 加载页面基本数据
    this.tabsInfo!.forEach(info => {
      this.factory.set(info.title, info);
    });

    // 检查参数是否合法
    this.checkNotLegal();

    // 私有变量初始化
    this.curIndex = this.startIndex;
    this.tabsWidth = 0;
    this.listTouchState = 0;
    this.isReachBorder = true;
    this.elementsInfo = []
    this.isAnimationStart = false;
    this.isInitial = true;
    this.barTitles = this.factory.toArray();
    this.maxListOffset = 0;
    this.indicatorBarWith = this.animationAttribute!.indicatorBarWidth;
    this.indicatorBar = this.indicatorBarAttribute!.indicatorBar;
    this.maxIndicatorBarLeft = this.indicatorBarAttribute!.maxIndicatorBarLeft;
    this.indicatorBarAlign = this.indicatorBarAttribute!.barAlign;
    this.barItemWidth = this.tabBarAttribute!.barItemWidth;
    console.log(`barItemWidth: ${this.barItemWidth}`)
    this.barHeight = this.tabBarAttribute!.barHeight;
    this.scrollable = this.tabBarAttribute!.scrollable;
    this.barEdgeEffect = this.tabBarAttribute!.barEdgeEffect;
    if (!this.scrollable) {
      this.barItemWidth = (100 / this.barTitles.length).toString() + "%";
    }
  }


  /**
   * 检查输入参数合法性
   */
  private checkNotLegal(): void {
    if (this.tabsInfo === undefined || this.tabsInfo.length <= 0) {
      throw new Error(`IllegalArgumentException(len: ${this.tabsInfo === undefined ? 0 : this.tabsInfo.length}): tabsInfo cannot be an empty array.`);
    }
    if (this.indicatorBarAttribute === undefined) {
      throw new Error(`IllegalArgumentException(indicatorBarAttribute: ${this.indicatorBarAttribute}): indicatorBarAttribute must be assigned a value.`)
    }
    if (this.tabBarAttribute === undefined) {
      throw new Error(`IllegalArgumentException(tabBarAttribute: ${this.tabBarAttribute}): tabBarAttribute must be assigned a value.`)
    }
    if (this.animationAttribute === undefined) {
      throw new Error(`IllegalArgumentException(animationAttribute: ${this.animationAttribute }): animationAttribute cannot be undefined.`)
    }
    if (this.tabController === undefined) {
      throw new Error(`IllegalArgumentException(tabController: ${this.tabController }): tabController cannot be undefined.`)
    }
    if (this.scroller! === undefined) {
      throw new Error(`IllegalArgumentException(scroller: ${this.scroller! }): scroller cannot be undefined.`)
    }
    if (this.animationDuration <= 0) {
      throw new Error(`IllegalArgumentException(animationDuration: ${this.animationDuration}): animationDuration cannot be less than 0.`);
    }
    if (this.startIndex < 0 || this.startIndex >= this.factory.toArray().length) {
      throw new Error(`IllegalArgumentException(startIndex: ${this.startIndex}): animationDuration must take a value between [0, ${this.factory.toArray().length}].`);
    }
  }

  build() {
    RelativeContainer() {
      // tab
      Swiper(this.tabController) {
        ForEach(this.barTitles, (item: string) => {
          this.factory.getContent(item)?.builder();
          // TODO: 知识点: InnerBarItem为自定义组件，使用默认的键值生成规则可能会导致JSON.stringify()无法字符串化自定义类
          // TODO(接上): 知识点: 1.可以自定义键值生成规则；2.在自定义类中引入toString或者toJSON自定义字符串化形式。
        }, (item: string, index: number) => index.toString())
      }
      .loop(false)
      .index(this.startIndex)
      .duration(this.animationDuration)
      .curve(Curve.Linear)
      .indicator(false)
      .width(CommonConstants.FULL_PERCENT)
      .alignRules({
        bottom: {anchor: "__container__", align: VerticalAlign.Bottom},
        top: {anchor: "tabItems", align: VerticalAlign.Bottom}
      })
      .onChange((index: number) => {
        // 点击事件且发生页签切换
        if (this.listTouchState === 1 && index !== this.curIndex) {
          let indexInfo: Record<string, number> = this.getElementInfo(this.curIndex);
          let targetIndexInfo: Record<string, number> = this.getElementInfo(index);
          this.clickAnimation(this.curIndex, index, indexInfo, targetIndexInfo, this.elementsInfo);
        }
        this.curIndex = index;
      })
      .onContentDidScroll((selectedIndex: number, index: number, position: number, mainAxisLength: number) => {
        // 动画启动，选取当前index索引页签的属性来执行背景条和页签条滑动
        if (this.isAnimationStart && index === this.curIndex) {
          // 使用选中页签相对于Swiper主轴起始位置的移动比例判断滑动的目标页签targetIndex的位置
          let targetIndex: number = position < 0 ? index + 1 : index - 1;
          if (targetIndex >= this.barTitles.length || targetIndex < 0) {
            console.warn(`Warning: targetIndex exceeds the limit range:
            selectedIndex: ${selectedIndex}, curIndex: ${this.curIndex}, index: ${index},
            targetIndex: ${targetIndex}, position: ${position}, mainAxisLength: ${mainAxisLength}`);
            targetIndex = index; // 保证背景条在index页签位置
          }
          let ratio: number = Math.abs(position);
          // 通过页签比例计算当前页签条和背景条的位置
          this.autoAnimation(index, targetIndex, this.elementsInfo, ratio);
        }
      })
      .onAnimationStart((index: number, targetIndex: number, event: TabsAnimationEvent) => {
        if (this.isReachBorder) { // 若tab到达边界，则不继续执行动画
          return;
        }

        this.isAnimationStart = true;
        this.listTouchState = 0;
      })
      .onAnimationEnd(() => {
        this.isAnimationStart = false;
      })
      .onGestureSwipe((index: number, event: TabsAnimationEvent) => {
        this.listTouchState = 0;
        let curOffset: number = event.currentOffset;
        let targetIndex: number = index;
        this.isReachBorder = false;
        // tab组件到达边界使背景条和页签条跳转到终点位置
        // TODO: 知识点: 这里不能判断到边界直接退出，因为onGestureSwipe每一帧触发回调，当手势滑动较快，上一帧背景条没有到达边界
        // TODO(接上): 知识点: 下一帧content超出边界，这时候背景条没有更新，退出将导致背景条停滞在上一帧位置无法更新。
        if ((index === 0 && curOffset > 0) ||
          (index === this.barTitles.length - 1 && curOffset < 0)) {
          this.isReachBorder = true;
          curOffset = 0;
        }

        let ratio: number = Math.abs(curOffset / this.tabsWidth); // tab滑动比例
        if (curOffset < 0) { // tab右滑
          targetIndex = index + 1;
        } else if (curOffset > 0) { // tab左滑
          targetIndex = index - 1;
        }
        // 获取背景条位置及页签条偏移
        this.gestureAnimation(index, targetIndex, this.elementsInfo, ratio);
      })
      .onAreaChange((oldValue: Area, newValue: Area) => {
        let width: number = Number.parseFloat(newValue.width.toString());
        this.tabsWidth = Number.isNaN(width) ? 0 : width;
      })

      Stack({alignContent: Alignment.Start}) {
        // 背景条
        Row() {
          Column() {
            this.indicatorBar({"curIndex": this.curIndex});
          }
          .width(this.animationAttribute!.indicatorBarWidth)
          .offset({ left: this.animationAttribute!.left })
        }
        .alignItems(this.indicatorBarAlign)
        // TODO: 知识点: 通过clip保证超出容器的部分被截断
        .clip(true)
        .height(CommonConstants.FULL_PERCENT)
        .width(CommonConstants.FULL_PERCENT)
        .alignRules({
          top: { anchor: "tabItems", align: VerticalAlign.Top },
          bottom: { anchor: "tabItems", align: VerticalAlign.Bottom }
        })

        // 页签条
        // TODO: 知识点: 通过scroll将list内部所有item加载出来, 否则只能获取部分页签项的背景条位置和页签条偏移
        Scroll(this.scroller!) {
          List() {
            ForEach(this.barTitles, (item: string, index: number) => {
              ListItem() {
                if (this.factory.getBar(item) !== undefined) {
                  this.factory.getBar(item)?.builder({ curIndex: this.curIndex, index: index, title: item });
                } else {
                  this.innerTabBar({ curIndex: this.curIndex, index: index, title: item });
                }
              }
              .id(index.toString())
              .width(this.barItemWidth)
              // TODO: 知识点: 通过translate函数控制页签的移动
              .translate({ x: -this.gestureOnBorderOffset * CommonConstants.DEFAULT_LIST_RELATIVE_RATIO })
              .onClick(() => {
                this.listTouchState = 1;
                this.tabController!.changeIndex(index);
              })
              // TODO: 知识点: 利用onSizeChange在onAreaChange前调用的性质，初始化变量
              .onSizeChange((oldValue: SizeOptions, newValue: SizeOptions) => {
                // TODO: 知识点: 通过list内部组件宽度总和-list宽度获取list最大可偏移量
                if (newValue.width !== undefined) {
                  let width: number = Number.parseFloat(newValue.width.toString());
                  this.maxListOffset += width;
                }
              })
              .onAreaChange((oldValue: Area, newValue: Area) => {
                if (newValue.position.x !== undefined && this.elementsInfo[index] === undefined) {
                  let width: number = Number.parseFloat(newValue.width.toString());
                  let positionX: number = Number.parseFloat(newValue.position.x.toString());
                  // 计算每一个页签对应的背景条位置与页签条偏移
                  this.elementsInfo[index] = this.getScrollInfo(positionX + width / 2, width);
                  if (this.curIndex === index && this.isInitial) {
                    this.isInitial = false;
                    this.animationAttribute!.left = this.elementsInfo[index][0];
                    this.scroller!.scrollTo({xOffset: this.elementsInfo[index][1], yOffset: 0});
                  }
                }
              })
            }, (item: string, index: number) => index.toString())
          }
          .alignListItem(ListItemAlign.Center)
          .listDirection(Axis.Horizontal)
          .scrollBar(BarState.Off)
          .height(CommonConstants.FULL_PERCENT)
        }
        .edgeEffect(this.barEdgeEffect)
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .height(CommonConstants.FULL_PERCENT)
        .width(CommonConstants.FULL_PERCENT)
        .onSizeChange((oldValue: SizeOptions, newValue: SizeOptions) => {
          if (newValue.width !== undefined) {
            let width: number = Number.parseFloat(newValue.width.toString());
            this.maxListOffset -= width;
          }
        })
        .onTouch((event: TouchEvent) => {
          if (event.type === TouchType.Move) {
            this.listTouchState = 2;
          }
        })
        .onDidScroll((scrollOffset: number, scrollState: ScrollState) => {
          // 非tab滑动造成的页签条滑动，则背景条跟随页签条一起滑动
          // TODO: 知识点: 使用scrollTo实现页签条动画，并通过状态变量赋值来执行背景条动画，可以使两者动画同时进行
          // TODO（接上）: 知识点: 具体可见line.111上添加动画this.startAnimateTo(index, this.animationDuration, this.elementsInfo[index][0], CommonConstants.DEFAULT_INDICATOR_WIDTH)对比效果
          if (this.listTouchState !== 0) {
            this.animationAttribute!.left -= scrollOffset;
          }
        })
      }
      .id("tabItems")
      .height(this.barHeight)
      .backgroundColor(this.barBackgroundColor)
      .alignRules({
        top: { anchor: "__container__", align: VerticalAlign.Top },
        right: { anchor: "__container__", align: HorizontalAlign.End },
        left: { anchor: "__container__", align: HorizontalAlign.Start }
      })
    }
    .width(CommonConstants.FULL_PERCENT)
    .height(CommonConstants.FULL_PERCENT)
  }

  @Builder
  innerTabBar($$: TabBarItemInterface) {
    Text($$.title)
      .fontSize($$.curIndex === $$.index ? CommonConstants.DEFAULT_TAB_BAR_SELECT_FONT_SIZE : CommonConstants.DEFAULT_TAB_BAR_UNSELECT_FONT_SIZE)
      .fontColor(CommonConstants.DEFAULT_TAB_BAR_font_color)
      .fontWeight($$.curIndex === $$.index ? FontWeight.Bold : FontWeight.Medium)
      .textAlign(TextAlign.Center)
      .height(CommonConstants.FULL_PERCENT)
      .width(CommonConstants.FULL_PERCENT)
  }

  /**
   * 获取id为index组件的中心点信息
   * @param index: 组件id
   * @returns
   */
  private getElementInfo(index: number): Record<string, number> {
    let rectangle = this.componentUtils.getRectangleById(index.toString());
    let width: number = rectangle.size.width;
    let center: number = rectangle.localOffset.x + width / 2;
    // TODO: 知识点: 由于页签条使用offset进行偏移，因此localOffset.x等于页签在页签条中的位置，为了得到相对于tab容器的位置，需要减去一个页签条的偏移
    return {"center": px2vp(center)-this.scroller!.currentOffset().xOffset, "width": width};
  }

  /**
   * 获取背景条宽度
   * @param ratio: tab偏移比例
   * @returns
   */
  private getIndicatorWidth(ratio: number): number {
    ratio = Math.abs(ratio);
    let width: number = 0;
    // 获取背景条扩展阶段的起始宽度和终止宽度
    let fromWidth: number = this.indicatorBarWith;
    let toWidth: number = this.indicatorBarWith * CommonConstants.DEFAULT_INDICATOR_EXPAND;
    let stageRatio: number = ratio * 2;
    // 获取背景条缩短阶段的起始宽度和终止宽度
    if (ratio >= 0.5) {
      fromWidth = toWidth;
      toWidth = this.indicatorBarWith;
      stageRatio = (ratio - 0.5) * 2;
    }
    // 获取当前ratio，背景条的实际宽度
    width = (toWidth - fromWidth) * stageRatio + fromWidth;
    return width;
  }
}
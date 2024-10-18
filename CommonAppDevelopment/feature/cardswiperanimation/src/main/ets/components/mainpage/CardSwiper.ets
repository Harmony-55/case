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
import Constants from '../../utils/Constants';
import CardComponent from '../viewmodel/CardViewModel';
import { CardInfo, CardsSource } from '../model/CardModel';
import { display } from '@kit.ArkUI';
import { logger } from '../../utils/Logger';

const TAG: string = '[CardSwiper]:';

/**
 * 使用自定义swiper组件样例
 *
 * 核心组件:
 * 1. calculateOffset
 *
 * 实现步骤:
 * 1. 根据onGestureSwiper回调中，根据手指滑动实时计算卡片偏移量
 * 2. 在onAnimationStart回调中，计算手指离开屏幕时卡片的偏移量与缩放系数，避免产生突变的偏移量与缩放系数
 * 3. 在onChange回调中提前计算Swiper滑动后卡片的位置与缩放系数
 * 4. 在onAnimationEnd回调中，让startSwiperOffset归0
 * 5. 通过geometryTransition属性绑定两个需要“一镜到底”的组件（本案例中的图片），结合模态窗口转场即可
 */

@Component
export struct CardSwiperAnimationComponent {
  // 卡片数据源
  private data: CardsSource = new CardsSource([]);
  // 卡片数据列表
  @State private cardsList: CardInfo[] = [];
  // 卡片偏移度列表
  @State private cardsOffset: number[] = [];
  // 屏幕宽度
  private displayWidth: number = 0;
  // Swiper 两侧的偏移量
  private swiperMargin: number = Constants.SWIPER_MARGIN;
  // Swiper 当前索引值
  @State private currentSwiperIndex: number = 0;
  private readonly DEVICESIZE: number =
    600; // 依据Navigation的mode属性说明，如使用Auto，窗口宽度>=600vp时，采用Split模式显示；窗口宽度<600vp时，采用Stack模式显示。
  // 数据源对应的缩放数组
  @State scaleList: number[] = [];
  // 最大缩放
  private MAX_SCALE: number = 1;
  // 最小缩放
  private MIN_SCALE: number = 0.8;
  // 手势触发时的offset
  @State startSwiperOffset: number = 0;
  // 图片缩放的比例
  @State proportion: number = 0;

  aboutToAppear(): void {
    // 获取屏幕大小，用于后续计算卡片的偏移量
    const displayData: display.Display = display.getDefaultDisplaySync();
    this.displayWidth = px2vp(displayData.width);
    if ((display.isFoldable() && display.getFoldStatus() === display.FoldStatus.FOLD_STATUS_EXPANDED) ||
      this.displayWidth >= this.DEVICESIZE) {
      this.displayWidth = px2vp(displayData.width) / 2;
    }
    logger.info(TAG, `Display width ${this.displayWidth}`);
    // 添加卡片数据，来自预置用例，可根据实际情况自行修改。同时初始化偏移量列表。
    Constants.CARD_TEST_CASE.forEach((item, index) => {
      this.cardsList.push(item);
      this.cardsOffset.push(0);
      // 初始化数据源对应缩放系数存入数组中
      this.scaleList.push(index === 0 ? this.MAX_SCALE : this.MIN_SCALE);
    })
    // 初始化懒加载列表
    this.data = new CardsSource(this.cardsList);
    // 计算当前卡片及关联卡片的偏移量
    this.calculateOffset(0);
  }

  build() {
    Column() {
      Swiper() {
        LazyForEach(this.data, (item: CardInfo, index: number) => {
          CardComponent({
            cardInfo: item,
            cardOffset: this.cardsOffset[index],
            cardIndex: index,
            showingCard: this.currentSwiperIndex,
            scaleList: this.scaleList
          })
        })
      }
      .index($$this.currentSwiperIndex)
      .loop(false)
      .prevMargin(this.swiperMargin)
      .nextMargin(this.swiperMargin)
      .duration(Constants.DURATION)
      .curve(Curve.Friction)
      .onChange((index) => {
        this.calculateOffset(index);
        // index发生变化时，修改数组中对应的缩放系数
        this.currentSwiperIndex = index;
        this.scaleList[this.currentSwiperIndex] = this.MAX_SCALE;
        // 若index为第一张图时，最后一张图片缩放系数为MIN_SCALE，否则index-1缩放系数为MIN_SCALE
        if (this.currentSwiperIndex === 0) {
          this.scaleList[this.scaleList.length - 1] = this.MIN_SCALE;
        } else {
          this.scaleList[this.currentSwiperIndex - 1] = this.MIN_SCALE;
        }
        // 若index为最后一张图时，第一张图缩放系数为MIN_SCALE，否则index+1缩放系数为MIN_SCALE
        if (this.currentSwiperIndex === this.scaleList.length - 1) {
          this.scaleList[0] = this.MIN_SCALE;
        } else {
          this.scaleList[this.currentSwiperIndex + 1] = this.MIN_SCALE;
        }
      })
      .onGestureSwipe((index, event) => {
        const currentOffset = event.currentOffset;
        // 获取当前卡片（居中）的原始偏移量
        const maxOffset = this.getMaxOffset(index) * this.proportion / 2;
        // 实时维护卡片的偏移量列表，做到跟手效果
        if (currentOffset < 0) {
          // 向左偏移
          /*
           * 此处计算原理为：按照比例设置卡片的偏移量。
           * 当前卡片居中，向左滑动后将在左边，此时卡片偏移量即为 maxOffset * 2（因为向右对齐）。
           * 所以手指能够滑动的最大距离（this.displayWidth）所带来的偏移量即为 maxOffset。
           * 易得公式：卡片实时偏移量 = （手指滑动长度 / 屏幕宽度） * 卡片最大可偏移量 + 当前偏移量。
           * 之后的计算原理相同，将不再赘述。
           */
          this.cardsOffset[index] = (-currentOffset / this.displayWidth) * maxOffset + maxOffset;
          if (this.isIndexValid(index + 1)) {
            // 下一个卡片的偏移量
            const maxOffset = this.getMaxOffset(index + 1) / 2 * this.proportion;
            this.cardsOffset[index + 1] = (-currentOffset / this.displayWidth) * maxOffset;
          }
          if (this.isIndexValid(index - 1)) {
            // 上一个卡片的偏移量
            const maxOffset = this.getMaxOffset(index - 1) / 2 * this.proportion;
            this.cardsOffset[index - 1] = (currentOffset / this.displayWidth) * maxOffset + 2 * maxOffset;
          }
        } else if (currentOffset > 0) {
          // 向右滑动
          this.cardsOffset[index] = maxOffset - (currentOffset / this.displayWidth) * maxOffset;
          if (this.isIndexValid(index + 1)) {
            const maxOffset = this.getMaxOffset(index + 1) / 2 * this.proportion;
            this.cardsOffset[index + 1] = (currentOffset / this.displayWidth) * maxOffset;
          }
          if (this.isIndexValid(index - 1)) {
            const maxOffset = this.getMaxOffset(index - 1) / 2 * this.proportion;
            this.cardsOffset[index - 1] = 2 * maxOffset - (currentOffset / this.displayWidth) * maxOffset;
          }
        }
        // 页面跟手滑动过程中触发回调，动态计算卡片滑动距离实时计算缩放系数。
        this.calculateScaling(index, currentOffset);
      })
      .onAnimationStart((index, targetIndex) => {
        this.calculateOffset(targetIndex);
        // 计算手指离开屏幕时卡片的缩放系数
        if (index === targetIndex) {
          let nextIndex: number = (index === this.scaleList.length - 1 ? 0 : index + 1);
          let preIndex: number = (index === 0 ? this.scaleList.length - 1 : index - 1);
          this.scaleList[index] = this.MAX_SCALE;
          this.scaleList[nextIndex] = this.MIN_SCALE;
          this.scaleList[preIndex] = this.MIN_SCALE;
        } else {
          let nextIndex: number = (targetIndex === this.scaleList.length - 1 ? 0 : targetIndex + 1);
          let preIndex: number = (targetIndex === 0 ? this.scaleList.length - 1 : targetIndex - 1);
          this.scaleList[targetIndex] = this.MAX_SCALE;
          this.scaleList[nextIndex] = this.MIN_SCALE;
          this.scaleList[preIndex] = this.MIN_SCALE;
        }
      })
      .onAnimationEnd(() => {
        this.startSwiperOffset = 0;
      })
      .height($r('app.integer.card_swiper_swiper_height'))
    }
    .width($r('app.string.card_swiper_full_size'))
    .height($r('app.string.card_swiper_full_size'))
    .justifyContent(FlexAlign.Center)
  }

  /**
   * 计算卡片偏移量，并维护偏移量列表。
   * @param targetIndex { number } swiper target card's index.
   */
  calculateOffset(target: number) {
    let left = target - 1;
    let right = target + 1;

    // 计算上一张卡片的偏移值
    if (this.isIndexValid(left)) {
      this.cardsOffset[left] = this.getMaxOffset(left) - this.cardsList[left].width * (1 - this.MIN_SCALE) / 2;
    }
    // 计算当前卡片的偏移值
    if (this.isIndexValid(target)) {
      this.cardsOffset[target] = this.getMaxOffset(target) * this.proportion / 2;
    }
    // 下一张片的偏移值
    if (this.isIndexValid(right)) {
      this.cardsOffset[right] = -this.cardsList[right].width * (1 - this.MIN_SCALE) / 2;
    }
  }

  /**
   * 检查卡片索引值的合法性。
   * @param index {number} input card's index.
   * @returns true or false.
   */
  isIndexValid(index: number): boolean {
    return index >= 0 && index < this.cardsList.length;
  }

  /**
   * 计算指定卡片的最大偏移量。
   * @param index {number} target card's index.
   * @returns offset value.
   */
  getMaxOffset(index: number): number {
    /*
     * 这里的偏移量指相对容器左侧的值。
     * 计算公式为：屏幕宽度 - Swiper两侧突出的偏移量 - 卡片自身的宽度。
     * 此值即为卡片可偏移的最大值，也就是卡片右对齐的状态值。
     * 如果居中，则将最大偏移量 / 2。
     */
    // 原图时最大偏移量
    let maxOffset: number = this.displayWidth - this.cardsList[index].width - 2 * this.swiperMargin;
    // 缩放时最大偏移量
    let maxOffsetScale: number =
      this.displayWidth - this.cardsList[index].width * this.MIN_SCALE - 2 * this.swiperMargin;
    this.proportion = maxOffset / maxOffsetScale;
    return maxOffsetScale;
  }

  /**
   * 根据卡片滑动距离实时计算卡片缩放系数。
   * @param index {number} target card's index.
   * @param offset {number} current Offset distance.
   */
  calculateScaling(index: number, offset: number) {
    let currentScale: number = this.scaleList[index];
    let nextIndex: number = (index === this.scaleList.length - 1 ? 0 : index + 1);
    let preIndex: number = (index === 0 ? this.scaleList.length - 1 : index - 1);
    let nextScale: number = this.scaleList[nextIndex];
    let preScale: number = this.scaleList[preIndex];
    if (this.startSwiperOffset === 0) {
      this.startSwiperOffset = offset;
    }
    // 滑动距离
    let distance: number = Math.abs(this.startSwiperOffset - offset);
    currentScale = this.MAX_SCALE - Math.min(distance / this.displayWidth, this.MAX_SCALE - this.MIN_SCALE);
    // 滑动时实时缩放的比例
    if (this.startSwiperOffset > offset) {
      nextScale = this.MIN_SCALE + Math.min(distance / this.displayWidth, this.MAX_SCALE - this.MIN_SCALE);
      preScale = this.MIN_SCALE;
    } else {
      preScale = this.MIN_SCALE + Math.min(distance / this.displayWidth, this.MAX_SCALE - this.MIN_SCALE);
      nextScale = this.MIN_SCALE;
    }
    this.scaleList[this.currentSwiperIndex] = currentScale;
    this.scaleList[nextIndex] = nextScale;
    this.scaleList[preIndex] = preScale;
  }
}
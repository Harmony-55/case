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
import { CardSwiperComponent } from '../viewmodel/CardSwiperComponent';
import { CardInfo } from '../model/CardModel';

/**
 * 卡片组件滚动切换页面样例
 *
 * 核心组件：
 * 1. CardSwiperComponent: 卡片组件滚动切换组件
 * 2. CardComponent: 卡片子组件，展示全模态窗图片或缩略图
 *
 * 使用说明：
 * 1. 构建 initCardsList 数组, 向组件中传入初始化内容; 数组中每项包括 src: 图片路径, with: 单卡片宽度, height: 单卡片高度
 *    根据想要展示的比例设置对应宽度和高度，如宽: 高为1: 2展示时, width配置为1倍的CARD_UNIT_LENGTH, height配置为2倍的CARD_UNIT_LENGTH
 * @example
 * this.initCardsList = [
     // 卡片比例 1 x 1
     { src: $r('app.media.panda'), width: Constants.CARD_UNIT_LENGTH, height: Constants.CARD_UNIT_LENGTH },
     // 卡片比例 1 x 2
     { src: $r('app.media.kangaroo'), width: Constants.CARD_UNIT_LENGTH, height: 2 * Constants.CARD_UNIT_LENGTH },
     // 卡片比例 2 x 1
     { src: $r('app.media.bear'), width: 2 * Constants.CARD_UNIT_LENGTH, height: Constants.CARD_UNIT_LENGTH },
     // 卡片比例 2 x 2
     { src: $r('app.media.parrot'), width: 2 * Constants.CARD_UNIT_LENGTH, height: 2 * Constants.CARD_UNIT_LENGTH },
   ];
 * 2. 构建 CardSwiperComponent 卡片组件滚动切换组件
 * CardSwiperComponent({
    initCardsList : this.initCardsList
   })
 *
 */
@Component
export struct CardSwiperAnimationComponent {
  // 卡片列表
  initCardsList : CardInfo[] = [];

  aboutToAppear() :void {
    this.initCardsList = [
      // 卡片比例 1 x 1
      { src: $r('app.media.panda'), width: Constants.CARD_UNIT_LENGTH, height: Constants.CARD_UNIT_LENGTH },
      { src: $r('app.media.panda'), width: 2 * Constants.CARD_UNIT_LENGTH, height: 2 * Constants.CARD_UNIT_LENGTH },
      { src: $r('app.media.panda'), width: 1 * Constants.CARD_UNIT_LENGTH, height: 2 * Constants.CARD_UNIT_LENGTH },
      // 卡片比例 1 x 2
      { src: $r('app.media.kangaroo'), width: Constants.CARD_UNIT_LENGTH, height: 2 * Constants.CARD_UNIT_LENGTH },
      // 卡片比例 2 x 1
      { src: $r('app.media.bear'), width: 2 * Constants.CARD_UNIT_LENGTH, height: Constants.CARD_UNIT_LENGTH },
      // 卡片比例 2 x 2
      { src: $r('app.media.parrot'), width: 2 * Constants.CARD_UNIT_LENGTH, height: 2 * Constants.CARD_UNIT_LENGTH },
    ];
  }

  build() {
    this.body();
  }

  @Builder
  body() {
    Column() {
      /**
       * 卡片组件滚动切换
       * initCardsList: 初始化数据列表
       */
      CardSwiperComponent({
        initCardsList : this.initCardsList
      })
        .height($r('app.string.card_swiper_component_size'))
    }
    .height($r('app.string.card_swiper_animation_component_size'))
    .width($r('app.string.card_swiper_animation_component_size'))
  }
}
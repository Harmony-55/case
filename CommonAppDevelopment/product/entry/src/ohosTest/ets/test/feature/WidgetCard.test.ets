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

import { expect, it } from '@ohos/hypium';
import { DisplayRotation, Driver, MatchPattern, ON, UiDirection } from '@ohos.UiTest';
import searchCaseClickIn from '../common/SearchCaseClickIn.test';
import { logger } from '@ohos/base';

const CASE: string = 'WidgetCard'; // 案例名称
const TAG: string = '[WidgetCard_Test]';
const DELAY_MS: number = 1000; // 指定1000ms的延迟

/**
 * 【卡片进入案例】自动化测试用例
 * 主要功能：测试从卡片侧进入案例的功能。
 * 执行步骤：
 * 1. 返回桌面，长按应用图标打开卡片。
 * 2. 卡片可左右滑动。
 * 3. 点击卡片进入案例。
 */
export default function widgetCardTest() {
  let driver = Driver.create();
  logger.info(TAG, `${CASE} begin`);

  /**
   * 返回桌面，长按应用图标打开卡片。
   */
  it(CASE + '返回桌面，长按应用图标打开卡片。', 0, async (done: Function) => {
    await driver.pressHome();
    await driver.delayMs(DELAY_MS);
    await driver.fling(UiDirection.RIGHT, 10000);
    await driver.delayMs(DELAY_MS);
    await driver.assertComponentExist(ON.type('Image').isBefore(ON.text('我的开发案例')));
    let app = await driver.findComponent(ON.type('Image').isBefore(ON.text('我的开发案例')));
    await app.longClick();
    await driver.delayMs(DELAY_MS);
    await driver.assertComponentExist(ON.text('卡片'));
    let cardBtn = await driver.findComponent(ON.text('卡片'));
    await cardBtn.click();
    await driver.delayMs(3000);
    await driver.assertComponentExist(ON.text('添加至桌面'));
    let addBtn = await driver.findComponent(ON.text('添加至桌面'));
    await addBtn.click();
    await driver.delayMs(2000);
    await driver.assertComponentExist(ON.id('casesWidgetCardSwiper'));
    await driver.findComponent(ON.id('casesWidgetCardSwiper'));
    done();
  })

  /**
   * 卡片可左右滑动。
   */
  it(CASE + '卡片可左右滑动。', 0, async (done: Function) => {
    await driver.assertComponentExist(ON.id('casesWidgetCardSwiper'));
    let swiper = await driver.findComponent(ON.id('casesWidgetCardSwiper'));
    await swiper.scrollToBottom();
    done();
  })

  /**
   * 点击卡片进入案例。
   */
  it(CASE + '点击卡片进入案例。', 0, async (done: Function) => {
    await driver.assertComponentExist(ON.id('casesStack'));
    let cases = await driver.findComponent(ON.id('casesStack'));
    await cases.click();
    await driver.delayMs(8000);
    done();
  })



  it(CASE + '返回主页面', 0, async (done: Function) => {
    logger.info(TAG, `${CASE} end`);
    await driver.pressBack();
    await driver.delayMs(DELAY_MS);
    done();
  })
}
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

import { it } from '@ohos/hypium';
import { Driver, ON } from '@ohos.UiTest';
import { logger } from '@ohos/base';
import searchCaseClickIn from '../common/SearchCaseClickIn.test';
import exit from '../common/Exit.test';

const CASE: string = 'StatusBarAnimation'; // 案例名称
const CASE_NAME: string = '状态栏动画实现案例'; // 案例中文名称
const TAG: string = '[StatusBarAnimation_Test]';

/**
 * 【状态栏动画实现案例】自动化测试用例
 * 1. 向上滑动案例，状态栏展开动画
 * 2. 点击回顶部按钮，页面回到顶部位置，同时状态栏收起动画
 */
export default function statusBarAnimationTest() {
  // 引入common文件中通用脚本
  searchCaseClickIn(CASE_NAME);

  it(CASE, 0, async (done: Function) => {
    let driver = Driver.create();
    // 向上滑动
    logger.info(TAG, `${CASE}_Scroll begin`);
    await driver.swipe(200, 800, 200, 100, 1000);
    logger.info(TAG, `${CASE}_Scroll end`);
    await driver.delayMs(1000);

    // 点击回顶部按钮
    await driver.assertComponentExist(ON.text('回顶部').enabled(true));
    let scrollTop = await driver.findComponent(ON.text('回顶部'));
    await scrollTop.click();
    await driver.delayMs(1000);

    done();
  })
  //退出案例
  exit(CASE_NAME);
}
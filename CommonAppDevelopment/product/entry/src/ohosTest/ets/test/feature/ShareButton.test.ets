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

const CASE: string = 'ShareButton'; // 案例名称
const TAG: string = '[ShareButton_Test]';

/**
 * 【分享二维码按钮案例】自动化测试用例
 * 1. 点击任意案例的源码网页按钮，弹出模态框
 * 2. 点击分享按钮，弹出系统分享框
 */
export default function shareButtonTest() {
  // 引入common文件中通用脚本
  searchCaseClickIn('听歌识曲水波纹特效案例')

  let driver = Driver.create();

  /**
   * 关联用例: 进入模块即是左右翻页模式。
   * 执行步骤:
   * 1. 左右翻页方式可点击翻页，也可滑动翻页。
   * 2. 点击屏幕左边1/3区域向左翻页，点击中间1/3区域弹出菜单，点击屏幕右边1/3区域向右翻页。
   */
  it("拉起系统分享弹窗", 0, async (done: Function) => {
    // 点击源码网页按钮
    const helpViewButton = await driver.findComponent(ON.type('Text').text('源码网页'));
    await helpViewButton.click()
    await driver.delayMs(1000);
    logger.info(TAG, `${CASE}_打开源码网页_end`);

    // 点击分享按钮
    const beforeTitle = await driver.findComponent(ON.type('Button').id('ShareButton'));
    await beforeTitle.click()
    await driver.delayMs(1000);

    await driver.assertComponentExist(ON.text('华为分享'))

    logger.info(TAG, `${CASE}_点击分享按钮 end`);
    done();
  })

  it("返回主页面", 0, async (done: Function) => {
    await driver.pressBack();
    await driver.delayMs(1000);

    await driver.pressBack();
    await driver.delayMs(1000);

    await driver.pressBack();
    await driver.delayMs(1000);

    done();
  })
}
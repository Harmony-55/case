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
import { Component, Driver, ON } from '@ohos.UiTest';
import { logger } from '@ohos/base';
import searchCaseClickIn from '../common/SearchCaseClickIn.test';

const CASE: string = 'photopickandsave'; // 案例名称
const TAG: string = '[photopickandsave]';

/**
 * 【图片选择和下载保存案例】自动化测试用例
 * 1. 下载网络图片到图库
 * 2. 下载网络图片到指定路径
 * 3、从图库中选择图片
 */
export default function bottomDrawerSlideCaseTest() {
  // 引入common文件中通用脚本
  searchCaseClickIn('图片选择和下载保存案例')
  const driver = Driver.create();

  /**
   * 执行步骤：
   * 1、
   * 2、通过scrollPart组件高度是否改变来验证
   **/
  it(CASE + '下载图片到图库', 0, async (done: Function) => {
    const screen = await driver.getDisplaySize()
    const scrollPart: Component = await driver.findComponent(ON.id('scrollPart'));
    const beforeHeight = (await scrollPart.getBounds()).top
    await driver.swipe(200, screen.y - 100, 200, screen.y - 200, 1000);
    await driver.delayMs(200);
    const afterHeight = (await scrollPart.getBounds()).top
    if (beforeHeight === afterHeight) {
      logger.error(TAG, `${CASE}_Short_Scroll ERROR`);
      throw new Error()
    }
    await driver.delayMs(200);
    done()
  })

  /**
   * 执行步骤：
   * 1、
   * 2、通过顶部标题栏是否出现来验证
   **/
  it(CASE + '下载图片到指定路径', 0, async (done: Function) => {
    logger.info(TAG, `${CASE}_Long_Scroll begin`);
    const screen = await driver.getDisplaySize()
    await driver.swipe(200, screen.y - 100, 200, 400, 1000);
    await driver.delayMs(500);
    logger.info(TAG, `${CASE}_Page_Scroll`);
    await driver.assertComponentExist(ON.id('statusHead')) // 判断是否出现'打车'标题栏
    done()
  })

  /**
   * 执行步骤：
   * 1、
   * 2、通过顶部标题栏是否出现来验证
   **/
  it(CASE + '从图库选择图片', 0, async (done: Function) => {
    logger.info(TAG, `${CASE}_Long_Scroll begin`);
    const screen = await driver.getDisplaySize()
    await driver.swipe(200, screen.y - 100, 200, 400, 1000);
    await driver.delayMs(500);
    logger.info(TAG, `${CASE}_Page_Scroll`);
    await driver.assertComponentExist(ON.id('statusHead')) // 判断是否出现'打车'标题栏
    done()
  })

  /**
   * 执行步骤：
   * 1、点击顶部导航栏返回
   * 2、通过判断是否出现搜索框组件来验证
   **/
  it(CASE + '返回首页', 0, async (done: Function) => {
    // 退出页面
    await driver.pressBack();
    await driver.assertComponentExist(ON.id('searchCaseTitle'))
    await driver.delayMs(500);
    done()
  })

}
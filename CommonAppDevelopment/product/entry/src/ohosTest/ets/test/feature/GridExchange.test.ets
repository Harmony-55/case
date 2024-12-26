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
import { Driver, ON, Component } from '@ohos.UiTest';
import searchCaseClickIn from '../common/SearchCaseClickIn.test';

const CASE: string = 'GridExchange'; // 案例名称

/**
 * 【网格元素交换案例】自动化测试用例
 * 1. 进入案例后，页面正常显示
 */
export default  function gridExchangeTest() {
  // 引入common文件中通用脚本
  searchCaseClickIn('网格元素交换案例');
  let driver = Driver.create();

  /**
   * 进入案例后，页面正常显示
   */
  it(CASE, 0, async (done: Function) => {
    let isShow: boolean = false;
    let grid: Component = await driver.findComponent(ON.id('gridContainer'));
    let flexList: Component[] = await driver.findComponents(ON.id('flexContainer'));
    // grid容器和两个flex容器都可以找到，说明页面正常显示
    if(grid && flexList.length === 2) {
      isShow = true;
    }
    expect(isShow).assertEqual(true);
    // 退出页面
    await driver.pressBack();
    await driver.delayMs(2000);
    done();
  })
}

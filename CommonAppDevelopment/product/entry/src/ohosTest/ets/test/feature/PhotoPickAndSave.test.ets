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
import searchCaseClickIn from '../common/SearchCaseClickIn.test';
import exit from '../common/Exit.test';

const CASE: string = 'photoPickAndSave'; // 案例名称

/**
 * 【图片选择和下载保存案例】自动化测试用例
 * 1.长按web图片，弹出“是否保存图片”弹窗，点击“保存图片”后，弹出权限获取弹窗，点击允许。
 */
export default function photoPickAndSaveTest() {
  // 引入common文件中通用脚本
  searchCaseClickIn('图片选择和下载保存案例');
  const driver = Driver.create();

  /**
   * 主要功能：从web页面保存图片到相册
   * 关联用例：长按web图片，弹出”是否保存图片“弹窗，点击”保存图片“后，弹出权限获取弹窗，点击允许。
   * 执行步骤：
   * 1. 长按web图片
   * 2. 弹出“是否保存图片”弹窗，点击“保存图片”
   * 3. 弹出权限获取弹窗，点击允许
   * 4. 判断是否出现“保存成功”的弹窗
   */
  it(CASE + '从web页面下载图片到图库', 0, async (done: Function) => {
    const downloadButton = await driver.findComponent(ON.text('从web页面下载保存图片'));
    await driver.delayMs(1000);

    await downloadButton.click();
    await driver.delayMs(200);
    const webComponent = await driver.findComponent(ON.id('web'));
    await webComponent.longClick();
    await driver.delayMs(2000);

    const saveButton = await driver.findComponent(ON.text('保存图片'));
    await saveButton.click();
    await driver.delayMs(2000);

    const allowButton = await driver.findComponent(ON.text('允许'));
    await allowButton.click();
    await driver.delayMs(1000);
    // 通过断言是否弹出“保存成功”弹窗来验证
    await driver.assertComponentExist(ON.text('保存成功'));

    done();
  })
  exit('图片选择和下载保存案例');
}
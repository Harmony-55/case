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
import { Driver, ON } from '@ohos.UiTest';
import searchCaseClickIn from '../common/SearchCaseClickIn.test';
import { logger } from '@ohos/base';
import { fileIo as fs } from '@kit.CoreFileKit';

const CASE: string = 'MultipleFilesDownload';
const TAG: string = '[MultipleFilesDownload_Test]';
const DELAY_MS: number = 1000;

/**
 * 【多文件下载监听案例】自动化测试用例
 * 主要功能：使用request上传下载模块实现多文件下载监听
 * 执行步骤：
 * 1.点击“全部开始”，下载队列中两个任务能正常下载完成
 * 2.点击“全部暂停”，下载队列中正在下载的任务被暂停
 * 3.点击“全部开始”，然后在下载完成前点击“全部暂停”，然后再次点击“全部开始”。下载任务重新恢复下载
 * 4.下载完成后，在案例应用缓存路径下可以找到下载的文件：favor_list_tea.png favor_list_tree.png
 */
export default function multipleFilesDownloadTest() {
  // 引入common文件中通用脚本
  searchCaseClickIn('多文件下载监听案例');
  let driver = Driver.create();
  logger.info(TAG, `${CASE} begin`);

  /**
   * 点击“全部开始”，下载队列中两个任务能正常下载完成
   */
  it(CASE + '点击“全部开始”，下载队列中两个任务能正常下载完成', 0, async (done: Function) => {
    let downloadBtn = await driver.findComponent(ON.id('download'));
    // 点击“全部开始”
    await downloadBtn.click();
    // 等待下载完成，网络差的话时间设大一点
    await driver.delayMs(9000);
    // 获取两个下载任务状态的Text
    let fileOne = await driver.findComponent(ON.id('favor_list_tea.pngstate'));
    let fileTwo = await driver.findComponent(ON.id('favor_list_tree.pngstate'));
    // 获取两个下载任务状态
    const fileOneState: string = await fileOne!.getText();
    const fileTwoState: string = await fileTwo!.getText();
    // 断言两个文件下载任务是不是都是“下载完成”
    expect('下载完成').assertEqual(fileOneState);
    expect('下载完成').assertEqual(fileTwoState);
    // 下载完成后，退出案例页面
    await driver.pressBack();
    await driver.delayMs(DELAY_MS);
    done();
  })

  // 重新进入案例页面
  searchCaseClickIn('多文件下载监听案例');

  /**
   * 点击“全部暂停”，下载队列中正在下载的任务被暂停
   */
  it(CASE + '点击“全部暂停”，下载队列中正在下载的任务被暂停', 0, async (done: Function) => {
    let downloadBtn = await driver.findComponent(ON.id('download'));
    // 点击“全部开始”开始下载
    await downloadBtn.click();
    // 停顿300ms
    await driver.delayMs(300);
    // 点击“全部暂停”暂停下载
    await downloadBtn.click();
    await driver.delayMs(DELAY_MS);
    // 获取两个下载任务状态的Text
    let fileOne = await driver.findComponent(ON.id('favor_list_tea.pngstate'));
    let fileTwo = await driver.findComponent(ON.id('favor_list_tree.pngstate'));
    // 获取两个下载任务状态
    const fileOneState: string = await fileOne!.getText();
    const fileTwoState: string = await fileTwo!.getText();
    // 断言两个文件下载任务是不是都是“已暂停”
    expect('已暂停').assertEqual(fileOneState);
    expect('已暂停').assertEqual(fileTwoState);
    await driver.delayMs(DELAY_MS);
    done();
  })

  /**
   * 点击“全部开始”，然后在下载完成前点击“全部暂停”（对应上面的第2条用例）。然后再次点击“全部开始”，下载任务重新恢复下载
   */
  it(CASE + '点击“全部开始”，下载任务重新恢复下载', 0, async (done: Function) => {
    let downloadBtn = await driver.findComponent(ON.id('download'));
    // 点击“全部开始”重新恢复下载
    await downloadBtn.click();
    // 等待下载完成，网络差的话时间设大一点
    await driver.delayMs(9000);
    // 获取两个下载任务状态的Text
    let fileOne = await driver.findComponent(ON.id('favor_list_tea.pngstate'));
    let fileTwo = await driver.findComponent(ON.id('favor_list_tree.pngstate'));
    // 获取两个下载任务状态
    const fileOneState: string = await fileOne!.getText();
    const fileTwoState: string = await fileTwo!.getText();
    // 断言两个文件下载任务是不是都是“下载完成”
    expect('下载完成').assertEqual(fileOneState);
    expect('下载完成').assertEqual(fileTwoState);
    await driver.delayMs(DELAY_MS);
    done();
  })

  /**
   * 下载完成后，在应用缓存路径下可以找到下载的文件：favor_list_tea.png favor_list_tree.png
   */
  it(CASE + '下载完成后，在应用缓存路径下可以找到下载的文件', 0, async (done: Function) => {
    // 判断应用缓存路径下下载的两个文件是否存在
    let fileOneIsExist: boolean = false;
    let fileTwoIsExist: boolean = false;
    let fileOnePath = getContext().cacheDir + "/" + 'favor_list_tea.png';
    try {
      let res = fs.accessSync(fileOnePath);
      if (res) {
        fileOneIsExist = true;
      }
    } catch {
      logger.error(TAG, `${CASE} favor_list_tea.png find fail`);
    }
    let fileTwoPath = getContext().cacheDir + "/" + 'favor_list_tree.png';
    try {
      let res = fs.accessSync(fileTwoPath);
      if (res) {
        fileTwoIsExist = true;
      }
    } catch {
      logger.error(TAG, `${CASE} favor_list_tree.png find fail`);
    }
    // 断言判断两个下载的文件是否都存在
    expect(true).assertEqual(fileOneIsExist);
    expect(true).assertEqual(fileTwoIsExist);
    await driver.delayMs(DELAY_MS);
    logger.info(TAG, `${CASE} end`);
    await driver.pressBack();
    await driver.delayMs(DELAY_MS);
    done();
  })
}
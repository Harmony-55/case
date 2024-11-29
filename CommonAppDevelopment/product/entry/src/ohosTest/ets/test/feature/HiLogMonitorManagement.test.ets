import { Driver, ON } from "@kit.TestKit";
import { expect, it } from "@ohos/hypium";
import searchCaseClickIn from "../common/SearchCaseClickIn.test";
import { HiLogMonitorManagement } from '@ohos/hilogmonitormanagement';

/**
 * 【监听HiLog日志实现测试用例验证】自动化测试用例
 */
export default function hiLogMonitorManagementTest() {
  // 引入common文件中通用脚本,进入要验证的案例
  searchCaseClickIn('在Native侧实现进度通知功能');

  const driver = Driver.create();
  it("监听HiLog日志实现测试用例验证", 0, async (done: Function) => {
    // TODO: 知识点： 注册日志回调, 侦听Native侧实现进度条通知功能
    const logMonitor: string = "downloadTask begin"; // 要监听的日志内容
    let isMonitorLogPrint: Boolean = false; // 监听的日志内容是否打印
    let logCallback: string = ""; // 回调返回的日志内容
    const hiLogMonitor: HiLogMonitorManagement = new HiLogMonitorManagement();
    hiLogMonitor.registerCallback(logMonitor, ((strLog: string) => {
      // 判断返回的日志内容是否包含侦听的日志内容
      logCallback = strLog;
      if (logCallback.indexOf(logMonitor) !== -1) {
        isMonitorLogPrint = true;
      } else {
        isMonitorLogPrint = false;
      }
    }));
    isMonitorLogPrint = false;
    // 点击开始下载按钮
    let downloadBtn = await driver.findComponent(ON.id('btnProgressNotify'));
    await downloadBtn.click();
    await driver.delayMs(100);
    // 验证注册日志回调后，isMonitorLogPrint 为 true
    expect(isMonitorLogPrint).assertEqual(true);
    // 验证完后关闭侦听
    hiLogMonitor.cancelCallback();
    // 退出页面
    await driver.pressBack();
    await driver.delayMs(200);
    done();
  })
}
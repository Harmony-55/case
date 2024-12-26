import searchCaseClickIn from "../common/SearchCaseClickIn.test";
import { Driver, ON, UiDirection } from "@kit.TestKit";
import { it } from "@ohos/hypium";
import { Point } from "@ohos.UiTest";

/**
 * 【标题下拉案例】自动化测试用例
 * 1. 下拉列表至一定距离并松手，根据滑动距离执行回弹
 * 2. 下拉列表至一定距离并松手，根据滑动距离执行展开
 */
export function expandTitleTest() {
  // 引入common文件中通用脚本
  searchCaseClickIn('标题下拉缩放案例')

  const driver= Driver.create();

  /**
   * 关联用例: 下拉列表至一定距离并松手，根据滑动距离执行回弹
   * 执行步骤:
   * 1. 短距离下拉列表
   * 2. 通过列表拉动前后的标题高度是否相等进行验证
   */
  it("短距离下拉列表", 0, async (done: Function)=>{
    const beforeTitle = await driver.findComponent(ON.id("title"));
    const beforeBounds = await beforeTitle.getBounds();
    const beforeHeight = Number.parseInt((beforeBounds.bottom - beforeBounds.top).toString());
    await driver.swipe(500, 600, 500, 600 + Number.parseInt(vp2px(7).toString()), 200);
    // console.log(`zhangzihang gestureOffset: ${Number.parseInt(vp2px(10).toString())}`)
    await driver.delayMs(1000);
    const afterTitle = await driver.findComponent(ON.id("title"));
    const afterBounds = await afterTitle.getBounds();
    const afterHeight = Number.parseInt((afterBounds.bottom - afterBounds.top).toString());
    if (!equals(afterHeight, beforeHeight)) {
      throw new Error();
    }
    done();
  })

  /**
   * 关联用例: 下拉列表至一定距离并松手，根据滑动距离执行展开
   * 执行步骤:
   * 1. 长距离下拉列表
   * 2. 通过列表拉动前后的标题高度是否存在一定差异进行验证
   */
  it("长距离下拉列表", 0, async (done: Function)=>{
    const beforeTitle = await driver.findComponent(ON.id("title"));
    const beforeBounds = await beforeTitle.getBounds();
    const beforeHeight = Number.parseInt((beforeBounds.bottom - beforeBounds.top).toString());
    await driver.swipe(500, 800, 500, 800 + Number.parseInt(vp2px(20).toString()), 200);
    await driver.delayMs(1000);
    const afterTitle = await driver.findComponent(ON.id("title"));
    const afterBounds = await afterTitle.getBounds();
    const afterHeight = Number.parseInt((afterBounds.bottom - afterBounds.top).toString());
    if (equals(afterHeight, beforeHeight, 5)) {
      throw new Error();
    }
    done();
  })

  it("返回主页面", 0, async (done: Function)=>{
    await driver.pressBack();
    await driver.delayMs(1000);
    done();
  })
}

function equals(obj1: number, obj2: number, epsilon: number = Number.EPSILON): boolean {
  return Math.abs(obj1 - obj2) < epsilon;
}
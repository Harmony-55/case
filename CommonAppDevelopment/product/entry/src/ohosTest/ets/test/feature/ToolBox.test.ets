import searchCaseClickIn from "../common/SearchCaseClickIn.test";
import { Component, Driver, On, ON } from "@kit.TestKit";
import { expect, it } from "@ohos/hypium";
import { Point } from "@ohos.UiTest";


/**
 * 【自定义动效tab案例】自动化测试用例
 * 1. 快速滑动，背景条自动左右滑动
 * 2. 滑动距离不足一般，背景条自动回弹
 * 3. 滑动距离超过一半，背景条自动滑动至下一页签
 * 4. 点击页签，背景条跳转至对应页签
 * 5. 背景条跟随页签条滑动
 */
export function toolBoxTest() {
  // 引入common文件中通用脚本
  searchCaseClickIn('悬浮工具箱案例')

  const driver= Driver.create();

  it("单击悬浮工具箱", 0, async (done: Function) => {
    let button: Component = await driver.findComponent(ON.id("button"));
    await button.click();
    await driver.delayMs(500);
    await driver.assertComponentExist(ON.id("toolBox"));
    await button.click();
    await driver.delayMs(500);
    let toolBox: Component = await driver.findComponent(ON.id("toolBox"));
    if (toolBox !== null) {
      throw new Error("测试用例出错")
    }
    await driver.delayMs(500);
    done();
  })

  it("长按悬浮工具箱", 0, async (done: Function) => {
    let button: Component = await driver.findComponent(ON.id("button"));
    await button.longClick();
    await driver.delayMs(500);
    await button.click();
    let toolBox: Component = await driver.findComponent(ON.id("toolBox"));
    if (toolBox !== null) {
      throw new Error("测试用例出错")
    }
    button = await driver.findComponent(ON.id("button"));
    await button.click();
    await driver.delayMs(500)
    button = await driver.findComponent(ON.id("button"));
    await button.longClick();
    await driver.delayMs(500);
    await button.click();
    await driver.assertComponentExist(ON.id("toolBox"));
    await driver.delayMs(500)
    done();
  })

  it("拖拽悬浮工具箱", 0, async (done: Function) => {
    let button: Component = await driver.findComponent(ON.id("button"));
    let beforeCenter: Point = await button.getBoundsCenter();
    await driver.swipe(beforeCenter.x, beforeCenter.y, beforeCenter.x + 600, beforeCenter.y + 600);
    await driver.delayMs(500);
    button = await driver.findComponent(ON.id("button"));
    let afterCenter = await button.getBoundsCenter();
    console.log(`${beforeCenter.x}, ${beforeCenter.y}, ${afterCenter.x}, ${afterCenter.y}`)
    if (!isPointEqual(beforeCenter, afterCenter, 600)) {
      throw new Error("测试用例出错")
    }
    await driver.delayMs(500);
    done();
  })

  it("返回主页面", 0, async (done: Function) => {
    await driver.pressBack();
    await driver.delayMs(1000);
    done();
  })


}

function isPointEqual(obj1: Point, obj2: Point, offset: number): boolean {
  // 给定5个像素作为误差
  return equals(obj1.x + offset, obj2.x, 5) &&
  equals(obj1.y + offset, obj2.y, 5);
}

function equals(obj1: number, obj2: number, epsilon: number = Number.EPSILON): boolean {
  return Math.abs(obj1 - obj2) < epsilon;
}
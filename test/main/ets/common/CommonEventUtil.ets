/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError, commonEventManager } from '@kit.BasicServicesKit';

// 订阅者信息
const subscribeInfo: commonEventManager.CommonEventSubscribeInfo = {
  events: [commonEventManager.Support.COMMON_EVENT_MINORSMODE_ON,
    commonEventManager.Support.COMMON_EVENT_MINORSMODE_OFF]
};

const logTag: string = 'CommonEventUtil';
const domainId: number = 0x0000;

export class CommonEventUtil {
  static subscriber: commonEventManager.CommonEventSubscriber;

  /**
   * 公共事件方法，调用此方法订阅未成年人模式相关公共事件
   */
  static subscriberCommonEvent() {
    hilog.info(domainId, logTag, 'into subscriberCommonEvent');
    // 创建订阅者
    commonEventManager.createSubscriber(subscribeInfo)
      .then((commonEventSubscriber: commonEventManager.CommonEventSubscriber) => {
        CommonEventUtil.subscriber = commonEventSubscriber;
        hilog.info(domainId, logTag, 'Succeeded in getting subscriber.');

        // 订阅公共事件
        try {
          commonEventManager.subscribe(CommonEventUtil.subscriber, CommonEventUtil.subscribeCallBack);
        } catch (error) {
          hilog.error(domainId, logTag, `Failed to subscribe. Code: ${error.code}, message: ${error.message}`);
        }

      })
      .catch((err: BusinessError) => {
        hilog.error(domainId, logTag, `Failed to create Subscriber. Code: ${err.code}, message: ${err.message}.`);
      });
  }

  /**
   * 订阅公共事件回调
   * @param error 错误信息
   * @param data 监听到的事件
   */
  private static subscribeCallBack(error: BusinessError, data: commonEventManager.CommonEventData) {
    if (error) {
      hilog.error(domainId, logTag, `Failed to subscribe. Code: ${error.code}, message: ${error.message}`);
      return;
    }
    hilog.info(domainId, logTag, `Succeeded in subscribing. ${data.event}`);
    // 如果当前订阅到是未成年人模式开启事件
    if (data.event === commonEventManager.Support.COMMON_EVENT_MINORSMODE_ON) {
      AppStorage.setOrCreate('minorsProtectionMode', true);
      AppStorage.setOrCreate('availableTimeMode', true);
      return;
    }
    // 如果当前订阅到是未成年人模式关闭事件
    if (data.event === commonEventManager.Support.COMMON_EVENT_MINORSMODE_OFF) {
      AppStorage.setOrCreate('minorsProtectionMode', false);
      AppStorage.setOrCreate('availableTimeMode', true);
    }
  }
}
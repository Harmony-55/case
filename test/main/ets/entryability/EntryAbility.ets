/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
import { UIAbility } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { CommonEventUtil } from '../common/CommonEventUtil';

const STATUS_BAR_HEIGHT = 38; // 系统顶部避让高度预设值

const logTag: string = 'EntryAbility';
const domainId: number = 0x0000;

export default class EntryAbility extends UIAbility {
  private storage: LocalStorage = LocalStorage.getShared();

  onCreate(): void {
    hilog.info(domainId, logTag, 'Ability onCreate');
    this.storage = new LocalStorage();
    // 订阅未成年人模式公共事件
    CommonEventUtil.subscriberCommonEvent();
  }

  onDestroy(): void {
    hilog.info(domainId, logTag, 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(domainId, logTag, 'Ability onWindowStageCreate');
    // 1.获取应用主窗口。
    const windowClass: window.Window = windowStage.getMainWindowSync();
    // 2.设置沉浸式。
    const isLayoutFullScreen = true;
    windowClass.setWindowLayoutFullScreen(isLayoutFullScreen).then(() => {
      hilog.info(domainId, logTag, 'Succeeded in setting WindowLayoutFullScreen.');
    }).catch((error: BusinessError) => {
      hilog.error(domainId, logTag,
        `Failed to setWindowLayoutFullScreen. Code: ${error.code}, message: ${error.message}`);
    });
    // 3.或者系统顶部避让高度。
    try {
      const statusBarHeight = windowClass.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM).topRect.height;
      if(statusBarHeight > 0) {
        hilog.info(domainId, logTag, `StatusBarHeight: ${statusBarHeight}`);
        AppStorage.setOrCreate<number>('statusBarHeight', px2vp(statusBarHeight));
      } else {
        hilog.error(domainId, logTag, 'Failed to obtain the statusBarHeight.');
        AppStorage.setOrCreate<number>('statusBarHeight', STATUS_BAR_HEIGHT);
      }
    } catch (error) {
      hilog.error(domainId, logTag, 'Failed to obtain the statusBarHeight.');
      AppStorage.setOrCreate<number>('statusBarHeight', STATUS_BAR_HEIGHT);
    }

    windowStage.loadContent('pages/HomePage', this.storage, (error) => {
      if (error.code) {
        hilog.error(domainId, logTag,
          `Failed to load the content. errCode: ${error.code}, errMessage: ${error.message}`);
        return;
      }
      hilog.info(domainId, logTag, `Succeeded in loading the content.`);
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(domainId, logTag, 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(domainId, logTag, 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(domainId, logTag, 'Ability onBackground');
  }
}

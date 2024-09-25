/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
import { hilog } from '@kit.PerformanceAnalysisKit';
import { AvoidRepeatClick } from '../common/AvoidRepeatClick';
import { minorsProtection } from '@kit.AccountKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { promptAction } from '@kit.ArkUI';

const domainId: number = 0x0000;
const logTag: string = 'MinorsProtection';

@Component
export struct MinorsProtection {
  @Link minorsProtectionMode: boolean;
  @Link availableTimeMode: boolean;

  /**
   * 调用开启未成年人模式接口
   */
  private turnOnMinorsMode() {
    if (canIUse('SystemCapability.AuthenticationServices.HuaweiID.MinorsProtection')) {
      // 判断当前设备环境是否支持未成年人模式
      if (!minorsProtection.supportMinorsMode()) {
        hilog.info(domainId, logTag,
          'The current device environment does not support the youth mode, please check the current device environment.');
        return;
      }
      // 调用开启未成年人模式接口
      minorsProtection.leadToTurnOnMinorsMode(getContext(this))
        .catch((error: BusinessError<Object>) => {
          hilog.error(domainId, logTag,
            `Failed to turnOnMinorsMode Code: ${error.code}, message: ${error.message}`);
        });
    } else {
      hilog.info(domainId, logTag,
        'The current device does not support the invoking of the leadToTurnOnMinorsMode interface.');
    }
  }

  /**
   * 调用关闭未成年人模式接口
   */
  private turnOffMinorsMode() {
    if (canIUse('SystemCapability.AuthenticationServices.HuaweiID.MinorsProtection')) {
      // 判断当前设备环境是否支持未成年人模式
      if (!minorsProtection.supportMinorsMode()) {
        hilog.info(domainId, logTag,
          'The current device environment does not support the youth mode, please check the current device environment.');
        return;
      }
      minorsProtection.leadToTurnOffMinorsMode(getContext(this))
        .catch((error: BusinessError<Object>) => {
          hilog.error(domainId, logTag,
            `Failed to turnOffMinorsMode Code: ${error.code}, message: ${error.message}`);
          // 有错误码，弹出错误码提示
          promptAction.showToast({ message: `${error.code}:${error.message}` });
        });
    } else {
      hilog.info(domainId, logTag,
        'The current device does not support the invoking of the leadToTurnOffMinorsMode interface.');
    }
  }

  /**
   * 调用校验未成年人模式密码接口
   */
  private verifyMinorsProtectionCredential() {
    hilog.info(domainId, logTag, 'into verifyMinorsProtectionCredential');
    if (canIUse('SystemCapability.AuthenticationServices.HuaweiID.MinorsProtection')) {
      // 判断当前设备环境是否支持未成年人模式
      if (!minorsProtection.supportMinorsMode()) {
        hilog.info(domainId, logTag,
          'The current device environment does not support the youth mode, please check the current device environment.');
        return;
      }
      minorsProtection.verifyMinorsProtectionCredential(getContext(this))
        .then((result: boolean) => {
          hilog.info(domainId, logTag,
            `Succeeded in getting verifyMinorsProtectionCredential result: ${result.valueOf()}`);
          // 获取到校验结果，改变可用时长限制开关的状态
          if (result) {
            this.availableTimeMode = !this.availableTimeMode;
          }
        })
        .catch((error: BusinessError<Object>) => {
          promptAction.showToast({ message: error.message });
          hilog.error(domainId, logTag,
            `Failed to verify MinorsProtectionCredential, errCode: ${error.code}, errMessage: ${error.message}`);
        });
    } else {
      hilog.info(domainId, logTag,
        'The current device does not support the invoking of the verifyMinorsProtectionCredential interface.');
    }
  }

  build() {
    // 未成年模式
    Row() {
      Column() {
        Row() {
          Text($r('app.string.minorProtection'))
            .fontSize($r('sys.float.ohos_id_text_size_sub_title2'))
            .fontWeight(FontWeight.Medium)
            .height('50%')

          Button({ type: ButtonType.Normal }) {
            Toggle({ type: ToggleType.Switch, isOn: this.minorsProtectionMode })
              .selectedColor('#CE0E2D')
              .hitTestBehavior(HitTestMode.None)
          }
          .height(50)
          .width(50)
          .borderRadius(8)
          .onClick(() => {
            hilog.info(domainId, logTag, 'minorProtection onClick');
            AvoidRepeatClick.avoidRepeatClick(() => {
              // 如果当前是开启状态，用户点击开关，需要弹出提示框
              if (this.minorsProtectionMode) {
                AlertDialog.show(
                  {
                    title: '',
                    subtitle: '',
                    message: $r('app.string.closeMinorsTitle'),
                    autoCancel: true,
                    alignment: DialogAlignment.Center,
                    gridCount: 4,
                    offset: { dx: 0, dy: -20 },
                    primaryButton: {
                      value: $r('app.string.cancel'),
                      action: () => {
                        hilog.info(domainId, logTag, 'Callback when the first button is clicked');
                      }
                    },
                    secondaryButton: {
                      value: $r('app.string.close'),
                      action: () => {
                        // 用户点击去关闭，去调用关闭接口
                        this.turnOffMinorsMode();
                      }
                    },
                    cancel: () => {
                      hilog.info(domainId, logTag, 'Closed callbacks');
                    }
                  }
                )
              } else {
                // 去调用未成年人模式开启
                this.turnOnMinorsMode();
              }
            });
          })
          .backgroundColor(Color.Transparent)
        }.width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        Row() {
          Stack() {
            if (this.minorsProtectionMode) {
              Row() {
                Divider().strokeWidth(0.5)
              }
            }
          }
        }.width('100%')

        Row() {
          Stack() {
            // 仅当未成年人模式开启时，有该入口
            if (this.minorsProtectionMode) {
              Row() {
                Text($r('app.string.availableTime'))
                  .fontSize($r('sys.float.ohos_id_text_size_sub_title2'))
                  .fontWeight(FontWeight.Medium)
                  .height('50%')
                Button({ type: ButtonType.Normal }) {
                  Toggle({ type: ToggleType.Switch, isOn: this.availableTimeMode })
                    .selectedColor('#CE0E2D')
                    .hitTestBehavior(HitTestMode.None)
                }
                .height(48)
                .width(48)
                .borderRadius(8)
                .onClick(() => {
                  AvoidRepeatClick.avoidRepeatClick(() => {
                    // 调整设置需要校验密码
                    this.verifyMinorsProtectionCredential();
                  });
                })
                .backgroundColor(Color.Transparent)
              }.width('100%')
              .justifyContent(FlexAlign.SpaceBetween)
            }
          }
        }.width('100%')
      }
    }
    .width('100%')
    .height(this.minorsProtectionMode ? 112 : 56)
    .padding({
      left: 12,
      right: 12,
      top: 4,
      bottom: 4
    })
    .margin({ top: 16 })
    .backgroundColor(Color.White)
    .justifyContent(FlexAlign.SpaceBetween)
    .borderRadius(20)
    .width('100%')
    .constraintSize({
      minHeight: 56
    })

  }
}
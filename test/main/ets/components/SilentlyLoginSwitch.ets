/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
import { AvoidRepeatClick } from '../common/AvoidRepeatClick';
import { BusinessError } from '@kit.BasicServicesKit';
import { getUnionID, showErrorMessage } from '../common/Utils';

@Component
export struct SilentlyLoginSwitch {
  @Link isSilentLogin: boolean;
  onChange?: (unionID: string) => void; // 授权后更新用户信息的回调

  // 修改"是否使用静默登录"
  private updateIsSilentLogin() {
    getUnionID().then((unionID: string) => {
        // 修改开关状态
        this.isSilentLogin = !this.isSilentLogin;
        if(this.onChange !== undefined) {
          // 使用unionId更新用户数据
          this.onChange(unionID);
        }
      })
      .catch((error: BusinessError) => {
        showErrorMessage(error);
      })
  }

  build() {
    Row() {
      Text($r('app.string.use_hwid_silently_login'))
        .fontSize($r('sys.float.ohos_id_text_size_sub_title2'))
        .fontWeight(FontWeight.Medium)
        .height('100%')
      Row() {
        Button({ type: ButtonType.Normal }) {
          Toggle({ type: ToggleType.Switch, isOn: this.isSilentLogin })
            .selectedColor('#CE0E2D')
            .hitTestBehavior(HitTestMode.None)
        }
        .height(50)
        .width(50)
        .borderRadius(8)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          AvoidRepeatClick.avoidRepeatClick(() => {
            this.updateIsSilentLogin();
          });
        })
      }
    }
    .width('100%')
    .height(56)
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
  }
}
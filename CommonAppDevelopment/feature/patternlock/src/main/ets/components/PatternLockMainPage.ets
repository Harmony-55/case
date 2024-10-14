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
import { vibrator } from '@kit.SensorServiceKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { LengthUnit } from '@kit.ArkUI';
import { AppRouter, DynamicsRouter } from '@ohos/dynamicsrouter';
import { PatternLockComponent } from './PatternLockComponent';

@AppRouter({ name: 'patternlock/PatternLockMainPage' })
@Component
export struct PatternLockMainPage {
  // 初始密码：解锁图案为大写字母Z
  @State initalPasswords: number[] = [0, 1, 2, 4, 6, 7, 8];
  @State passwords: number[] = [];
  // 主页上方提示信息
  @State message: ResourceStr = $r('app.string.pattern_lock_message_1');
  // PatternLock组件控制器，可用于控制组件状态重置
  private patternLockController: PatternLockController = new PatternLockController();

  onPageHide(): void {
    // 重置密码锁状态
    this.patternLockController.reset();
    this.message = $r('app.string.pattern_lock_message_1');
  }

  startVibrator(vibratorCount?: number) {
    try {
      vibrator.startVibration({
        // 设置为'preset'，可使用系统预置振动效果
        type: 'preset',
        // 当前仅支持一种预置振动效果
        effectId: 'haptic.clock.timer',
        // 振动次数，默认振动1次
        count: vibratorCount && vibratorCount > 1 ? vibratorCount : 1
      }, {
        // 马达振动的使用场景
        usage: 'unknown'
      }, (error: BusinessError) => {
        if (error) {
          console.error(`Failed to start vibration. Code: ${error.code}, message: ${error.message}`);
        } else {
          console.info(`Success to start vibration.`);
        }
      })
    } catch (err) {
      const error: BusinessError = err as BusinessError;
      console.error(`An unexpected error occurred. Code: ${error.code}, message: ${error.message}`);
    }
  }

  build() {
    Column() {
      Column() {
        Text(this.message)
          .textAlign(TextAlign.Center)
          .fontSize($r('app.integer.pattern_lock_message_fontsize'))
      }
      .justifyContent(FlexAlign.Center)
      .height($r('app.string.pattern_lock_size_half'))
      .width($r('app.string.pattern_lock_size_full'))

      Column() {
        // 调用封装的图案锁屏组件
        PatternLockComponent({
          patternLockController: this.patternLockController,
          message: this.message,
          initalPasswords: this.initalPasswords,
          passwords: this.passwords,
          nextPagePath: 'patternlock/PatternLockNextPage'
        })
        Row({ space: 20 }) {
          Button($r('app.string.pattern_lock_button_1'))
            .onClick(() => {
              // 重置PatternLock状态
              this.patternLockController.reset();
              this.initalPasswords = [];
              this.passwords = [];
              this.message = $r('app.string.pattern_lock_message_8');
            })

          Button($r('app.string.pattern_lock_button_2'))
            .onClick(() => {
              // 重置PatternLock状态
              this.patternLockController.reset();
              this.initalPasswords = [0, 1, 2, 4, 6, 7, 8];
              this.passwords = [];
              this.message = $r('app.string.pattern_lock_message_9');
            })
        }
        .margin({ bottom: $r('app.integer.pattern_lock_row_margin') })
      }
      .justifyContent(FlexAlign.End)
      .width($r('app.string.pattern_lock_size_full'))
      .height($r('app.string.pattern_lock_size_half'))
    }
    .height($r('app.string.pattern_lock_size_full'))
    .width($r('app.string.pattern_lock_size_full'))
  }
}
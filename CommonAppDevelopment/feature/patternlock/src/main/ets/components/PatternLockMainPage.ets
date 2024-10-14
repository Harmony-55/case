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
import { LengthUnit, router } from '@kit.ArkUI';
import { AppRouter, DynamicsRouter } from '@ohos/dynamicsrouter';

/**
 * 图形锁屏案例，功能包含PatternLock组件使用及震动效果实现
 *
 * 实现逻辑：
 *  1.使用PatternLock组件展示图形密码锁界面
 *  2.在onPatternComplete事件中进行图形密码设置与验证
 *  3.使用startVibration接口实现震动效果
 *
 */
@AppRouter({ name: 'patternlock/PatternLockMainPage' })
@Component
export struct PatternLockMainPage {
  // 初始密码：解锁图案为大写字母Z
  initalPasswords: number[] = [0, 1, 2, 4, 6, 7, 8];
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
        // TODO: 设置为'preset'，可使用系统预置震动效果
        type: 'preset',
        // TODO: 当前仅支持一种预置震动效果
        effectId: 'haptic.clock.timer',
        // TODO: 震动次数，默认震动1次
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
        PatternLock(this.patternLockController)
          .border({
            radius: $r('app.integer.pattern_lock_border_radius')
          })// 设置组件的宽度和高度（宽高相同）
          .sideLength($r('app.integer.pattern_lock_side_length'))// 设置宫格中圆点的半径
          .circleRadius($r('app.integer.pattern_lock_circle_radius'))// 设置连线的宽度
          .pathStrokeWidth(14)// 设置连线的颜色
          .pathColor($r('app.color.pattern_lock_path_color'))// 设置宫格圆点在“激活”状态的填充颜色，“激活”状态为手指经过圆点但还未选中的状态
          .activeColor($r('app.color.pattern_lock_active_color'))// 设置宫格圆点在“选中“状态的填充颜色
          .selectedColor($r('app.color.pattern_lock_selected_color'))// 设置在完成密码输入后再次在组件区域按下时是否重置组件状态，默认为true
          .autoReset(true)// 设置宫格圆点在“激活”状态的背景圆环样式
          .activateCircleStyle({
            color: $r('app.color.pattern_lock_active_circle_color'),
            radius: {
              value: 18,
              unit: LengthUnit.VP
            },
            enableWaveEffect: true
          })// TODO: 密码输入选中宫格原点时触发该回调，在此时机调用震动接口
          .onDotConnect(() => {
            // 触发震动效果
            this.startVibrator();
          })// TODO: 密码输入结束时触发该回调，用于密码校验与设置
          .onPatternComplete((input: number[]) => {
            // 输入密码长度小于5位时，提示错误
            if (!input || input.length < 5) {
              this.message = $r('app.string.pattern_lock_message_2');
              this.startVibrator(2);
              // 设置图案密码错误
              this.patternLockController.setChallengeResult(PatternLockChallengeResult.WRONG);
              return;
            }

            if (this.initalPasswords.length > 0) {
              if (this.initalPasswords.toString() === input.toString()) {
                this.message = $r('app.string.pattern_lock_message_3');
                this.startVibrator();
                setTimeout(() => {
                  this.patternLockController.reset();
                  DynamicsRouter.pushUri('patternlock/PatternLockNextPage');
                }, 1000);
              } else {
                this.message = $r('app.string.pattern_lock_message_4');
                this.startVibrator(2);
                this.patternLockController.setChallengeResult(PatternLockChallengeResult.WRONG);
              }
            } else {
              // 当前处于第二次输入密码状态
              // 判断密码长度是否大于0
              if (this.passwords.length > 0) {
                if (this.passwords.toString() === input.toString()) {
                  this.initalPasswords = input;
                  this.passwords = [];
                  this.message = $r('app.string.pattern_lock_message_5');
                  this.patternLockController.setChallengeResult(PatternLockChallengeResult.CORRECT);
                  this.startVibrator();
                  setTimeout(() => {
                    this.patternLockController.reset();
                  }, 1000);
                } else {
                  this.message = $r('app.string.pattern_lock_message_6');
                  this.startVibrator(2);
                  this.patternLockController.setChallengeResult(PatternLockChallengeResult.WRONG);
                }
              } else {
                this.passwords = input;
                this.message = $r('app.string.pattern_lock_message_7');
              }
            }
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
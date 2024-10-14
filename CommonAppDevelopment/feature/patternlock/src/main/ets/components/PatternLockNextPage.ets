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
import { AppRouter, DynamicsRouter } from '@ohos/dynamicsrouter';

@AppRouter({ name: 'patternlock/PatternLockNextPage' })
@Component
export struct PatternLockNextPage {
  build() {
    Column() {
      Column() {
        Text($r('app.string.pattern_lock_message_new_page'))
          .fontSize($r('app.integer.pattern_lock_new_page_text_fontsize'))
          .margin({ top: $r('app.integer.pattern_lock_new_page_text_margin_top') })
      }
      .height($r('app.string.pattern_lock_message_new_page_height_up'))
      .width($r('app.string.pattern_lock_size_full'))

      Column() {
        Button($r('app.string.pattern_lock_button_3'))
          .width($r('app.integer.pattern_lock_button_width'))
          .onClick(() => {
            DynamicsRouter.popAppRouter();
          })
      }
      .height($r('app.string.pattern_lock_message_new_page_height_down'))
      .width($r('app.string.pattern_lock_size_full'))
    }
    .width($r('app.string.pattern_lock_size_full'))
    .height($r('app.string.pattern_lock_size_full'))
  }
}
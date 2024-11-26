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

import { customAnimationTabTest } from './feature/CustomAnimationTab.test';
import { expandTitleTest } from './feature/ExpandTitle.test';
import statusBarAnimationTest from './feature/StatusBarAnimation.test';
import pipWindowTest from './feature/PipWindow.test';

/**
 * 主要功能：引入添加feature中编写的测试用例
 */
export default function assembleTestCase() {
  // 视频悬浮窗
  pipWindowTest();
  // 标题下拉案例
  expandTitleTest();
  // 自定义动效tab案例
  customAnimationTabTest();
  // 状态栏动画案例
  statusBarAnimationTest();
}
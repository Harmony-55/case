/*
 * Copyright (c) 2025 Huawei Device Co., Ltd.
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

import { display } from "@kit.ArkUI";

// 屏幕高度
export const screenHeight: number = display.getDefaultDisplaySync().height;

// 屏幕宽度
export const screenWidth: number = display.getDefaultDisplaySync().width;

// 媒体列表横向间隔
export const GridRowGap: number = 1;

// 媒体列表竖向间隔
export const GridColumnGap: number = 1;

// 媒体列表列数
export const GridColumnCount: number = 4;
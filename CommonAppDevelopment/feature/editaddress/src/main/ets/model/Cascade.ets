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

/**
 * 省市区的数据结构
 * @param text 省名称（一级联动名称）
 * @param children 省对应的市区名称（二三级联动名称）
 */
export class Cascade {
  text: string = '';
  children: Array<Cascade> = [];

  constructor(text: string, children: Array<Cascade>) {
    this.text = text;
    this.children = children;
  }
}

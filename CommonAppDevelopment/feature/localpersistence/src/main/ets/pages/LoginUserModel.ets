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

// 用户数据模型
export class LoginUserModel {
  // 用户id
  userId: number;
  // 用户名称
  userName: string;

  constructor(userId: number = 0, userName: string = '') {
    this.userId = userId;
    this.userName = userName;
  }
}

// 登录的账号名
export const loginUserName = '188****8888';
// 登录的账号id
export const loginUserId = 1;
// data_preferences中用户信息key值
export const userModelKey = 'loginUserModel';
// data_preferences中preferences的key值
export const userPreferenceKey = 'loginUser';


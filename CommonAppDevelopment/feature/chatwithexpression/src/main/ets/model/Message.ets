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

import { BasicDataSource } from './BasicDataSource';

// 聊天内容样式
const META: string = '<meta name="viewport" content="width=device-width,user-scalable=no,initial-scale=1.0,minimum-scale=1.0,maximum-scale=1.0">';
const P_STYLE_PREFIX_1: string = '<p style="font-size: ';
const P_STYLE_PREFIX_2: string = ';  vertical-align: middle; width: auto; line-height: ';
const P_STYLE_PREFIX_3: string = ';">';
const P_STYLE_SUFFIX: string = '</p>';

// 聊天信息
export class MessageBase {
  msgBody: string = ''; // 消息体
  height: number = 0; // 消息高度
  width: number = 0; // 消息宽度
  isSelf: boolean = true; // 是否本人发言
  userName: string = ''; // 发言人信息
  profilePicture: string = '' // 发言人头像

  constructor(msg: string, self: boolean, width: number, height: number, userName: string, profilePicture: string, fontSize: number, lineHeight: number) {
    this.msgBody = META + P_STYLE_PREFIX_1 + fontSize.toString() + 'px' + P_STYLE_PREFIX_2 + lineHeight.toString() + 'px' + P_STYLE_PREFIX_3 + msg + P_STYLE_SUFFIX;
    this.isSelf = self;
    this.width = width;
    this.height = height;
    this.userName = userName;
    this.profilePicture = profilePicture;
  }

  toString(): string {
    return this.msgBody + '  ';
  }
}

export class TextDetailData extends BasicDataSource<MessageBase> {
  msgList: Array<MessageBase> = [];

  public totalCount(): number {
    return this.msgList.length;
  }

  public getData(index: number): MessageBase {
    return this.msgList[index];
  }

  public addData(index: number, data: MessageBase): void {
    this.msgList.splice(index, 0, data);
    this.notifyDataAdd(index);
  }

  public pushData(data: MessageBase): void {
    this.msgList.push(data);
    this.notifyDataAdd(this.msgList.length - 1);
  }
}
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
import { image } from '@kit.ImageKit';

/**
 * 好友数据结构
 */
export interface PersonData {
  // 用户wid，用户唯一标识字段
  wid: string;
  // 头像
  headImg: ResourceStr | image.PixelMap;
  // 用户昵称
  name: string;
}


/**
 * 会话数据结构
 */
export interface SessionData {
  // 会话ID，会话数据唯一标识字段
  wid: string;
  // 头像，群组或个人会话头像
  headImg: ResourceStr | image.PixelMap;
  // 会话名称
  name: string;
  // 最后一条消息简要内容
  lastMsg: string;
}

/**
 * 底部Tab栏数据结构
 */
export interface TabItem{
  // 常态按钮图标
  imgSrcNormal: ResourceStr;
  // 选中按钮图标
  imgSrcPress: ResourceStr;
  // tab图标文本
  tabText: ResourceStr;
}

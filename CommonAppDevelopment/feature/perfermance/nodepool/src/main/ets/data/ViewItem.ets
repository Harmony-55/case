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

// 瀑布流子组件数据结构
@Observed
export class ViewItem {
  index: number = 0; // 索引
  type: string = ''; // 卡片类型
  title: string = ''; // 标题
  coverImage: Resource | string = ''; // 封面图片
  positionIcon: Resource | string = ''; //定位图标
  positionTitle: string = ''; // 定位名称
  userIcon: Resource | string = ''; // 用户图标
  userName: string = ''; // 用户名
  likeIcon: Resource | string = ''; // 点赞图标
  likeCount: number = 0; // 点赞数
  rankTitle: string = ''; // 排名
  price: string = ''; // 价格
  comment: string = ''; //评论
  score: string = ''; //评分
  des: string = ''; //描述
  isLike: boolean = false; //点赞状态
}
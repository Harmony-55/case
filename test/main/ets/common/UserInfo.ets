/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
export interface UserInfo {
  isSilentLogin: boolean; // 是否使用静默登录
  avatar?: string; // 头像
  nickName?: string; // 昵称
  quickLoginAnonymousPhone?: string; // 匿名手机号
}
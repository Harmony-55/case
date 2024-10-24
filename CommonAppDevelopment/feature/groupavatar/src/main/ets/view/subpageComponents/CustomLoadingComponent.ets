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
import { GroupAvatarComponent } from '../GroupAvatarComponent/GroupAvatarComponent';

/**
 * 自定义loading组件，包含群头像绘制组件和loading动画组件，当前场景不显示组件，设置群组头像生成组件为隐藏状态
 *
 * 核心组件：
 * 1.GroupAvatarComponent: 自定义九宫格图片拼接组件
 * 2.selectGroupAvatars: 图片资源列表
 * 3.isHidden: 设置组件是否展示
 *
 * 使用说明：
 * 1.使用Stack堆叠组件进行场景布局
 * 2.组装九宫格头像拼接组件参数
 * 3.调用GroupAvatarComponent组件绘制群头像
 * 4.使用LoadingProgress实现loading动画
 *
 */
@Component
export struct CustomLoadingComponent {
  @Link selectGroupAvatars: Array<PixelMap | ResourceStr>;

  build() {
    // 使用堆叠组件，实现绘制组件在loading动画后执行
    Stack() {
      // 核心代码
      /**
       * 调用群头像拼接组件，用于群组头像拼接，生成九宫格样式的群组头像，并包含群头像PixelMap资源获取能力
       *
       * selectGroupAvatars: 图片列表
       * isHidden: 控制当前组件是否隐藏，根据实际场景选择。当前场景下，不需要展示群组头像，故隐藏且使用Stack组件堆叠在loading动画下方
       */
      GroupAvatarComponent({ selectGroupAvatars: this.selectGroupAvatars, isHidden: true })

      // loading弹框
      Column() {
        LoadingProgress()
          .color(Color.White)
          .width($r('app.integer.group_avatar_custom_loading_progress_size'))
          .height($r('app.integer.group_avatar_custom_loading_progress_size'))
        Text($r('app.string.group_avatar_loading_message'))
          .fontSize($r('app.integer.group_avatar_custom_loading_font_size'))
          .fontColor(Color.White)
      }
      .width($r('app.integer.group_avatar_custom_loading_size'))
      .height($r('app.integer.group_avatar_custom_loading_size'))
      .border({ radius: 20 })
      .backgroundColor($r('app.color.group_avatar_loading_background_color'))
      .justifyContent(FlexAlign.Center)
    }
    .width($r('app.string.group_avatar_full_size'))
    .height($r('app.string.group_avatar_full_size'))
    .zIndex(2)
  }
}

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
import { CustomLoadingComponent } from './subpageComponents/CustomLoadingComponent';
import { NavigationBarContent } from './subpageComponents/NavigationBarContent';
import { PersonContent } from './subpageComponents/PersonContent';
import { image } from '@kit.ImageKit';
import { PersonData, SessionData } from '../datasource/DataModel';
import { AppRouter, DynamicsRouter } from '@ohos/dynamicsrouter/Index';
import { GroupAvatarComponent } from './GroupAvatarComponent/GroupAvatarComponent';

/**
 * 发起群聊页面，包含导航栏、搜索组件（包含群成员列表）、好友列表、底部自定义按钮
 */
@AppRouter({ name: 'groupavatar/GroupAvatarAddPage' })
@Component
export struct GroupAvatarAddPage {
  @State selectPersonGroup: PersonData[] = [];
  @State selectGroupAvatars: Array<PixelMap | ResourceStr> = [];
  @State isLoading: boolean = false;
  sessionGroup: SessionData[] = AppStorage.get('sessionList') as SessionData[];

  build() {
    Stack() {
      if (this.isLoading) {
        CustomLoadingComponent({ selectGroupAvatars: this.selectGroupAvatars })
      }
      Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.End, justifyContent: FlexAlign.End }) {
        // 顶部导航栏
        NavigationBarContent({
          title: $r('app.string.group_avatar_add_page_title'),
          isMenu: false,
          isSearch: false
        })

        // 好友列表
        PersonContent({ selectPersonList: this.selectPersonGroup, selectGroupAvatars: this.selectGroupAvatars })

        // 自定义按钮
        Row() {
          Column() {
            Text(`完成${this.selectPersonGroup.length > 0 ? `(${this.selectPersonGroup.length})` : ''}`)
              .fontColor($r('app.color.group_avatar_white'))
              .fontSize($r('app.integer.group_avatar_bottom_font_size'))
          }
          .justifyContent(FlexAlign.Center)
          .height($r('app.integer.group_avatar_add_button_height'))
          .width($r('app.integer.group_avatar_add_button_width'))
          .backgroundColor(this.selectPersonGroup.length > 0 ?
          $r('app.color.group_avatar_add_page_button_background_color') :
          $r('app.color.group_avatar_add_page_button_disabled_background_color'))
          .border({ radius: 5 })
          .margin({ right: 15 })
          .onClick(() => {
            if (this.selectPersonGroup.length > 0) {
              // 开启loading组件
              this.isLoading = true;
              // 模拟网络请求操作，请求网络1500毫秒后得到数据，通知组件，变更列表数据
              setTimeout(() => {
                try {
                  // 调用截图封装函数进行左键截图
                  GroupAvatarComponent.screenshotComponent(this.getUIContext(), 'avatar_group', (pixelMap: image.PixelMap) => {
                    // 获取wid
                    let wid: string = '';
                    const lastSessionData: SessionData | undefined = this.sessionGroup[0];
                    if (lastSessionData) {
                      wid = Number.parseInt(lastSessionData.wid) + 1 + '';
                    } else {
                      wid = '10001';
                    }

                    // 获取组件名称
                    let groupName: string = '';
                    this.selectPersonGroup.forEach((item: PersonData) => {
                      if (groupName === '') {
                        groupName += item.name;
                      } else {
                        groupName += '、' + item.name;
                      }
                    });

                    // 获取最后一条信息
                    const lastMessage: string = `你邀请${groupName}加入了群聊`;

                    // 增加一条会话记录
                    this.sessionGroup.unshift({
                      wid: wid,
                      headImg: pixelMap,
                      name: groupName,
                      lastMsg: lastMessage
                    });

                    // 存储会话信息
                    AppStorage.setOrCreate('sessionList', this.sessionGroup);

                    // 关闭loading组件
                    this.isLoading = false;
                    // 返回会话首页
                    DynamicsRouter.popAppRouter();
                  })
                } catch (error) {
                  if (error) {
                    console.error(`the err is ${error.code},errMessage: ${error.message}`);
                    // 当组件截图报错时，直接关闭弹框，避免loading动画无法关闭
                    this.isLoading = false;
                  }
                }
              }, 1500);
            }
          })
        }
        .align(Alignment.Bottom)
        .width($r('app.string.group_avatar_full_size'))
        .height($r('app.integer.group_avatar_add_button_component_height'))
        .backgroundColor($r('app.color.group_avatar_add_page_button_component_background_color'))
        .justifyContent(FlexAlign.End)
      }
      .backgroundColor($r('app.color.group_avatar_white'))
      .width($r('app.string.group_avatar_full_size')).height($r('app.string.group_avatar_full_size'))
    }
  }
}
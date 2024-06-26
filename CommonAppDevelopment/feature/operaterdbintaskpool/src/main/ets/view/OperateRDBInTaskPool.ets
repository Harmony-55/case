/*
 * Copyright (c) 2024 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing,
 * software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import common from '@ohos.app.ability.common';
import { JSON } from '@kit.ArkTS';
import { logger } from '@ohos/common';
import { Contact } from '../model/Contact';
import { AppRouter } from '@ohos/dynamicsrouter/Index';
import { ContactDataSource } from '../model/DataSource';
import {
  taskPoolExecuteQuery,
  taskPoolExecuteBatchInsert,
  taskPoolExecuteInsert,
  taskPoolExecuteDelete
} from './TaskPool';

const context: common.Context = getContext(this).getApplicationContext();
const TAG = '[index] Database';
const DIVIDER_STROKE_WIDTH: number = 0.5; // 列表分割线宽度
const LAYOUT_WEIGHT: number = 1; // 列表分配多余空间

// 初始化通讯录数据
let originalContact: Contact = {
  'id': 1,
  'name': 'SunRen',
  'phone': '18888888888'
};

@AppRouter({ name: "operaterdbintaskpool/OperateRDBInTaskPool" })
@Component
export struct OperateRDBInTaskPool {
  @State dataArray: ContactDataSource = new ContactDataSource(); // 列表数据源
  sourceData: Array<Contact> = []; // 批量插入数组
  phoneNum: number = 18888888888; // 初始电话号码

  aboutToAppear(): void {
    // 创建100条数据，供批量插入使用
    for (let index = 0; index < 100; index++) {
      this.sourceData.push({
        'id': 1,
        'name': 'SunRen',
        'phone': (this.phoneNum++).toString()
      });
    }
  }

  // 列表头部视图
  @Builder
  itemHead(text: ResourceStr) {
    Text(text)
      .fontSize($r('app.integer.operate_rdb_in_taskpool_head_font_size'))
      .backgroundColor($r('app.color.operate_rdb_in_taskpool_head_background_color'))
      .width('100%')
      .padding($r('app.integer.operate_rdb_in_taskpool_head_padding'))
  }

  build() {
    Column() {
      Flex({ justifyContent: FlexAlign.SpaceBetween }) {
        // 单条数据插入按钮
        Button('insert', { type: ButtonType.Normal, stateEffect: true })
          .borderRadius($r('app.integer.operate_rdb_in_taskpool_button_border_radius'))
          .backgroundColor($r('app.color.operate_rdb_in_taskpool_button_background_color'))
          .width($r('app.integer.operate_rdb_in_taskpool_button_width'))
          .height($r('app.integer.operate_rdb_in_taskpool_button_height'))
          .onClick(async () => {
            // 单条数据插入操作
            taskPoolExecuteInsert(context, originalContact);
          })
        // 批量数据插入按钮
        Button('batch insert', { type: ButtonType.Normal, stateEffect: true })
          .borderRadius($r('app.integer.operate_rdb_in_taskpool_button_border_radius'))
          .backgroundColor($r('app.color.operate_rdb_in_taskpool_button_background_color'))
          .width($r('app.integer.operate_rdb_in_taskpool_button_width'))
          .height($r('app.integer.operate_rdb_in_taskpool_button_height'))
          .onClick(async () => {
            // 批量数据插入操作
            taskPoolExecuteBatchInsert(context, this.sourceData);
          })
        // 查询数据按钮
        Button('query', { type: ButtonType.Normal, stateEffect: true })
          .borderRadius($r('app.integer.operate_rdb_in_taskpool_button_border_radius'))
          .backgroundColor($r('app.color.operate_rdb_in_taskpool_button_background_color'))
          .width($r('app.integer.operate_rdb_in_taskpool_button_width'))
          .height($r('app.integer.operate_rdb_in_taskpool_button_height'))
          .onClick(async () => {
            // 数据查询操作
            taskPoolExecuteQuery(context).then((contact: Array<Contact>) => {
              logger.info(TAG, 'then_result' + JSON.stringify(contact));
              this.dataArray.clear();
              this.dataArray.pushData(contact);
            });
          })
      }
      .width('100%')
      .margin({ top: $r('app.integer.operate_rdb_in_taskpool_flex_margin') })
      .padding({
        left: $r('app.integer.operate_rdb_in_taskpool_flex_padding'),
        right: $r('app.integer.operate_rdb_in_taskpool_flex_padding')
      })

      // 数据列表
      List() {
        ListItemGroup({ header: this.itemHead($r('app.string.operate_rdb_in_taskpool_list_name')) }) {
          LazyForEach(this.dataArray, (item: Contact) => {
            ListItem() {
              Flex({ justifyContent: FlexAlign.SpaceBetween, alignItems: ItemAlign.Center }) {
                Text("Id:" + item.id + '  Name:' + item.name + '  Phone:' + item.phone)
                Image($r('app.media.operate_rdb_in_taskpool_close')).width(25).aspectRatio(1)
                  .onClick(() => {
                    // 数据删除操作
                    taskPoolExecuteDelete(context, item).then((isDelete: boolean) => {
                      if (isDelete) {
                        // 数据库删除成功后 操作列表数据源
                        this.dataArray.deleteData(item)
                      }
                    });
                  })
              }
              .padding({
                left: $r('app.integer.operate_rdb_in_taskpool_list_flex_padding'),
                right: $r('app.integer.operate_rdb_in_taskpool_list_flex_padding')
              })
            }
            .width('100%')
            .height($r('app.integer.operate_rdb_in_taskpool_list_item_height'))
          }, (item: Contact) => item.id.toString())
        }
        .divider({
          strokeWidth: DIVIDER_STROKE_WIDTH,
          color: $r('app.color.operate_rdb_in_taskpool_divider_color'),
          startMargin: $r('app.integer.operate_rdb_in_taskpool_list_start_margin'),
          endMargin: $r('app.integer.operate_rdb_in_taskpool_list_end_margin')
        })
      }
      .margin({ top: $r('app.integer.operate_rdb_in_taskpool_list_margin_top') })
      .layoutWeight(LAYOUT_WEIGHT)
      .sticky(StickyStyle.Header)
    }
    .width('100%')
    .height('100%')
  }
}

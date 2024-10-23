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

import rdb from '@ohos.data.relationalStore';
import promptAction from '@ohos.promptAction';
import type common from '@ohos.app.ability.common';
import { logger } from '@ohos/common';
import { Contact } from '../model/Contact';
import { ValuesBucket } from '@ohos.data.ValuesBucket';
import { STORE_CONFIG, SQL_CREATE_TABLE, TABLE_NAME } from '../constant/RdbConst';


const TAG = 'Database';

// TODO: 知识点：为保证插入并读取数据成功，建议一条数据不要超过2M。超出该大小，插入成功，读取失败。
class DatabaseConnection {
  private static instance: DatabaseConnection | undefined = undefined;
  public rdbStore: rdb.RdbStore | undefined = undefined;

  /**
   * 静态方法，用于获取数据库连接实例
   *
   * @returns 数据库实例
   */
  public static getInstance(): DatabaseConnection {
    if (!DatabaseConnection.instance) {
      DatabaseConnection.instance = new DatabaseConnection();
    }
    return DatabaseConnection.instance;
  }

  /**
   * 初始化数据库
   *
   * @param context 上下文
   */
  public async initRdbStore(context: common.Context): Promise<void> {
    logger.info(TAG, 'init rdbStore begin');
    if (!context) {
      logger.error(TAG, 'initRdbStore context is invalid');
      return;
    }

    if (this.rdbStore) {
      logger.info(TAG, 'rdbStore is exist');
      return;
    }

    try {
      this.rdbStore = await rdb.getRdbStore(context, STORE_CONFIG);
      logger.info(TAG, 'getRdbStore succeed');

      await this.createTable();
    } catch (err) {
      logger.info(TAG, `getRdbStore failed, err: ${err}`);
    }
  }

  /**
   * 创建数据库表
   */
  private async createTable(): Promise<void> {
    logger.info(TAG, 'create table begin');

    try {
      // 执行sql语句，联系人个各个属性设定
      if (this.rdbStore != undefined) {
        await this.rdbStore.executeSql(SQL_CREATE_TABLE)
        logger.info(TAG, 'create table succeed');
      }
    } catch (e) {
      logger.error(TAG, `create table failed,  err: ${e}`);
    }
  }

  /**
   * 单表查询数据库
   *
   * @param context 上下文
   * @param predicates predicates
   * @return ret | resultSet 结果
   */
  public async query(context: common.Context): Promise<Array<Contact>> {
    logger.info(TAG, 'query begin');

    if (!context) {
      logger.info(TAG, 'context is null or undefined');
      return [];
    }

    const predicates = new rdb.RdbPredicates(TABLE_NAME);
    if (predicates === null || predicates === undefined) {
      logger.info(TAG, 'predicates is null or undefined');
      return [];
    }

    if (!this.rdbStore) {
      logger.info(TAG, 'query rdbStore is null');
      await this.initRdbStore(context);
    } else {
      try {
        this.rdbStore = await rdb.getRdbStore(context, STORE_CONFIG);
        // 默认查询所有列
        let resultSet: rdb.ResultSet = await this.rdbStore.query(predicates);
        logger.info(TAG, 'result is ' + JSON.stringify(resultSet.rowCount));
        // 处理查询到的结果数组
        return this.getListFromResultSet(resultSet);
      } catch (e) {
        logger.error(TAG, 'query result error:' + JSON.stringify(e));
      }

    }
    return [];
  }

  /**
   * 批量插入数据库
   */
  public async batchInsertData(context: common.Context, array: Array<Contact>): Promise<void> {
    logger.info(TAG, 'batch insert begin');
    if (!context) {
      logger.info(TAG, 'context is null or undefined');
    }

    const predicates = new rdb.RdbPredicates(TABLE_NAME);
    if (predicates === null || predicates === undefined) {
      logger.info(TAG, 'predicates is null or undefined');
    }

    if (!this.rdbStore) {
      logger.info(TAG, 'batch insert rdbStore is null');
      await this.initRdbStore(context);
    }

    let valueBuckets: Array<ValuesBucket> = [];

    for (let index = 0; index < array.length; index++) {
      let contactItem = array[index] as Contact;
      let value1 = contactItem.name;
      let value2 = contactItem.phone;

      const valueBucket: ValuesBucket = {
        'name': value1,
        'phone': value2
      }
      valueBuckets.push(valueBucket);
    }

    if (this.rdbStore != undefined) {
      let ret = await this.rdbStore.batchInsert(TABLE_NAME, valueBuckets)
      logger.info(TAG, `batch insert done:${ret}`);
      promptAction.showToast({
        message: '批量数据100条插入成功',
        duration: 2000
      });
    }
  }

  /**
   * 插入数据库
   */
  public async insertData(context: common.Context, Contact: Contact): Promise<void> {
    logger.info(TAG, 'insert begin');
    if (!context) {
      logger.info(TAG, 'context is null or undefined');
    }

    const predicates = new rdb.RdbPredicates(TABLE_NAME);
    if (predicates === null || predicates === undefined) {
      logger.info(TAG, 'predicates is null or undefined');
    }

    if (!this.rdbStore) {
      logger.info(TAG, 'insert rdbStore is null');
      await this.initRdbStore(context);
    }

    let value1 = Contact.name;
    let value2 = Contact.phone;

    const valueBucket: ValuesBucket = {
      'name': value1,
      'phone': value2
    }

    if (this.rdbStore != undefined) {
      let ret = await this.rdbStore.insert(TABLE_NAME, valueBucket, rdb.ConflictResolution.ON_CONFLICT_REPLACE)
      logger.info(TAG, `insert done:${ret}`);
      promptAction.showToast({
        message: '单条数据插入成功',
        duration: 2000
      });
    }
  }

  /**
   * 删除操作
   */
  public async deleteData(context: common.Context, Contact: Contact): Promise<boolean> {
    logger.info(TAG, 'delete begin');
    if (!context) {
      logger.info(TAG, 'context is null or undefined');
    }

    const predicates = new rdb.RdbPredicates(TABLE_NAME);
    if (predicates === null || predicates === undefined) {
      logger.info(TAG, 'predicates is null or undefined');
    }

    if (!this.rdbStore) {
      logger.info(TAG, 'delete rdbStore is null');
      await this.initRdbStore(context);
    } else {
      try {
        predicates.or().equalTo('id', Contact.id);
        let row = await this.rdbStore.delete(predicates);
        logger.info(TAG, `delete contact success:${row}`);
      } catch (e) {
        logger.error(TAG, 'delete failed:', JSON.stringify(e));
        promptAction.showToast({
          message: JSON.stringify(e),
          duration: 2000
        });
        return false;
      }
      promptAction.showToast({
        message: '删除数据库id：' + Contact.id,
        duration: 2000
      });
      return true;
    }
    return false;
  }

  // 处理数据格式
  getListFromResultSet(resultSet: rdb.ResultSet): Array<Contact> {
    // 声明结果变量
    let contacts: Array<Contact> = [];
    // 进入结果集的第一行
    resultSet.goToFirstRow();
    // 如果没有结束就继续遍历
    while (!resultSet.isEnded) {
      // 读取各个属性，初始化临时变量contact
      let contact: Contact = {
        'id': resultSet.getDouble(resultSet.getColumnIndex('id')),
        'name': resultSet.getString(resultSet.getColumnIndex('name')),
        'phone': resultSet.getString(resultSet.getColumnIndex('phone'))
      }
      if (!contacts.includes(contact)) {
        // 如果数据集合中没有这条数据就添加进去
        contacts.push(contact);
      }
      // 进入下一行
      resultSet.goToNextRow();
    }
    // 数据整合完毕就释放资源
    resultSet.close();
    logger.info(TAG, 'contacts number is ' + contacts.length);
    // 返回整合的联系人数据
    promptAction.showToast({
      message: '数据库查询结束共' + contacts.length + '条',
      duration: 2000
    });
    return contacts
  }
}

export default DatabaseConnection;


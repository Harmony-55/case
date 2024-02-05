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

import data_preferences from '@ohos.data.preferences';
import { LoginUserModel, userModelKey, userPreferenceKey } from './LoginUserModel';
import { logger } from '@ohos/base';

/**
 * 登录信息本地持久化
 * data_preferences用户首选项来存储用户信息
 * AppStorage用来对全局登陆状态进行判断
 */

const TAG: string = 'localDataManager';

// 本地持久化管理工具
export class LocalDataManager {
  // 获取用户数据
  static getLoginUserModel(context: Context, callback: (userData: LoginUserModel) => void) {
    let userDataString: string = ''
    let temUserData = new LoginUserModel()
    try {
      // 获取Preferences实例
      let promise = data_preferences.getPreferences(context, userPreferenceKey);
      promise.then((object) => {
        try {
          // 从缓存的Preferences实例中获取键对应的值，默认为空字符串
          let namePromise = object.get(userModelKey, '')
          namePromise.then((data) => {
            userDataString = data as string;
            // 如果本地存有用户信息的json字符串，转为LoginUserModel类对象。
            if (userDataString.length > 0) {
              temUserData = JSON.parse(userDataString) as LoginUserModel;
            }
            callback(temUserData)
            logger.info(TAG, 'succeeded in getting value : ' + data);
          }).catch((err: Error) => {
            callback(temUserData)
            logger.info(TAG, 'Failed to get value  code = ' + err.name + ', message = ' + err.message);
          })
        } catch (err) {
          callback(temUserData)
          logger.info(TAG, 'Failed to get value  code = ' + err.code + ', message = '+ err.message);
        }
        logger.info(TAG, 'succeeded in getting preferences')
      }).catch((err: Error) => {
        callback(temUserData)
        logger.info(TAG, 'Failed to get preferences. code = ' + err.name + ', message = '+ err.message);
      })
    } catch (err) {
      callback(temUserData)
      logger.info(TAG, 'Failed to get preferences. code = ' + err.code + ', message = '+ err.message);
    }
  }

  // 登录时，设置用户数据
  static setLoginUserModel(context: Context, userData: LoginUserModel, callback: () => void) {
    try {
      // 获取Preferences实例
      let promise = data_preferences.getPreferences(context, userPreferenceKey);
      promise.then((object) => {
        try {
          // 将数据写入缓存的Preferences实例中
          let setPromise = object.put(userModelKey, JSON.stringify(userData));
          setPromise.then(() => {
            // 可通过flush将Preferences实例持久化
            let flushPromise = object.flush();
            flushPromise.then(() => {
              // 使用AppStorage设置全局登录用户信息
              AppStorage.setOrCreate<LoginUserModel>(userModelKey, userData)
              callback()
              logger.info(TAG,'Succeeded in flushing');
            }).catch((err: Error) => {
              logger.info(TAG, 'Failed to flush. code =' + err.name + ', message = '+ err.message);
            })
            logger.info(TAG, 'success to putting value');
          }).catch((err: Error) => {
            logger.info(TAG, 'Failed to putting value code =' + err.name + ', message = '+ err.message);
          })
        } catch (err) {
          logger.info(TAG, 'Failed to putting value of  code =' + err.code + ', message = '+ err.message);
        }
        logger.info(TAG, 'succeeded in getting preferences');
      }).catch((err: Error) => {
        logger.info(TAG, 'Failed to get preferences. code =' + err.name + ', message = '+ err.message);
      })
    } catch (err) {
      logger.info(TAG, 'Failed to get preferences. code =' + err.code + ', message = '+ err.message);
    }
  }

  // 退出登录
  static unLogin(context: Context, callback: () => void) {
    try {
      // 获取Preferences实例
      let promise = data_preferences.getPreferences(context, userPreferenceKey);
      let temUserData = new LoginUserModel()
      promise.then((object) => {
        try {
          // 从缓存的Preferences实例中删除名为给定Key的存储键值对
          let deletePromise = object.delete(userModelKey);
          deletePromise.then(() => {
            // 可通过flush将Preferences实例持久化
            let flushPromise = object.flush();
            flushPromise.then(() => {
              // 将已保存的用户信息设为空信息
              AppStorage.setOrCreate<LoginUserModel>(userModelKey, temUserData)
              callback()
              logger.info(TAG, 'Succeeded in flushing');
            }).catch((err: Error) => {
              logger.info(TAG, 'Failed to flush. code =' + err.name + ', message = '+ err.message);
            })
            logger.info(TAG, 'Succeeded in delete value ');
          }).catch((err: Error) => {
            logger.info(TAG, 'Failed to delete value code =' + err.name + ', message = '+ err.message);
          })
        } catch (err) {
          logger.info(TAG, 'Failed to delete value code =' + err.code + ', message = '+ err.message);
        }
        logger.info(TAG, 'succeeded in getting preferences');
      }).catch((err: Error) => {
        logger.info(TAG, 'Failed to get preferences. code =' + err.name + ', message = '+ err.message);
      })
    } catch (err) {
      logger.info(TAG, 'Failed to get preferences. code =' + err.code + ', message = '+ err.message);
    }
  }
}


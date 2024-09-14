/*
 * Copyright (C) 2022 Huawei Device Co., Ltd.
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
import fs from '@ohos.file.fs';
import CryptoJS from "crypto-js"
import { DiskCacheEntry } from './DiskCacheEntry'
import { FileUtils } from './FileUtils'

export class DiskLruCache {
  // 缓存数据最大值
  private maxSize: number = 300 * 1024 * 1024;

  // 缓存文件路径地址
  private path: string = '';

  // 当前缓存数据值
  private size: number = 0;

  // 缓存数据集合
  private cacheMap: Map<string, DiskCacheEntry> = new Map<string, DiskCacheEntry>();

  private constructor(path: string, maxSize: number) {
    this.path = path;
    this.maxSize = maxSize;
    this.initStatus();
  }

  /**
   * 初始化状态，如果
   *
   * @param context 上下文
   * @param maxSize 缓存数据最大值，默认值为300M
   */
  initStatus() {
    let fileNameArr:Array<string> = FileUtils.getFilesInDir(this.path);
    let fileStatArr:Array<fs.Stat> = [];
    let uidToNameMap:Map<number, string> = new Map();

    fileNameArr.forEach((fileName): void => {
      let stat:fs.Stat = FileUtils.getFileStat(fileName);
      uidToNameMap.set(stat.uid, fileName);
      fileStatArr.push(stat);
      stat.uid
    })
    // 按修改时间排序
    fileStatArr.sort((stat1, stat2): number => {
      return stat1.mtime - stat2.mtime
    })
    // 计算缓存大小
    this.size = fileStatArr.reduce<number>((cacheSize:number, stat:fs.Stat):number => {
      // 按时间顺序设置cacheMap
      let filename = uidToNameMap.get(stat.uid) as string;
      let diskCacheEntry:DiskCacheEntry = new DiskCacheEntry(filename, stat.size);
      this.cacheMap.set(filename, diskCacheEntry);

      return cacheSize + stat.size
    }, 0)

  }


}
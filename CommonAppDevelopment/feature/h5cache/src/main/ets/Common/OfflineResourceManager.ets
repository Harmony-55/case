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

import { util } from '@kit.ArkTS';
import { common, Context } from '@kit.AbilityKit';
import { buffer } from '@kit.ArkTS';
import { fileIo as fs, ReadOptions, ListFileOptions } from '@kit.CoreFileKit';
import { DiskLruCache } from '../../../../oh_modules/@ohos/disklrucache'
// js加密库
import CryptoJS from "crypto-js"


// const filesDir:string = context.getApplicationContext().filesDir;
// const gloContext:Context = context
const textualData:Array<string> = ['js', 'json', 'css'];

export type ResponseDataType = ArrayBuffer | string;
export interface OfflineResourceManagerConfig{
  offlinePath?: string,
  // 内存缓存大小
  memoryCacheCapacity?: number,
  // 硬盘缓存大小
  diskCacheCapacity?: number
}

type MemoryCacheType = util.LRUCache<string, ResponseDataType>;
type DiskCacheType = DiskLruCache;

function fetchFromMemory(url:string, cache: MemoryCacheType): null | ResponseDataType {
  let res = cache.get(url);
  if(!res) {
    return null;
  }
  return res;
}

function fetchFromDisk(url:string, cache:DiskCacheType): null | ResponseDataType {
  let res = cache.get(url)
  if(!res)
    return null
  return res
}

function fetchFromOfflineResource(url:string, filesDir:string): null| ResponseDataType{
  let srcFile = fs.openSync(filesDir + '/' + url, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
  let stat = fs.statSync(filesDir + '/' + url)
  let bufSize = stat.size;
  if(bufSize === 0) {
    return null;
  }
  let readSize = 0;
  let arrayBuffer = new ArrayBuffer(bufSize);
  let readOptions: ReadOptions = {
    offset: readSize,
    length: bufSize
  }
  fs.readSync(srcFile.fd, arrayBuffer, readOptions);
  return arrayBuffer
}

function submitToMemory(url:string, data:ResponseDataType, cache: MemoryCacheType) {
  cache.put(url, data);
}

function submitToDisk(url:string, data:ResponseDataType, cache: DiskCacheType) {
  cache.set(url, data)
}

function shortenUrl(url:string):string{
  return CryptoJS.MD5(url).toString();
}

export class OfflineResourceManager{
  public memoryCache: MemoryCacheType = new util.LRUCache();
  public diskLruCache:DiskCacheType;
  public offlinePath: string = '';

  constructor(offlineResourceManagerConfig:OfflineResourceManagerConfig) {
    let memoryCacheCapacity = offlineResourceManagerConfig.memoryCacheCapacity ?? 0;
    let diskCacheCapacity = offlineResourceManagerConfig.diskCacheCapacity ?? 0;
    let offlinePath = offlineResourceManagerConfig.offlinePath ?? '';
    let gloContext = getContext(this);
    this.diskLruCache = DiskLruCache.create(gloContext, diskCacheCapacity);
    this.memoryCache = new util.LRUCache();
    this.offlinePath = offlinePath;
  }

  submitToCache(url:string, data:ResponseDataType){
    let shortUrl = shortenUrl(url)
    submitToMemory(shortUrl, data, this.memoryCache)
    submitToDisk(shortUrl, data, this.diskLruCache)
  }

  fetchFromCache(url:string, type:string):null|ResponseDataType{
    let shortUrl = shortenUrl(url);

    let res = fetchFromMemory(shortUrl, this.memoryCache)
    if(!res) {
      res = fetchFromDisk(shortUrl, this.diskLruCache)
    }
    if(!res && this.offlinePath) {
      let resourceId = url.split('/').pop() as string;
      res = fetchFromOfflineResource(resourceId, this.offlinePath)
    }
    if(!res) return null

    if(textualData.indexOf(type)) {
      let len = (res as ArrayBuffer).byteLength;
      let buf = buffer.from(res, 0, len);
      return buf.toString();
    }
    return res
  }
}

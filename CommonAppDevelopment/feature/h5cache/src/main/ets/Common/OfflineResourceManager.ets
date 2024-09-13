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
import { buffer } from '@kit.ArkTS';
import { fileIo as fs, ReadOptions, ListFileOptions } from '@kit.CoreFileKit';
import { DiskLruCache } from '../cache/DiskLruCache'

// js加密库
import CryptoJS from "crypto-js"

// 文本资源类型
const textualData:Array<string> = ['js', 'json', 'css'];

// 响应数据类型
export type ResponseDataType = ArrayBuffer | string;

export interface OfflineResourceManagerConfig{
  offlinePath?: string,
  // 内存缓存大小
  memoryCacheCapacity?: number,
  // 硬盘缓存大小
  diskCacheCapacity?: number
}

// 内存管理器类型
type MemoryCacheType = util.LRUCache<string, ResponseDataType>;

// 磁盘管理器类型
type DiskCacheType = DiskLruCache;

/**
 * 从内存中取回数据
 *
 * @param key 键值
 * @param cache 内存缓存管理器
 */
function fetchFromMemory(key:string, cache: MemoryCacheType): null | ResponseDataType {
  let res = cache.get(key);
  if(!res) {
    return null;
  }
  return res;
}

/**
 * 从磁盘中取回数据
 *
 * @param key 键值
 * @param cache 磁盘缓存管理器
 */
function fetchFromDisk(key:string, cache:DiskCacheType): null | ResponseDataType {
  let res = cache.get(key)
  if(!res)
    return null
  return res
}

/**
 * 从离线包资源中取回数据
 *
 * @param url 文件名
 * @param filesDir 离线包文件路径
 */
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

/**
 * 保存数据到内存中
 *
 * @param key 键值
 * @param data 数据
 * @param cache 内存缓存管理器
 */
function submitToMemory(key:string, data:ResponseDataType, cache: MemoryCacheType) {
  cache.put(key, data);
}

/**
 * 保存数据到磁盘中
 *
 * @param key 键值
 * @param data 数据
 * @param cache 磁盘缓存管理器
 */
function submitToDisk(url:string, data:ResponseDataType, cache: DiskCacheType) {
  cache.set(url, data)
}

/**
 * 生成键值
 *
 * @param url 资源请求url
 */
function transferUrlToKey(url:string):string{
  return CryptoJS.MD5(url).toString();
}

export class OfflineResourceManager{
  // 内存缓存管理器
  public memoryCache: MemoryCacheType;
  // 磁盘缓存管理器
  public diskLruCache:DiskCacheType;
  // 离线包路径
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

  /**
   * 保存数据到内存和磁盘中
   *
   * @param url 资源请求url
   * @param data url对应的响应数据
   */
  submitToCache(url:string, data:ResponseDataType){
    let key = transferUrlToKey(url)
    submitToMemory(key, data, this.memoryCache)
    submitToDisk(key, data, this.diskLruCache)
  }

  /**
   * 从内存缓存、磁盘缓存和离线包中取回数据，按照内存缓存、磁盘缓存、离线包顺序依次查找
   * 如果是文本类型资源，需要将数据转化为字符串后返回
   *
   * @param url 资源请求url
   * @param data 请求的数据类型，js、png、css、json等
   */
  fetchFromCache(url:string, type:string):null|ResponseDataType{
    // 防止url过长或者包含非法字符导致意外错误，需要使用算法进行转化，这里使用md5算法
    let key = transferUrlToKey(url);

    // 按照内存缓存、磁盘缓存、离线包顺序依次查找资源
    let res = fetchFromMemory(key, this.memoryCache)
    if(!res) {
      res = fetchFromDisk(key, this.diskLruCache)
    }
    if(!res && this.offlinePath) {
      let resourceId = url.split('/').pop() as string;
      res = fetchFromOfflineResource(resourceId, this.offlinePath)
    }
    // 不存在返回null
    if(!res) return null

    // 如果是文本类型资源，数据转化成string后再返回
    if(textualData.indexOf(type)) {
      let len = (res as ArrayBuffer).byteLength;
      let buf = buffer.from(res, 0, len);
      return buf.toString();
    }
    return res
  }
}

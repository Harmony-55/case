/*
 * Copyright (c) 2025 Huawei Device Co., Ltd.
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

import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { dataSharePredicates } from '@kit.ArkData';
import { abilityAccessCtrl, common, PermissionRequestResult } from '@kit.AbilityKit';
import { image } from '@kit.ImageKit';
import { AlbumInfo, MediaInfo, PermissionResult } from '../constants/MeidaInfo';
import { logger } from './logger';

const phAccessHelper: photoAccessHelper.PhotoAccessHelper = photoAccessHelper.getPhotoAccessHelper(getContext());
const RECENT_ITEMS: string = "最近项目";
const ALBUM_IMAGE: string = "图片";
const ALBUM_VIDEO: string = "视频";
const ALBUM_FAV: string = "收藏";

// 媒体工具类
export class MediaUtils {
  /**
   * 根据相册获取媒体列表
   * @param album 相册对象，如果需要获取所有媒体列表，则传入undefined
   * @returns 相册下的媒体列表
   */
  static async getMediaList(album?: photoAccessHelper.Album): Promise<MediaInfo[]> {
    let mediaList: Array<MediaInfo> = [];
    let predicates: dataSharePredicates.DataSharePredicates = new dataSharePredicates.DataSharePredicates();
    // 需要获取的媒体信息的key值，详细信息可参考https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V13/js-apis-photoaccesshelper-V13#fetchoptions
    let fetchOptions: photoAccessHelper.FetchOptions = {
      fetchColumns: ['duration', 'width', 'height', 'date_modified', 'date_added', 'size', 'subtype'],
      predicates: predicates
    };

    let mediaListAssets: Array<photoAccessHelper.PhotoAsset> = [];
    let fetchResult: photoAccessHelper.FetchResult<photoAccessHelper.PhotoAsset> | undefined = undefined;
    try {
      if (album) {
        // 获取相册下的媒体列表
        fetchResult = await album.getAssets(fetchOptions);
        mediaListAssets = await fetchResult.getAllObjects();
      } else {
        // 获取所有的媒体列表
        fetchResult = await phAccessHelper.getAssets(fetchOptions);
        mediaListAssets = await fetchResult.getAllObjects();
      }
    } catch (err) {
      logger.error('getThumbnail failed with err: ' + err);
    }
    // 将系统返回的媒体列表转换为自定义类型
    mediaListAssets.forEach((media: photoAccessHelper.PhotoAsset) => {
      let item: MediaInfo = new MediaInfo();
      item.info = media;
      mediaList.push(item);
    });
    // 释放FetchResult实例并使其失效
    fetchResult?.close();
    return mediaList;
  }

  // 请求读取图库媒体权限
  static async requestPermission(context: common.UIAbilityContext): Promise<PermissionResult> {
    let atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
    let result: PermissionRequestResult =
      await atManager.requestPermissionsFromUser(context, ['ohos.permission.READ_IMAGEVIDEO']);
    if (result.authResults[0] === 0) {
      // 用户同意授权
      return PermissionResult.Agree;
    } else if (result.authResults[0] === -1) {
      if (result.dialogShownResults && result.dialogShownResults[0]) {
        // 用户首次拒绝授权
        return PermissionResult.Disagree;
      } else {
        // 用户拒绝授权后再次请求授权
        return PermissionResult.Retry;
      }
    } else {
      return PermissionResult.Retry;
    }
  }

  /**
   * 在Setting中获取授权
   * 首次申请授权时会弹出dialog，当用户拒绝后再次申请权限则不会弹出dialog，需要用户手动去设置中开启授权
   * @param context
   * @returns 授权结果
   */
  static async requestPermissionOnSetting(context: common.UIAbilityContext): Promise<PermissionResult> {
    let atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
    let result: Array<abilityAccessCtrl.GrantStatus> =
      await atManager.requestPermissionOnSetting(context, ['ohos.permission.READ_IMAGEVIDEO']);
    return result[0] === 0 ? PermissionResult.Agree : PermissionResult.Disagree;
  }

  /**
   * 获取相册列表
   * @returns
   */
  static async getAlbumList(): Promise<Array<AlbumInfo>> {
    let albumListReturn: Array<AlbumInfo> = [];
    albumListReturn.push(new AlbumInfo(RECENT_ITEMS, 0, '', undefined));

    let predicates: dataSharePredicates.DataSharePredicates = new dataSharePredicates.DataSharePredicates();
    // 设置需要查询的媒体的信息列
    let fetchOptions: photoAccessHelper.FetchOptions = {
      fetchColumns: ['uri', 'album_name'],
      predicates: predicates
    };
    // 获取所有系统相册
    let fetchResult: photoAccessHelper.FetchResult<photoAccessHelper.Album> =
      await phAccessHelper.getAlbums(photoAccessHelper.AlbumType.SYSTEM, photoAccessHelper.AlbumSubtype.ANY,
        fetchOptions);
    let albumList: Array<photoAccessHelper.Album> = await fetchResult.getAllObjects();
    // 将相册信息转换为自定义类型，由于获取不到系统相册的名字，所以会根据相册子类型进行数据自定义
    albumList.forEach(async (album: photoAccessHelper.Album) => {
      // 空相册不显示
      if (album.count > 0) {
        if (album.albumSubtype === photoAccessHelper.AlbumSubtype.VIDEO) {
          albumListReturn.push(new AlbumInfo(ALBUM_VIDEO, album.count, await MediaUtils.getVideoCover(album), album));
        }
        if (album.albumSubtype === photoAccessHelper.AlbumSubtype.IMAGE) {
          albumListReturn.push(new AlbumInfo(ALBUM_IMAGE, album.count, album.coverUri, album));
        }
        if (album.albumSubtype === photoAccessHelper.AlbumSubtype.FAVORITE) {
          albumListReturn.push(new AlbumInfo(ALBUM_FAV, album.count, album.coverUri, album));
        }
      }
    });
    // 获取所有的用户相册
    fetchResult =
      await phAccessHelper.getAlbums(photoAccessHelper.AlbumType.USER, photoAccessHelper.AlbumSubtype.ANY,
        fetchOptions);
    albumList = await fetchResult.getAllObjects();
    albumList.forEach((album: photoAccessHelper.Album) => {
      // 空相册不显示
      if (album.count > 0) {
        albumListReturn.push(new AlbumInfo(album.albumName, album.count, album.coverUri, album));
      }
    });
    fetchResult.close();
    return albumListReturn;
  }

  /**
   * 获取视频相册的封面
   * @param album
   * @returns 视频相册中首个视频缩略图，用于当作相册封面
   */
  static async getVideoCover(album: photoAccessHelper.Album): Promise<image.PixelMap> {
    let predicates: dataSharePredicates.DataSharePredicates = new dataSharePredicates.DataSharePredicates();
    let fetchOptions: photoAccessHelper.FetchOptions = {
      fetchColumns: ['duration', 'width', 'height', 'date_modified', 'date_added', 'size', 'subtype'],
      predicates: predicates
    };

    let fetchResult: photoAccessHelper.FetchResult<photoAccessHelper.PhotoAsset> =
      await album.getAssets(fetchOptions);
    let video: photoAccessHelper.PhotoAsset = await fetchResult.getFirstObject();
    let cover: image.PixelMap = await video.getThumbnail();
    return cover;

  }
}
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
import { image } from '@kit.ImageKit';

// 权限申请结果
export enum PermissionResult {
  Agree, Disagree, Retry
}

// 媒体信息
@Observed
export class MediaInfo {
  // 媒体信息
  info: photoAccessHelper.PhotoAsset | undefined = undefined;
  // 是否选中
  isSelected: boolean = false;
  // 选中序号
  selectedNumber: number = -1;
}

// 相册信息
@Observed
export class AlbumInfo {
  // 相册信息
  info: photoAccessHelper.Album | undefined = undefined;
  // 相册标题
  title: string;
  // 相册中媒体数量
  count: number;
  // 相册封面
  cover: ResourceStr | image.PixelMap | undefined;

  constructor(title: string, count: number, cover: ResourceStr | image.PixelMap,
    info: photoAccessHelper.Album | undefined) {
    this.title = title;
    this.count = count;
    this.cover = cover;
    this.info = info;
  }
}

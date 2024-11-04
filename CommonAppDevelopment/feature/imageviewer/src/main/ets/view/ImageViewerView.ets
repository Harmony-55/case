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


/**
 * 使用缩放图片组件样例
 *
 * 核心组件:
 * 1. ImageItemView
 *
 * 实现步骤:
 * 1. 使用matrix实现图片的缩放
 * 2. 使用offset实现组件的偏移
 * 3. 提前计算图片属性以便对组件属性进行设置
 * 4. Image.objectFile使用Cover以便图片能够超出其父组件显示（而不撑大父组件）——供增强需求：多张图片切换使用
 */

import { common } from '@kit.AbilityKit';
import { ImageViewerConstants } from '../constants/ImageViewerConstants';
import { PicturePreview } from './PicturePreview';

@Component
export struct ImageViewerViewComponent {
  @State isEnableSwipe: boolean = true;
  @Provide bgc: Color = Color.White;
  imageDataSource: CommonLazyDataSourceModel<string> = new CommonLazyDataSourceModel();
  context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
  swipeController: SwiperController = new SwiperController();

  aboutToAppear(): void {
    // const resourceDir: string = getContext(this).resourceDir;
    // let imageSource = resourceDir + '/' + ImageViewerConstants.IMAGE_NAME;
    let imageSource:string = $r("app.media.picturepreview_image") as ESObject;
    this.imageList.push(
      imageSource,
      imageSource,
      imageSource
    )
  }

  build() {
    PicturePreview({ imageList: this.imageList, listDirection: this.listDirection })
  }
}
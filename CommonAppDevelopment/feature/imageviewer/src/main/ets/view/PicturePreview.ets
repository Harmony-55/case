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


import { common } from '@kit.AbilityKit';
import { CommonLazyDataSourceModel } from '../model/CommonLazyDataSourceModel';
import { windowSizeManager } from '../utils/Managers';
import { PicturePreviewImage } from './PicturePreviewImage';


/**
 * 待修复
 *  1. 旋转后 y 轴移动，在某些时刻会卡顿一下，推测是边界判断有问题
 */
@Component
export struct PicturePreview {
  // 滑动方向
  @Prop listDirection: Axis = Axis.Vertical;
  // 外部传入的图片数据
  @Link @Watch('getListMaxLength') imageList: string[];
  // 背景颜色
  @State listBGColor: Color = Color.White;
  // 图片懒加载数据源
  @State lazyImageList:CommonLazyDataSourceModel<string> = new CommonLazyDataSourceModel();
  // 当前视图下标
  private listIndex: number = 0;
  // 图片数量
  private listMaxLength: number = 0;
  // list 滑动控制器
  private listScroll: ListScroller = new ListScroller();
  // list间距
  private listSpace: number = 10;
  // list滑动动画时长
  private listAnimationDuration:number = 500;

  // 获取图片数量和设置懒加载图片数据
  getListMaxLength() {
    this.listMaxLength = this.imageList.length;
    this.lazyImageList.clearAndPushAll(this.imageList)
  }

  // 改变偏移量
  setListOffset = (offset: number, animationDuration: number = 0) => {
    const WIN_SIZE = windowSizeManager.get();
    let principalAxisSize = this.listDirection === Axis.Horizontal ? WIN_SIZE.width : WIN_SIZE.height
    let principalAxisOffset = principalAxisSize * this.listIndex;
    let calculatedOffset = offset + principalAxisOffset;
    this.listScroll.scrollTo({
      yOffset: this.listDirection === Axis.Horizontal ? 0 : calculatedOffset,
      xOffset: this.listDirection === Axis.Horizontal ? calculatedOffset : 0,
      animation: {
        duration: animationDuration
      }
    })
  }
  // 改变到具体页面
  setListToIndex = (index: number) => {
    const WIN_SIZE = windowSizeManager.get();
    let nIndex = index;
    if (nIndex < 0) {
      nIndex = 0
    } else if (nIndex >= this.listMaxLength) {
      nIndex = this.listMaxLength - 1
    }
    this.listIndex = nIndex;
    let principalAxisSize = this.listDirection === Axis.Horizontal ? WIN_SIZE.width : WIN_SIZE.height
    let calculatedOffset = Math.abs(nIndex * principalAxisSize) + this.listSpace * nIndex;
    this.listScroll.scrollTo({
      yOffset: this.listDirection === Axis.Horizontal ? 0 : calculatedOffset,
      xOffset: this.listDirection === Axis.Horizontal ? calculatedOffset : 0,
      animation: {
        duration: this.listAnimationDuration
      }
    })
  }

  /**
   * 初始化数据源
   */
  aboutToAppear(): void {
    this.getListMaxLength()
  }

  build() {
    NavDestination() {
      List({ scroller: this.listScroll, space: this.listSpace }) {
        LazyForEach(this.lazyImageList, (imageUrl: string, index: number) => {
          ListItem() {
            PicturePreviewImage({
              imageUrl: imageUrl,
              listDirection: this.listDirection,
              setListOffset: this.setListOffset,
              setListToIndex: this.setListToIndex,
              imageIndex: index,
              imageMaxLength: this.listMaxLength,
              listBGColor: this.listBGColor
            })
          }
          .width("100%")
        })
      }
      .width("100%")
      .height("100%")
      .cachedCount(1)
      .listDirection(this.listDirection)
      .scrollBar(BarState.Off)
      .backgroundColor(this.listBGColor)
      .onClick(() => {
        this.listBGColor = this.listBGColor === Color.White ? Color.Black : Color.White;
      })
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      // 注意：边框不可去除,这一步是为了防止鸿蒙定位Y轴上移,等待华为修复
      .borderWidth(1)
      .borderColor(Color.Transparent)
    }
    .hideTitleBar(true)
  }
}


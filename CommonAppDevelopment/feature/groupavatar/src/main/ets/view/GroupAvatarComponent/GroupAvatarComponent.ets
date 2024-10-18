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
import { image } from '@kit.ImageKit';
import { GroupAvatarModel } from './GroupAvatarModel';

/**
 * 实现原理:
 * 1.使用divideImage2Group函数分割选择的用户头像数据，生成二维数组，已达到群头像排列方式，并设置图片宽高
 * 2.结合二位数组，嵌套2层ForEach组件实现纵向与横向的线性布局，绘制群头像
 * 3.设置id与visibility属性，用于隐藏组件及后续的组件截图
 */
/**
 * 九宫格群组头像生成组件
 *
 * 功能描述:
 * 1.传入图片列表后根据图片数量设置单张图片尺寸与排列方式
 * 2.展示或隐藏群头像拼接结果
 * 3.通过静态成员函数与组件ID进行组件截图
 *
 * @param { PersonData } selectPersonGroup - 选中的好友列表
 * @param { boolean } isHidden - 组件是否需要隐藏
 */
@Component
export struct GroupAvatarComponent {
  // 选中的好友列表
  @Link selectGroupAvatars: Array<PixelMap | ResourceStr>;
  // 组件是否需要隐藏
  @Prop isHidden: boolean;

  /**
   * 将选择的头像列表组装为二位数组，用于填充九宫格组件
   *
   * @param { PersonData[] } personGroup - 选择的用户列表
   * @returns { GroupAvatarModel[][] } 根据九宫格排列逻辑返回二位数组
   */
  divideImage2Group(personGroup: Array<PixelMap | ResourceStr>): GroupAvatarModel[][] {
    let imageGroup: GroupAvatarModel[][] = [];
    if (personGroup.length <= 4) {
      // 人数少于等于4时，显示两行两列
      imageGroup = this.divideGroupBySize(personGroup, 2);
    } else if (personGroup.length <= 9) {
      // 人数大于4时，显示三行三列
      imageGroup = this.divideGroupBySize(personGroup, 3);
    } else {
      // 人数大于9时，仅显示前9个头像
      imageGroup = this.divideGroupBySize(personGroup.slice(0, 9), 3);
    }
    return imageGroup;
  }

  /**
   * 根据群组数量判断排列方式
   *  当群成员人数大于4人，则成员头像为整体区域的1/3，按照九宫格排列
   *  当群成员人数小于等于5人，则成员头像为整体区域的1/2，按照四宫格排列
   *
   * @param { PersonData[] } personData - 用户数据列表
   * @param { number } rowSize - 需要显示的头像行数
   * @returns { GroupAvatarModel[][] } 根据九宫格排列逻辑返回二位数组
   */
  divideGroupBySize(personData: Array<PixelMap | ResourceStr>, rowSize: number): GroupAvatarModel[][] {
    const imageCount: number = personData.length;
    const imageGroup: GroupAvatarModel[][] = [];
    let imageWidth: number = 0;
    let imageHeight: number = 0;
    let rowCount: number = 0;
    let firstRowCount: number = 0;

    // 设置群成员头像大小与排列方式
    if (rowSize === 2) {
      imageWidth = 30;
      imageHeight = 30;
      rowCount = Math.floor(imageCount / 2);
      firstRowCount = imageCount % 2;
    } else if (rowSize === 3) {
      imageWidth = 20;
      imageHeight = 20;
      rowCount = Math.floor(imageCount / 3);
      firstRowCount = imageCount % 3;
    }

    // 组装第一组图片数据
    const firstRowGroup: GroupAvatarModel[] = [];
    for (let i = 0; i < firstRowCount; i++) {
      firstRowGroup.push({
        src: personData[i],
        width: imageWidth,
        height: imageHeight
      });
    }
    // 当取余为0时，不需要单独设置首行组件
    if (firstRowGroup.length > 0) {
      imageGroup.push(firstRowGroup);
    }

    // 根据排列方式与非首行数，组装剩余的图片数据
    for (let i = 0; i < rowCount; i++) {
      const fullRowImages: Array<PixelMap | ResourceStr> =
        personData.slice(firstRowCount + i * rowSize, firstRowCount + (i + 1) * rowSize);
      const fullRowGroup: GroupAvatarModel[] = [];
      fullRowImages.forEach((img: ResourceStr | image.PixelMap) => {
        fullRowGroup.push({
          src: img,
          width: imageWidth,
          height: imageHeight
        });
      });
      imageGroup.push(fullRowGroup);
    }
    return imageGroup;
  }

  /**
   * 静态截图封装接口
   *
   * @param { UIContext } uiContext - UIContext对象
   * @param { string } componentId - 需要截图的组件ID
   * @param { function } callback - 用户自定义数据处理回调函数
   */
  static screenshotComponent(uiContext: UIContext, componentId: string,
    callback: (image: image.PixelMap) => void): void {
    // TODO: 知识点：根据组件的id属性获取组件截图。仅真机或模拟器可用，当组件visibility属性值为Visibility.Hidden时不生效
    uiContext.getComponentSnapshot().get(componentId, (error: Error, pixelMap: image.PixelMap) => {
      if (error) {
        console.error(`Failed screenshot, errMessage: ${error.message}`);
      }
      callback(pixelMap);
    })
  }

  build() {
    // 绘制组件，用于绘制群组头像
    Column({ space: 2 }) {
      ForEach(this.divideImage2Group(this.selectGroupAvatars), (item: GroupAvatarModel[]) => {
        Row({ space: 2 }) {
          ForEach(item, (item: GroupAvatarModel) => {
            Image(typeof item.src === 'string' ? $rawfile(item.src) : item.src)
              .height(item.height)
              .width(item.width)
          })
        }
        .width($r('app.integer.group_avatar_custom_loading_drawing_size'))
        .justifyContent(FlexAlign.Center)
      })
    }
    // 设置组件ID，用于进行组件截图
    .id('avatar_group')
    .width($r('app.integer.group_avatar_custom_loading_drawing_size'))
    .height($r('app.integer.group_avatar_custom_loading_drawing_size'))
    .justifyContent(FlexAlign.Center)
    // 设置组件隐藏
    .visibility(this.isHidden ? Visibility.Hidden : Visibility.Visible)
  }
}

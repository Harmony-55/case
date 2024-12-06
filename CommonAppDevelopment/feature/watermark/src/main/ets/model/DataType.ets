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
import { font } from "@kit.ArkUI";

/**
 * 轮播图数据类
 */
export class DataType {
  id: string;
  source: Resource;
  type: string = 'image';

  constructor(id: string, source: Resource) {
    this.id = id;
    this.source = source;
  }
}

export class ImageDataType extends DataType {
  constructor(id: string, source: Resource) {
    super(id, source);
  }
}

export class VideoDataType extends DataType {
  constructor(id: string, source: Resource) {
    super(id, source);
    this.type = 'video';
  }
}

/**
 * 功能数据类
 */
export class FeatureDataType {
  image: Resource;
  text: ResourceStr;

  constructor(image: Resource, text: ResourceStr) {
    this.image = image;
    this.text = text;
  }
}

/**
 * 水印文本属性
 * @param text - 内容
 * @param fontSize - 字体大小
 * @param fontColor - 字体颜色
 * @param textAlign - 文本绘制中的文本对齐方式
 * @param textBaseline - 设置文本绘制中的水平对齐方式
 * @param offsetY - 水印纵轴位置
 * @param offsetX - 水印横轴位置
 */
export class TextModify {
  text: string;
  fontSize: string;
  fontColor: string;
  textAlign: CanvasTextAlign;
  textBaseline: CanvasTextBaseline;
  offsetX: number;
  offsetY: number;

  constructor(text: string, fontSize: string, fontColor: string, textAlign: CanvasTextAlign = 'center',
    textBaseline: CanvasTextBaseline = 'middle',
    offsetX: number = 0, offsetY: number = 0) {
    this.text = text;
    this.fontSize = fontSize;
    this.fontColor = fontColor;
    this.textAlign = textAlign ;
    this.textBaseline = textBaseline;
    this.offsetX = offsetX;
    this.offsetY = offsetY;
  }
}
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
import { curves } from "@kit.ArkUI";

/**
 * ClickIconItem 点击出现的图标项。
 * 包含唯一标识符、图标的资源引用以及其在界面上的位置信息。
 */
export interface ClickIconItem {
  id: string; // 图标唯一标识
  icon: Resource; // 图标资源
  position: Position; // 图标位置
}

/**
 * ScaleUpAndFadeOutOptions 点击时图标放大淡出动画的参数。
 */
export class ScaleUpAndFadeOutOptions {
  transitionInDuration: number = 200; // 入场动画时长
  transitionInScale: number = 0; // 入场缩放动画比例
  transitionInRotateAngle: number = 30; // 入场旋转抖动角度
  transitionInRotateCurve: ICurve = curves.springMotion(0.2, 0.3); // 入场旋转抖动动画曲线，使用弹性动画曲线
  transitionOutDuration: number = 400; // 出场动画时长
  transitionOutScale: number = 1.8; // 出场缩放动画比例
}

/**
 * MoveUpAndFadeOutOptions 点击时图标向上位移淡出动画的参数。
 */
export class MoveUpAndFadeOutOptions {
  transitionInDuration: number = 200; // 入场动画时长
  transitionInScale: number = 1.3; // 入场缩放动画比例
  transitionInRotateAngle: number = 30; // 入场旋转抖动角度
  transitionInRotateCurve: ICurve = curves.springMotion(0.2, 0.3); // 入场旋转抖动动画曲线，使用弹性动画曲线
  transitionOutDuration: number = 400; // 出场动画时长
  transitionOutTranslateY: number = -120; // 出场位移动画时长，负值向上，正值向下
  transitionOutScale: number = 1.5; // 出场缩放动画比例
}

/**
 * 定义动画类型枚举
 */
export enum IconAnimationType {
  ScaleUpAndFadeOut, // 放大淡出动画
  MoveUpAndFadeOut // 向上移动淡出动画
}

/**
 * Basic implementation of IDataSource to handle data listener
 * @implements {IDataSource}
 */
export class ClickIconDataSource implements IDataSource {
  private listeners: DataChangeListener[] = [];
  originDataArray: ClickIconItem[] = [];

  /**
   * 获取数组长度
   */
  public totalCount(): number {
    return this.originDataArray.length;
  }

  /**
   * 获取索引对应的数据
   * @param index 数组索引
   */
  public getData(index: number): ClickIconItem {
    return this.originDataArray[index];
  }

  /**
   * 在指定索引位置增加一个元素
   * @param index 数组索引
   */
  public addData(index: number, data: ClickIconItem): void {
    this.originDataArray.splice(index, 0, data);
    this.notifyDataAdd(index);
  }

  /**
   * 从数据头部移除一个元素
   */
  public shiftData(): void {
    this.originDataArray.shift();
    this.notifyDataDelete(0);
  }

  /**
   * 在数据尾部增加一个元素
   * @param data 元素对象
   */
  public pushData(data: ClickIconItem): void {
    this.originDataArray.push(data);
    this.notifyDataAdd(this.originDataArray.length - 1);
  }

  /**
   * 注册改变数据的控制器
   * @param listener 数据控制器
   */
  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener);
    }
  }

  /**
   * 注销改变数据的控制器
   * @param listener 数据控制器
   */
  unregisterDataChangeListener(listener: DataChangeListener): void {
    const pos = this.listeners.indexOf(listener)
    if (pos >= 0) {
      this.listeners.splice(pos, 1);
    }
  }

  /**
   * 通知控制器数据重新加载
   */
  notifyDataReload(): void {
    this.listeners.forEach((listener: DataChangeListener) => {
      listener.onDataReloaded();
    });
  }

  /**
   * 通知控制器数据增加
   * @param index 数组索引
   */
  notifyDataAdd(index: number): void {
    this.listeners.forEach((listener: DataChangeListener) => {
      listener.onDataAdd(index);
    })
  }

  /**
   * 通知控制器数据变化
   * @param index 数组索引
   */
  notifyDataChange(index: number): void {
    this.listeners.forEach((listener: DataChangeListener) => {
      listener.onDataChange(index);
    })
  }

  /**
   * 通知控制器数据删除
   * @param index 数组索引
   */
  notifyDataDelete(index: number): void {
    this.listeners.forEach((listener: DataChangeListener) => {
      listener.onDataDelete(index);
    })
  }

  /**
   * 通知控制器数据位置变化
   * @param from 起始位置
   * @param to 最终位置
   */
  notifyDataMove(from: number, to: number): void {
    this.listeners.forEach((listener: DataChangeListener) => {
      listener.onDataMove(from, to);
    })
  }
}
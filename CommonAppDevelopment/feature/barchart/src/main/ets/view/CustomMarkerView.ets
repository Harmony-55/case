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
import { EntryOhos, Highlight, IMarker, MPPointF } from '@ohos/mpchart';

/**
 * 自定义MarkerView弹窗。使用三方库中MarkerView源码，修改弹窗中字体大小
 */
export default class CustomMarkerView implements IMarker {
  private mOffset: MPPointF = new MPPointF();
  private mOffset2: MPPointF = new MPPointF();

  constructor() {
  }

  /**
   * 获取第一个偏移量对象
   */
  getOffset(): MPPointF {
    return this.mOffset;
  }

  /**
   * 根据给定的X和Y位置计算并返回第二个偏移量对象
   */
  getOffsetForDrawingAtPoint(posX: number, posY: number): MPPointF {
    let offset: MPPointF = this.getOffset();
    this.mOffset2.x = offset.x;
    this.mOffset2.y = offset.y;
    return this.mOffset2;
  }

  /**
   * 在指定位置绘制MarkerView弹窗
   */
  draw(c: CanvasRenderingContext2D, posX: number, posY: number, e: EntryOhos, highlight: Highlight) {
    let offset: MPPointF = this.getOffsetForDrawingAtPoint(posX, posY);
    c.save();
    // 修改MarkerView弹窗中字体大小
    c.font = "normal normal 10vp"
    let roundX = Number(e.getX().toFixed(1));
    let roundY = Number(e.getY().toFixed(1));
    let text: string = 'x:' + Math.round(roundX) + 'y:' + Math.round(roundY);
    let textMetrics: TextMetrics = c.measureText(text);
    let measureWidth: number = textMetrics.width;
    let measureHeight: number = textMetrics.height;
    let padding: number = 5;
    c.beginPath();
    c.fillStyle = '#bcbcbc';
    let left: number = posX + offset.x;
    let top: number = posY + offset.y;
    c.fillRect(left - measureWidth / 2 - padding, top - measureHeight - 4 * padding, measureWidth + 2 * padding,
      measureHeight + 3 * padding);
    if (measureWidth < 32) {
      measureWidth = 32;
    }
    if (measureHeight < 12) {
      measureHeight = 12;
    }
    c.beginPath();
    c.moveTo(left - 2 * padding, top - 2 * padding);
    c.lineTo(left, top + padding / 2);
    c.lineTo(left + 2 * padding, top - 2 * padding);
    c.fill();
    c.closePath();
    c.fillStyle = Color.Black;
    c.textAlign = 'center';
    c.fillText(text, left, top - 3 * padding);
    c.closePath();
    c.restore();
  }
}
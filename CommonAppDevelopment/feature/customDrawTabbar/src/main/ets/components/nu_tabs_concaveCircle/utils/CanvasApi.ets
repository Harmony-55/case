import { getMinWidth } from '../../../Utils/Functions';
import { CanvasClipGroove_type, CanvasCreateRectangle_type } from '../types/CanvasApiTypes';

export function CanvasCreateRectangle(obj: CanvasCreateRectangle_type) {
  // CanvasRenderingContext2D
  let ctx = obj.context;
  // canvas 宽度
  let cW = obj.context.width;
  // canvas 高度
  let cH = obj.context.height;
  // 半径
  let radius = cH / 3;
  // 矩形高度
  let chamferHeight = radius * 2
  ctx.clearRect(0, 0, cW, cH);
  ctx.beginPath()
  ctx.moveTo(0, 0)
  ctx.lineTo(cW, 0)
  ctx.lineTo(cW, cH)
  ctx.lineTo(0, cH)
  ctx.closePath()
  obj.context.fillStyle = obj.TabsBgColor // 设置填充颜色
  ctx.fill()
  ctx.closePath()
}

// 切割悬浮槽
export function CanvasClipGroove(obj: CanvasClipGroove_type) {
  // CanvasRenderingContext2D
  let ctx = obj.context;
  // canvas 宽度
  let cW = obj.context.width;
  // canvas 高度
  let cH = obj.context.height;

  // 半径
  let radius = getMinWidth(cW, cH, obj.menuLength) / 2;

  // 俩边圆的中心点
  let Center = obj.center || cW / 2;
  let aroundCenter = Math.sqrt(Math.pow(radius * 2, 2) - Math.pow(radius, 2))

  ctx.beginPath()

  // 左边圆弧线
  ctx.arc(Center - aroundCenter, radius, radius, (Math.PI * 1.5), -(Math.PI / 180) * 30)

  // 中间圆弧线
  ctx.arc(Center, 0, radius, (Math.PI / 180) * 30, (Math.PI / 180) * 120 + (Math.PI / 180) * 30)

  // 右边
  ctx.arc(Center + aroundCenter, radius, radius, Math.PI + (Math.PI / 180) * 30, (Math.PI * 1.5))

  ctx.closePath()


  // 应用剪裁路径
  ctx.clip()

  // 清除剪裁区域内的部分
  ctx.clearRect(0, 0, cW, cH);

}


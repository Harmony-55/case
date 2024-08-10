import { TabMenusInterface_IRequired } from '../Types/TabMenusInterface'

/**
 * 获取 图片地址
 * @param { TabMenusInterface_IRequired } item  - menu 选项
 * @param { number } index - 当前图片下标
 * @returns { PixelMap | ResourceStr | DrawableDescriptor }
 */

export function getImageUrl(item: TabMenusInterface_IRequired, index: number, selectIndex: number) {
  if (index == selectIndex) {
    if (item.selectImage) {
      return item.selectImage
    }
  }
  return item.image!
}

/**
 * 获取兼容性宽度
 * @param { number } width
 * @param { number } height
 * @param { number } menuLength
 * @returns { number } 适配当菜单数量，取菜单的宽度和tabs高度，把小数值返回作为后续使用
 */
export function getMinWidth(width: number, height: number, menuLength: number = 0): number {
  return Math.min(width / menuLength, height);
}

/**
 * 计算突起圆俩边倒角
 * @param { number } itemHeight - 悬浮球直径
 * @param { number } r - 倒角圆半径
 * @return { [string,string] } 坐标 [x,y] vp
 */

export function getChamferXY(itemHeight: number, r: number = 30): [number, number] {
  // 超出矩形高度
  let topH = itemHeight / 3;
  // 圆心距离Tabs上边高度
  let cenToTop = itemHeight / 2 - topH;
  // 倒角圆中心高度 y
  let chamferY = cenToTop + r;
  //   三角形斜边
  let sr = r + (itemHeight / 2)
  //   倒角圆水平坐标
  let chamferX = Math.sqrt(Math.pow(sr, 2) - Math.pow(chamferY, 2))
  return [chamferX, chamferY]
}
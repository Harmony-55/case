/**
 * canvas 底下矩形
 *    context CanvasRenderingContext2D 控制器
 *    height  整个 tabs 所占据的高度
 *    chamfer 左上和右上 是否有倒角  默认没有
 */

export interface CanvasCreateRectangle_type  {
  context: CanvasRenderingContext2D,
  // height?: number,
  chamfer?: number
  TabsBgColor: string | number | CanvasGradient | CanvasPattern
}

/**
 * canvas 中的 凹槽
 *    menuLength 菜单数量
 *    center 凹槽中心点
 */
export interface  CanvasClipGroove_type extends  Omit<CanvasCreateRectangle_type,"TabsBgColor">{
  menuLength: number
  center?: number
}

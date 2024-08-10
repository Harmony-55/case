/**
 * 修改 定位的x和y
 */
import { ChamferInfo } from '../Utils/CirclClass';

export interface RaisedCircle_setPostionXY_type {
  x?: number;
  y?: number
}

/**
 * 凸圆的类型
 */
export interface TabItemSelect_type {
  // tabBar 高度
  TabHeight: number,

  // 选中的下标
  selectIndex: number,

  // 圆和倒角信息
  Chamfer: ChamferInfo,

  // 选中的id
  selectBodyId: string,

  // 每个tabBar 的id前缀
  tabItemId: string,

  // tab背景色
  tabsBgColor: Color | number | string | Resource,

  // 选中背景色
  tabsSelectBgColor: Color | number | string | Resource
}
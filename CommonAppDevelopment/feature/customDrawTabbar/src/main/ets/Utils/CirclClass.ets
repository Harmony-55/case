import { RaisedCircle_setPostionXY_type } from '../Types/RaisedCircleTypes';
import { getChamferXY as util_getChamferXY, getMinWidth as util_getMinWidth } from './Functions';
import { componentUtils } from '@kit.ArkUI';

interface Circle_Class_constructor_type {
  width: number;
  height: number;
  menuLength: number
}

/**
 * 基础类
 */
@Observed
class Circle_Class {
  // 宽度
  @Track
  width: number;
  // 高度
  @Track
  height: number;
  // 记录tabs 有几个菜单
  @Track
  menuLength: number = 0;

  constructor(options: Circle_Class_constructor_type) {
    this.width = options.width;
    this.height = options.height;
    this.menuLength = options.menuLength;

  }

  // 获取兼容性的半径
  getMinWidth(): number {
    return util_getMinWidth(this.width, this.height, this.menuLength);
  }

  //   获取菜单选项的中间点
  getMenuCenterX(index: number) {
    let itemWidth = this.width / this.menuLength;
    let basicsX = itemWidth * index;
    return basicsX + itemWidth / 2;
  }
}

/**
 * 凹槽使用类
 */
@Observed
export class RaisedCircle extends Circle_Class {
  // X的定位
  @Track
  positionX: number = 0;
  // Y的定位
  @Track
  positionY: number = 0;
  // 旧的定位
  oldPositionX: number = 0
  oldPositionY: number = 0
  // 悬浮球半径
  @Track
  CircleRadius: number = 0;

  constructor(context: CanvasRenderingContext2D, menuLength: number) {
    super({
      width: context.width,
      height: context.height,
      menuLength: menuLength
    });
    this.initCircleRadius();
    this.resetXY();
  }

  getMinWidth(): number {
    // 因为 Canvas 球体比较小所以需要 / 2
    // 按道理来讲 应该不需要啊
    // 现在没时间研究了
    return util_getMinWidth(this.width, this.height, this.menuLength);
  }

  //   设置悬浮球半径 -- 比正常半径要小一圈
  initCircleRadius() {
    this.CircleRadius = this.getMinWidth() / 2 - 6
  }

  // 初始化  X Y
  resetXY() {
    this.positionY = -this.CircleRadius
    this.positionX = this.getAutoPositionX(0)
    this.oldPositionX = 0
    this.oldPositionY = 0
  }

  //   根据选项自动获取距离  X  值
  getAutoPositionX(index: number) {
    return this.getMenuCenterX(index) - this.CircleRadius
  }

  //   获取菜单选项的中间点
  getMenuCenterX(index: number) {
    let itemWidth = this.width / this.menuLength;
    let basicsX = itemWidth * index;
    return basicsX + itemWidth / 2;
  }

  //   设置坐标
  setPositionXY(obj: RaisedCircle_setPostionXY_type) {
    if (obj.x || obj.x === 0) {
      this.oldPositionX = this.positionX;
      this.positionX = obj.x;
    }
    if (obj.y || obj.y === 0) {
      this.oldPositionY = this.positionY
      this.positionY = obj.y;
    }
  }
}


/**
 * 凸起使用类
 */
@Observed
export class ChamferInfo extends Circle_Class {
  // 悬浮球直径
  @Track
  CircleDiameter: number = 0;
  // 悬浮球左右俩边倒角坐标
  @Track
  ChamferXY: [number, number] = [0, 0];
  // 悬浮球俩测倒角半径
  @Track
  ChamferRadius: number;

  constructor(context: componentUtils.ComponentInfo, menuLength: number, ChamferRadius: number = 30) {
    super({
      width: px2vp(context.size.width),
      height: px2vp(context.size.height),
      menuLength: menuLength
    });

    this.initCircleRadius();
    // 设置倒角半径
    this.ChamferRadius = ChamferRadius;
    this.getChamferXY();
  }

  //   设置悬浮球直径
  initCircleRadius() {
    this.CircleDiameter = this.getMinWidth();
  }

  //   获取俩边倒角中心位置
  getChamferXY() {
    this.ChamferXY = util_getChamferXY(this.CircleDiameter, this.ChamferRadius)
  }
}


/**
 * 凸起中选中时 图片Y轴偏移量
 */
@Observed
export class raised_selectImageInfo extends Circle_Class {
  // Y轴偏移量
  @Track
  OffsetY: number = 0;

  constructor(context: componentUtils.ComponentInfo) {
    super({
      width: px2vp(context.size.width),
      height: px2vp(context.size.height),
      menuLength: 0
    });
    this.OffsetY = px2vp(context.localOffset.y);
  }

  //   获取添加自身偏移量
  getCenterOffsetY() {
    return this.OffsetY + this.width / 2
  }
}



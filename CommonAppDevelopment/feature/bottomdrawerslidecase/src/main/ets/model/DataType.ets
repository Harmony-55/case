import { CommonConstants } from '../constants/CommonConstants';

export class BottomDrawerHeight {
  minHeight: number;
  middleHeight: number;

  constructor(minHeight: number = CommonConstants.BOTTOM_DRAWER_MIN_HEIGHT,
    middleHeight: number = CommonConstants.BOTTOM_DRAWER_MIDDLE_HEIGHT) {
    this.minHeight = minHeight;
    this.middleHeight = middleHeight;
  }
}
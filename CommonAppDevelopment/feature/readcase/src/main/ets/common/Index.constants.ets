import { IcolorItem } from "../model/Index.type";

export class Constants {
  // 工具条子项高度
  static readonly ITEM_HEIGHT: number = 60;
  // 工具条子项字体
  static readonly ITEM_FONTSIZE: number = 14;
}

// 主题色
export const THEME:IcolorItem[]=[
  {
    fontColor:"#000000",
    backgroundColor:"#f6f6f6",
    ItemBackgroundColor:"#eeeeee",
    ItemBackgroundColorActive:"#ffffff"
  },
  {
    fontColor:"#2f2f2f",
    backgroundColor:"#e9e2cf",
    ItemBackgroundColor:"#dcd5c2",
    ItemBackgroundColorActive:"#eee7d4"
  },
  {
    fontColor:"#2f2f2f",
    backgroundColor:"#e4f0d8",
    ItemBackgroundColor:"#dce8d0",
    ItemBackgroundColorActive:"#e2eed6"
  },
  {
    fontColor:"#cbcbcb",
    backgroundColor:"#0e0e0e",
    ItemBackgroundColor:"#202020",
    ItemBackgroundColorActive:"#606060"
  }
]
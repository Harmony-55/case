@Observed
export  class SetValue {
  // 公用对象赋值方法
  SetValue(vals:Object){
    try{
      let keys = Object.keys(vals);
      keys.forEach(key => {
        Object(this)[key] = Object(vals)[key]
      });
    }catch (e){

    }
  }
}
// 章节信息
@Observed
export  class ReadInfo extends  SetValue implements IReadInfo{
  book_id:number  = 0
  title: string  = ''
  sort: number  = 0
  is_end: boolean  = false
  isvip: number  = 0 //1需要vip
  is_buy: boolean = false //true 已购买
  chapter_id: number  = 0
  content: string  = ''
  price:number  = 0//解锁价格
}
export interface  IReadInfo{
  // 书籍id
  book_id:number
  // 标题
  title: string
  // 章节序号
  sort: number
  // 是否最后一章
  is_end: boolean
  // 是否需要vip 1需要vip
  isvip: number
  // 是否购买
  is_buy: boolean
  // 章节id
  chapter_id: number
  // 内容
  content: string
  //解锁价格
  price:number
}

// 左右翻页阅读列表
export interface  IReadList{
  title?:string
  text:string
}

// 颜色项
export interface  IcolorItem{
  // 字体颜色
  fontColor:ResourceColor,
  // 背景颜色
  backgroundColor:ResourceColor,
  // 工具条子项颜色
  ItemBackgroundColor:ResourceColor,
  // 工具条子项选中颜色
  ItemBackgroundColorActive:ResourceColor
}

// 主题
export enum ThemeColor {
  white,
  primrose,
  pistachio,
  black
}

import { IReadInfo } from '../model/Index.type';
import {  ReadInfoData } from './bookData/BookData';

/*
 * 章节详情模拟数据
 * @param {number} sort - 章节索引
 * */
export const readPageApi = (extraData:ESObject):Promise<IReadInfo> => {
  if(extraData.sort){
    ReadInfoData.sort = extraData.sort
    ReadInfoData.title = String(`第`+ReadInfoData.sort+`章`)
    ReadInfoData.is_buy = true
  }
  return new Promise(rev=>{
    rev(ReadInfoData)
  })
}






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

@Observed
export class Item {
  imgSrc: Resource;
  name: string;

  constructor(imgSrc: Resource, name: string) {
    this.imgSrc = imgSrc;
    this.name = name;
  }
}

@Observed
export class ItemList extends Array<Item> {
}

export class Model {
  itemList: ItemList = [];

  constructor(itemList: ItemList) {
    this.itemList = itemList;
  }
  public loadSource(): Array<Item> {
    let itemsDataArray: Array<Item> = []
    for (let index = 0; index < this.itemList.length; index++) {
      let item = this.itemList[index]
      itemsDataArray.push(new Item(item.imgSrc, item.name));
    }
    return itemsDataArray;
  }
  //初始化add数组
  public add(item: Item): void {
    this.itemList.push(new Item(item.imgSrc, item.name));
  }
}

const itemList: Item[] = [
  new Item($r('app.media.icon'), '654321'),
  new Item($r('app.media.icon'), '123456')
]

export function loadSource(): Array<Item> {
  let itemsDataArray: Array<Item> = []
  for (let index = 0; index < itemList.length; index++) {
    let item = itemList[index]
    itemsDataArray.push(new Item(item.imgSrc, item.name));
  }
  return itemsDataArray;
}
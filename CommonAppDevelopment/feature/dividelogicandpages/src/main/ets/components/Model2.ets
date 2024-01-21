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
export class Item2 {
  imgSrc: Resource;
  name: string;

  constructor(imgSrc: Resource, name: string) {
    this.imgSrc = imgSrc;
    this.name = name;
  }
}

@Observed
export class Model2 {
  ModelComposition: Item2[];
  constructor(ModelComposition: Item2[]) {
    this.ModelComposition = ModelComposition;
  }
  public loadSource2(): Array<Item2> {
    let itemsDataArray: Array<Item2> = []
    for (let index = 0; index < this.ModelComposition.length; index++) {
      let item = this.ModelComposition[index]
      itemsDataArray.push(new Item2(item.imgSrc, item.name));
    }
    return itemsDataArray;
  }

  //初始化add数组
  public add(item: Item2): void {
    this.ModelComposition.push(new Item2(item.imgSrc, item.name));
  }
}

const ModelComposition: Item2[] = [
  new Item2($r('app.media.icon'), '654321'),
  new Item2($r('app.media.icon'), '123456')
]

export function loadSource2(): Array<Item2> {
  let itemsDataArray: Array<Item2> = []
  for (let index = 0; index < ModelComposition.length; index++) {
    let item = ModelComposition[index]
    itemsDataArray.push(new Item2(item.imgSrc, item.name));
  }
  return itemsDataArray;
}
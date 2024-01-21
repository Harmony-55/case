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

import { Item, Model, loadSource } from './Model'
import { Item2, loadSource2 } from './Model2'
import ViewStruct from './ViewStruct';

@Entry
@Component
export struct MainPage {
  @State message: string = '77777';
  @State count: number = 0;
  @State itemList: Array<Item> = loadSource();
  @State model: Model = new Model(this.itemList);
  @State itemList2: Array<Item2> = loadSource2();
  @State model2: Model = new Model(this.itemList2);

  build() {
    Column() {
      Column() {
        //更新第一个模型的第一项的名字，并加入一个新品
        Button($r('app.string.add_huawei')).onClick(() => {
          this.message = this.message + (++this.count).toString();
          this.itemList[0].name = "1234567"
          this.model.add(new Item($r('app.media.huawei'), "777777"));
        })
        //显示自定义模型组件
        ViewStruct({model: $model})
      }.height('50%')
      Column() {
        //更新第一项图片和最后一项名字
        Button($r('app.string.to_huawei')).onClick(() => {
          this.itemList2[0].imgSrc = (this.itemList2[0].imgSrc.id == $r('app.media.huawei')
            .id ? $r('app.media.icon') : $r('app.media.huawei'))
          this.itemList2[1].name = this.itemList2[1].name + 0;
        })
        //显示自定义模型组件
        ViewStruct({model: $model2})
      }.height('50%')
    }
  }
}

/*
 * Copyright (c) 2024 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License")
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

import { clearHelperWeb, createNWeb, getNWeb, stopWebLoad } from '@ohos/utils';
import { DynamicsRouter } from '@ohos/dynamicsrouter/Index';
import { ARTICLE_TYPE, ArticleList } from './ArticleList';
import { SecondLevelCategory, ThirdLevelCategory, FourthLevelCategory } from '../model/CategoricalDataType';

@Extend(Column)
function ColumnStyle() {
  .width('100%')
  .borderRadius(24)
  .backgroundColor(Color.White)
  .padding({
    left: 12,
    right: 12,
    bottom: 4,
    top: 4
  })
  .align(Alignment.TopStart)
}

@Component
export default struct TabContentNavigation {
  @State categories: ThirdLevelCategory[] = new Array<ThirdLevelCategory>();
  @State helperUrl:string = ArticleList[0].url;

  aboutToAppear(): void {
    // createNWeb(this.helperUrl, this.getUIContext()); //半模态预加载web
    let arr: ThirdLevelCategory[] = new Array<ThirdLevelCategory>();
    ARTICLE_TYPE.forEach(item => {
      let childNodes: FourthLevelCategory[] = []
      if(item?.url){
        arr.push({
          title: item.title,
          url: item.url,
          childNodes: []
        })
        return
      }
      ArticleList.filter(i => i.belongType === item.type).forEach(i => {
        childNodes.push({
          title: i.title,
          url: i.url
        })
      })
      arr.push({
        title: item.title,
        childNodes: childNodes
      })
    })
    this.categories = arr
  }

  hasSecondLevelCategory(category: ThirdLevelCategory): boolean {
    return category ? true : false;
  }

  build() {
    List(){
      ForEach(this.categories, (thirdLevelCategory: ThirdLevelCategory) => {
        ListItem() {
          Column() {
            ThirdLevelNavigation({ thirdLevelCategory: thirdLevelCategory })
          }
          .ColumnStyle()
        }
        .margin({ top: 6, bottom: 6 })
      })
    }.padding({right:12})
  }
}

@Component
struct ThirdLevelNavigation {
  @State isUnfold: boolean = false;
  private thirdLevelCategory!: ThirdLevelCategory;
  private ThirdLevelNavigationIndex: number = 0;
  private secondLevelCategoryIndex: number = 0;

  build() {
    Column() {
      Row() {
        Text(this.thirdLevelCategory.title)
          .fontSize(16)
          .margin({ left: 16 })
          .fontFamily('HarmonyHeiTi-Medium')
          .fontColor($r('app.color.font_color_dark'))

        Blank()

        if (this.thirdLevelCategory.childNodes?.length > 0) {
          Image(this.isUnfold ? $r('app.media.ic_down_arrow') : $r('app.media.ic_right_arrow'))
            .width(this.isUnfold ? 24 : 12)
            .height(this.isUnfold ? 12 : 24)
            .margin({ right: this.isUnfold ? 0 : 6 })
        }
      }
      .height(56)
      .width('100%')
      .onClick(() => {
        if (this.thirdLevelCategory.childNodes?.length === 0) {
          DynamicsRouter.pushUri('functionalscenes/ArticleWebComponent', this.thirdLevelCategory);
          AppStorage.setOrCreate('articleWebUrl', this.thirdLevelCategory.url)
        } else {
          this.isUnfold = !this.isUnfold;
        }
      })
      // Click to expand the fourth-level category
      if (this.isUnfold) {
        ForEach(this.thirdLevelCategory.childNodes, (fourthLevelCategory: FourthLevelCategory) => {
          Column() {
            Divider()
              .height(1)
              .opacity(0.2)
              .margin({ left: 42, right: 8 })
              .color($r('app.color.font_color_dark'))
            FourthLevelNavigation({ fourthLevelCategory: fourthLevelCategory })
          }
        })
      }
    }
    // 整体字符串折行会被识别出来，导致功能异常，只能放在单独一行，1和0分别为首页标题层级index
    .id(`secondLevelMenu${this.secondLevelCategoryIndex}${this.secondLevelCategoryIndex === 1 ? 0 :
    this.ThirdLevelNavigationIndex}`)
  }
}

@Component
struct FourthLevelNavigation {
  @State isShowReadMe:boolean = false;
  private fourthLevelCategory!: FourthLevelCategory;

  build() {
    Row() {
      Text(this.fourthLevelCategory.title)
        .fontSize(16)
        .layoutWeight(1)
        .margin({ left: 42 })
        .align(Alignment.Start)
        .fontFamily('HarmonyHeiTi-Medium')
        .fontColor($r('app.color.font_color_dark'))
      Blank()
    }
    .height(48)
    .width('100%')
    .bindSheet($$this.isShowReadMe, this.buildReadMeSheet(), {
      detents: [SheetSize.MEDIUM, SheetSize.LARGE],
      showClose: false,
      dragBar: true,
      backgroundColor: $r("app.color.helper_bindsheet_bgc"),
      preferType: SheetType.CENTER,
      enableOutsideInteractive: true,
    })
    .onClick(() => {
      DynamicsRouter.pushUri('functionalscenes/ArticleWebComponent', this.fourthLevelCategory);
      AppStorage.setOrCreate('articleWebUrl', this.fourthLevelCategory.url)
    })
  }

  @Builder
  buildReadMeSheet(): void {
    Column() {
      Row() {
        Row() {
          Text(this.fourthLevelCategory.title)
            .textOverflow({ overflow: TextOverflow.Clip })
            .fontColor(Color.White)
            .fontWeight(700)
            .fontSize($r('app.integer.nav_destination_title_text_size'))
        }
        .width($r('app.integer.readme_sheet_text_size'))

        Column() {
          Stack() {
            Column() {
            }
            .width($r('app.integer.readme_sheet_size'))
            .height($r('app.integer.readme_sheet_size'))
            .borderRadius($r('app.integer.nav_destination_title_image_border_radius'))
            .backgroundColor(Color.White)
            .opacity(0.05)

            Image($r('app.media.ic_public_cancel'))
              .fillColor(Color.White)
              .width($r('app.integer.readme_sheet_cancel_image_width'))
          }
        }
        .onClick(() => {
          this.isShowReadMe = false;
        })
        .justifyContent(FlexAlign.Center)
        .width($r('app.integer.readme_sheet_size'))
        .height($r('app.integer.readme_sheet_size'))
        .borderRadius($r('app.integer.nav_destination_title_image_border_radius'))
      }
      .padding({ left: $r('app.integer.readme_sheet_padding'), right: $r('app.integer.readme_sheet_padding') })
      .margin({ top: $r('app.integer.readme_sheet_margin'), })
      .justifyContent(FlexAlign.SpaceBetween)
      .width('100%')

      NodeContainer(getNWeb(this.fourthLevelCategory.url))
        .width('100%')
        .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
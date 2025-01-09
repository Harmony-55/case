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

import { TextUtils } from '../utils/TextUtils';
import { MeasureText } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';

/**
 * 实现图文混排：使用SymbolSpan设置图标的size与文字等大，在计算时使用字符替代图标
 * 本案例根据行的宽度计算正好两行文字+省略号和小箭头图标正好铺满2行即可实现
 */
@Component
export struct ItemPartWithIcon {
  @Prop index: string;
  @State desc: string = '';
  private shortDesc: string = '';
  private longDesc: string = '';
  @State isMoreDescExpend: boolean = false;
  @State isShowMoreDesc: boolean = false;
  @Prop profileImg: string | Resource = ''; // 头像图片
  @Prop imgUrlList: Array<string | Resource> = []; // 展示图片
  @Prop rawTitle: Resource; // 接收到的文字
  private textWidth: number = 0;
  private shortMaxLines: number = 2;

  // 字符串资源转换为字符串的方法
  getStringFromResource(source: Resource | string): string {
    try {
      if (typeof source === 'string') {
        return source;
      }
      return getContext(this).resourceManager.getStringSync(source);
    } catch (error) {
      let code = (error as BusinessError).code;
      let message = (error as BusinessError).message;
      console.log('getStringFromResource' + code + message);
      return '';
    }
  }

  aboutToAppear(): void {
    this.longDesc = this.getStringFromResource(this.rawTitle);
    this.desc = this.longDesc;
  }

  /**
   * 计算并设置短字符串
   */
  handleShortDesc() {
    if (!this.isShowMoreDesc) {
      return;
    }
    // 这里使用与箭头icon等宽的字符‘的’来替代进行布局计算，因为measure只能对纯字符串进行布局计算
    this.shortDesc =
      TextUtils.getShortText(this.longDesc, $r('app.integer.text_expand_item_main_body_font'), this.shortMaxLines,
        this.textWidth, '... ', '的');
    this.desc = this.shortDesc;
  }

  /**
   * 判断是否需要展示右箭头
   */
  setIsShowMoreDesc() {
    const minLinesTextSize: SizeOptions = MeasureText.measureTextSize({
      textContent: this.longDesc,
      fontSize: $r('app.integer.text_expand_item_main_body_font'),
      maxLines: this.shortMaxLines,
      wordBreak: WordBreak.BREAK_ALL,
      constraintWidth: this.textWidth
    });
    const maxLinesTextSize: SizeOptions = MeasureText.measureTextSize({
      textContent: this.longDesc,
      fontSize: $r('app.integer.text_expand_item_main_body_font'),
      wordBreak: WordBreak.BREAK_ALL,
      constraintWidth: this.textWidth
    });
    if (minLinesTextSize.height !== undefined && maxLinesTextSize.height !== undefined) {
      this.isShowMoreDesc = minLinesTextSize.height < maxLinesTextSize.height;
    }
  }

  build() {
    ListItem() {
      Flex({ direction: FlexDirection.Column }) {
        Row() {
          Image($r(`app.media.${this.getStringFromResource(this.profileImg)}`))
            .width($r('app.integer.text_expand_image_width'))
            .height($r('app.integer.text_expand_image_height'))
            .borderRadius($r('app.integer.text_expand_image_border_radius'))
          Column() {
            Text($r('app.string.text_expand_text_name'))
              .fontSize($r('app.integer.text_expand_item_text_font_size'))
            Text($r('app.string.text_expand_text_date'))
              .fontSize($r('app.integer.text_expand_item_text_date_font_size'))
              .fontColor($r('app.color.text_expand_item_text_font_color'))
          }
          .margin({ left: $r('app.integer.text_expand_item_column_margin') })
          .justifyContent(FlexAlign.Start)
          .alignItems(HorizontalAlign.Start)
        }
        .margin($r('app.integer.text_expand_item_row_margin'))

        Stack({ alignContent: Alignment.BottomEnd }) {
          Text() {
            Span(this.desc)
            if (this.isShowMoreDesc) {
              SymbolSpan(this.isMoreDescExpend ? $r('sys.symbol.chevron_up') : $r('sys.symbol.chevron_right'))
                .fontColor([Color.Orange])
                .fontSize('16vp')
            }
          }
          .width($r('app.integer.text_expand_item_main_body_title_width'))
          .fontSize($r('app.integer.text_expand_item_main_body_font'))
          .maxLines(this.isMoreDescExpend ? undefined : this.shortMaxLines)
          .wordBreak(WordBreak.BREAK_ALL)
          .id(this.isMoreDescExpend ?`expendIcon${this.index}`:`collapseIcon${this.index}`)
          .onClick(() => {
            this.isMoreDescExpend = !this.isMoreDescExpend;
            this.desc = this.isMoreDescExpend ? this.longDesc : this.shortDesc;
          })
        }
        .margin({
          left: $r('app.integer.text_expand_item_main_body_column_margin'),
          bottom: $r('app.integer.text_expand_item_main_body_column_margin'),
          right: $r('app.integer.text_expand_item_main_body_column_margin')
        })
        .onAreaChange((oldValue: Area, newValue: Area) => {
          if (oldValue.width === newValue.width) {
            return;
          }
          this.textWidth = newValue.width as number;
          this.setIsShowMoreDesc();
          this.handleShortDesc();
        })


        Row() {
          ForEach(this.imgUrlList, (item: string, index: number) => {
            Image($r(`app.media.${this.getStringFromResource(item)}`))
              .width($r('app.integer.text_expand_item_main_body_image_width'))
              .height($r('app.integer.text_expand_item_main_body_image_height'))
              .margin({
                right: index === this.imgUrlList.length - 1 ? 0 :
                $r('app.integer.text_expand_item_main_body_image_margin')
              })
          }, (item: string, index: number) => index.toString())
        }
        .margin({ left: $r('app.integer.text_expand_item_row_margin') })
      }
    }
  }
}
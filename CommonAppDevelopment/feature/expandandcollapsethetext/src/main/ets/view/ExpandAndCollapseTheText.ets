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

import measure from "@ohos.measure";
import window from "@ohos.window"
import { BusinessError } from "@ohos.base"
import promptAction from '@ohos.promptAction';

const EXPAND_STR = "展开";
const COLLAPSE_STR = "收起";
const MAX_LINES = 5;
const FONT_SIZE = 18;
const DEFAULT_PADDING = 12;
const EXPAND_AND_COLLAPSE_USER_DETAIL_FONT_WEIGHT = 300;

/**
 * 实现步骤
 * 1. 指定文本格式，通过measure.measureTextSize计算出5行文本的高度，再计算原文本的高度，进行比较。如果后者高度小于或者等于前者，不做处理；否则，需要进行文本折叠收起处理。
 * 2. 进行文本折叠收起处理时，将原文本与按钮文本（展开/收起）拼接起来，对整体进行文本计算，最终定位到需要截断的文字索引位置。然后截断展示文本，并在末尾添加按钮。
 * 3. 文本展开的操作只需要进行文本计算得出文本框高度。
 * 4. 正文部分使用相对布局减少嵌套层数。文本框底部的渐隐效果的实现是在正文之上放置一个Row组件，通过linearGradient设置Row组件的颜色渐变，从透明到白色。
 */
@Component
export struct ExpandAndCollapseTheText {
  needProcess: boolean = true; // 文本是否需要处理，即是否超过MAX_LINES行
  rawText: string = "本例实现了一个带有展开与收起按钮的文本框。当文本的内容超过5行时只展示5行，文字内容从上到下渐隐，末尾显示一个展开按钮。点击展开按钮后，文本会完全展开，同时按钮文字变成收起。当文本展开后，点击收起按钮，文本会收起，状态恢复到与最初折叠的时候相同。展开和收起按钮也可以使用向下和向上箭头图片代替。当文本内容少于5行时，正常展示，不做任何处理。";
  @State text: string = this.rawText; // 在展开或收起状态下实际需要展示的正文
  @State suffixStr: string = ""; // 正文的后缀按钮文本，可选“展开”和“收起”
  @State isExpanded: boolean = true; // 当前正文是否处于展开状态
  @State textWidth: number = 0; // 文本框的宽度
  @State textHeight: number = 0; // 文本框的高度
  @State isLike: boolean = false; // 是否选中点赞
  @State isDislike: boolean = false; // 是否选中点踩
  @State isFollowed: boolean = false; // 是否关注该作者

  aboutToAppear(): void {
    window.getLastWindow(getContext(this), (err: BusinessError, data: window.Window) => {
      const rect: window.Rect = data.getWindowProperties().windowRect;
      this.textWidth = px2vp(rect.width) - 2 * DEFAULT_PADDING; // 文本宽度是屏幕宽度减去两边的默认边距12
      this.process(); // 在build()函数之前先进行一次文本处理，决定第一次要展示的内容
    })
  }

  // 处理文本的折叠和展开
  process(): void {
    if (this.isExpanded) {
      this.collapseText();
    } else {
      this.expandText();
    }
  }

  // 封装一个默认的文本测量方法，允许传递部分参数
  defaultTextMeasure(ml: number = -1, tc: string = this.rawText, cw: number = this.textWidth): SizeOptions {
    return measure.measureTextSize({
      textContent: tc,
      constraintWidth: cw,
      fontSize: FONT_SIZE,
      textAlign: TextAlign.JUSTIFY,
      wordBreak: WordBreak.BREAK_WORD,
      maxLines: ml
    })
  }

  // 展开文本的处理操作
  expandText(): void {
    // 测量原文本拼接按钮文本后的总高度
    const fullTextSize: SizeOptions = this.defaultTextMeasure(-1, this.rawText + this.suffixStr)
    this.textHeight = fullTextSize.height as number;

    if (this.needProcess) {
      // 需要对文本进行展开处理时，按钮为“收起”，是否是展开状态置为“是“，要展示的文本就是原文本
      this.suffixStr = COLLAPSE_STR;
      this.isExpanded = true;
      this.text = this.rawText;
    }
  }

  // 收起文本的处理操作
  collapseText(): void {
    if (!this.needProcess) {
      return; // 不需要对文本进行处理，也就是文本不超过MAX_LINES行
    }

    // 计算原文本的测量尺寸和MAX_LINES行文本的测量尺寸
    const fullTextSize: SizeOptions = this.defaultTextMeasure();
    const limitLineTextSize: SizeOptions = this.defaultTextMeasure(MAX_LINES);
    this.textHeight = limitLineTextSize.height as number;

    // 原文本高度未超过MAX_LINES行文本限制高度，不进行展开、收起处理
    if ((fullTextSize.height as number) <= (limitLineTextSize.height as number)) {
      this.needProcess = false;
      this.textHeight = fullTextSize.height as number;
      return;
    }

    this.suffixStr = EXPAND_STR; // 需要进行折叠处理，按钮文本置为“展开”
    // 通过对原文本字符串进行二分查找定位到要裁剪的位置
    const idx = this.search(this.rawText, (limitLineTextSize.height as number))
    this.text = this.rawText.substring(0, idx); // 要展示的文本为裁剪后的文本
    this.isExpanded = false; // 是否是展开状态置为“否“
  }

  // 获取文本截断位置的文字的索引
  search(clipText: string, target: number): number {
    let left = 0;
    let right = clipText.length - 1;
    while (left <= right) {
      let mid = Math.floor((left + right) / 2);
      let textSize = this.defaultTextMeasure(-1, clipText.substring(0, mid) + this.suffixStr);
      if ((textSize.height as number) === target) {
        while ((textSize.height as number) <= target) {
          mid += 1;
          textSize = this.defaultTextMeasure(-1, clipText.substring(0, mid) + this.suffixStr);
        }
        return mid - 1;
      } else if ((textSize.height as number) < target) {
        left = mid + 1;
      } else {
        right = mid - 1;
      }
    }
    return -1;
  }

  build() {
    Column() {
      // 头像+个性签名
      Row() {
        Image($r('app.media.head'))
          .size({
            width: $r('app.integer.expand_and_collapse_user_head_size'),
            height: $r('app.integer.expand_and_collapse_user_head_size')
          })
          .margin({ right: $r('app.integer.expand_and_collapse_default_margin') })
          .borderRadius($r('app.integer.expand_and_collapse_user_head_border'))
        Column() {
          Text($r('app.string.expand_and_collapse_username'))
            .fontSize($r('app.integer.expand_and_collapse_username_font_size'))
          Text($r('app.string.expand_and_collapse_user_detail'))
            .fontSize($r('app.integer.expand_and_collapse_user_detail_font_size'))
            .fontWeight(EXPAND_AND_COLLAPSE_USER_DETAIL_FONT_WEIGHT)
        }
        .height($r('app.integer.expand_and_collapse_user_head_size'))
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.SpaceBetween)

        Blank()
        Button(this.isFollowed ? $r('app.string.expand_and_collapse_followed') : $r('app.string.expand_and_collapse_add_a_follow'))
          .height($r('app.integer.expand_and_collapse_follow_button_height'))
          .width($r('app.integer.expand_and_collapse_follow_button_width'))
          .backgroundColor(this.isFollowed ? $r('app.color.expand_and_collapse_button_bkg_selected') : $r('app.color.expand_and_collapse_button_bkg_not_select'))
          .fontColor(this.isFollowed ? $r('app.color.expand_and_collapse_button_text_selected') : $r('app.color.expand_and_collapse_button_text_not_select'))
          .onClick(() => {
            this.isFollowed = !this.isFollowed;
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.Start)
      .margin($r('app.integer.expand_and_collapse_default_margin'))

      // 正文部分
      RelativeContainer() {
        Text(this.text)
          .wordBreak(WordBreak.BREAK_WORD)
          .textAlign(TextAlign.JUSTIFY)
          .fontSize(FONT_SIZE)
          .alignRules({
            top: { anchor: "__container__", align: VerticalAlign.Top },
            left: { anchor: "__container__", align: HorizontalAlign.Start }
          })
          .id("text_body")

        Row()
          .width('100%')
          .height('100%')
          .linearGradient({
            angle: 180, // 从上向下
            colors: this.isExpanded ? [] : [[$r('app.color.expand_and_collapse_transparent'), 0.6], [$r('app.color.expand_and_collapse_white_transparent_cc'), 0.8], [$r('app.color.expand_and_collapse_white'), 1]]
          })
          .alignRules({
            top: { anchor: "__container__", align: VerticalAlign.Top },
            left: { anchor: "__container__", align: HorizontalAlign.Start }
          })
          .id("linear_gradient")

        Text(this.suffixStr)
          .fontColor(Color.Blue)
          .fontSize(FONT_SIZE)
          .backgroundColor(Color.White)
          .onClick(() => {
            this.process();
          })
          .alignRules({
            bottom: { anchor: "linear_gradient", align: VerticalAlign.Bottom },
            right: { anchor: "linear_gradient", align: HorizontalAlign.End }
          })
          .id("expand_and_collapse")
          .visibility(this.needProcess ? Visibility.Visible : Visibility.None)
      }
      .margin({
        left: $r('app.integer.expand_and_collapse_default_margin'),
        right: $r('app.integer.expand_and_collapse_default_margin'),
        bottom: $r('app.integer.expand_and_collapse_default_margin')
      })
      .width(this.textWidth)
      .height(px2vp(this.textHeight))

      // 评论、点赞、点踩、分享区域
      Row() {
        TextInput({ placeholder: $r('app.string.expand_and_collapse_post_your_comments') })
          .width('60%')
          .height($r('app.integer.expand_and_collapse_operation_text_input_height'))
        Image(this.isLike && !this.isDislike ? $r('app.media.thumbs_up_blue') : $r('app.media.thumbs_up'))
          .height($r('app.integer.expand_and_collapse_operation_button_size'))
          .onClick(() => {
            if (this.isDislike) {
              this.isDislike = false;
            }
            this.isLike = !this.isLike;
          })
        Image(this.isDislike && !this.isLike ? $r('app.media.thumbs_down_blue') : $r('app.media.thumbs_down'))
          .height($r('app.integer.expand_and_collapse_operation_button_size'))
          .onClick(() => {
            if (this.isLike) {
              this.isLike = false;
            }
            this.isDislike = !this.isDislike;
          })
        Image($r('app.media.share'))
          .height($r('app.integer.expand_and_collapse_operation_button_size'))
          .onClick(() => {
            promptAction.showToast({ message: $r('app.string.expand_and_collapse_share') });
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .padding($r('app.integer.expand_and_collapse_default_padding'))
  }
}
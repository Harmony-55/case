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

import { CustomMessage, CustomSpan, CustomSpanType } from '../model/TextModel';
import { promptAction } from '@kit.ArkUI';
import { image } from '@kit.ImageKit';

const BORDER_RADIUS: number = 24; // 用户头像圆角
const LAYOUT_WEIGHT: number = 1; // 组件自动分配剩余空间
const MAX_STRING_LENGTH: number = 140; // 正文内容最大字符长度

@Reusable
@Component
export struct StyledStringMessageItem {
  @State messageBackgroundColor: ResourceColor = $r('app.color.ohos_id_color_background'); // 消息卡片背景色
  @Link @Watch('onImagePixelMapChange') imagePixelMap: image.PixelMap | undefined; // 视频链接图标的pixelMap
  private messageItem: CustomMessage = new CustomMessage($r('app.media.styled_text_user_image1'), ``, ``, []);
  styledStrings: MutableStyledString[] = []; // 正文处理完成后的属性字符串数组
  paragraphStyledString: MutableStyledString = new MutableStyledString('', []); // 拼接完成进行展示的属性字符串
  textAttribute: TextStyle = new TextStyle({ fontColor: $r('app.color.styled_text_link_font_color') }); // 高亮文本样式
  controller: TextController = new TextController();

  aboutToAppear(): void {
    // 处理文本
    this.handleStyledString();
  }

  aboutToReuse(params: Record<string, CustomMessage | image.PixelMap | undefined>): void {
    this.messageItem = params.messageItem as CustomMessage;
  }

  /**
   * 当链接图标的 PixelMap 更新后，重新生成并更新已绑定的属性字符串
   */
  onImagePixelMapChange() {
    this.handleStyledString();
    // 更新展示的属性字符串
    this.controller.setStyledString(this.paragraphStyledString);
  }

  /**
   * 将文本处理成最终展示的属性字符串
   */
  handleStyledString(){
    this.paragraphStyledString = new MutableStyledString('', []);
    // 处理消息正文内容，生成属性字符串数组
    this.styledStrings = this.processCustomMessage(this.messageItem);
    // 将每个文本片段生成的属性字符串追加到属性字符串paragraphStyledString中
    this.styledStrings.forEach((mutableStyledString: MutableStyledString, index: number) => {
      this.paragraphStyledString.appendStyledString(mutableStyledString);
    })
  }

  /**
   * 生成点击手势样式
   * @param {CustomSpan} span - 自定义文本片段，包含文本类型和内容
   * @returns {GestureStyle} - 包含点击事件处理的手势样式对象
   */
  generateClickStyle(span: CustomSpan): GestureStyle {
    return new GestureStyle({
      onClick: () => {
        // 根据文本超链接的类型做相应处理
        if (span.type === CustomSpanType.Hashtag) {
          promptAction.showToast({
            message: $r('app.string.styled_text_hashtag_toast_message')
          });
        } else if (span.type === CustomSpanType.Mention) {
          promptAction.showToast({
            message: $r('app.string.styled_text_user_page_toast_message')
          });
        } else if (span.type === CustomSpanType.VideoLink) {
          promptAction.showToast({
            message: $r('app.string.styled_text_video_function_message')
          });
        } else {
          promptAction.showToast({
            message: $r('app.string.styled_text_content_details_toast_message')
          });
        }
      }
    })
  }

  /**
   * 处理正文内容，生成属性字符串数组
   * @param {CustomMessage} customMessage - 包含多个自定义文本片段的消息对象
   * @returns {MutableStyledString[]} - 生成的属性字符串数组
   */
  processCustomMessage(customMessage: CustomMessage): MutableStyledString[] {
    let charCount = 0; // 遍历拼接customMessage.spans，记录已拼接的字符串长度
    const styledStrings: MutableStyledString[] = []; // 已生成的属性字符串数组

    customMessage.spans.forEach((span, index) => {
      // 已拼接字符长度超过140
      if (charCount >= MAX_STRING_LENGTH) {
        return;
      }
      // 判断正文内容是否超过140字符，超过140需要截取字符串并显示...全文
      // TODO：知识点：遍历消息片段并检查字符长度，为每个片段创建MutableStyledString对象，添加对应样式和手势
      if (charCount + span.content.length >= MAX_STRING_LENGTH) {
        this.handleExceedingSize(span, charCount, styledStrings);
      } else {
        this.processWithinSize(span, styledStrings);
      }
      charCount += span.content.length;
    })
    return styledStrings;
  }

  /**
   * 处理字符数超过140的情况，末尾添加“...全文”
   * @param {CustomSpan} span - 自定义文本片段，包含文本类型和内容
   * @param {number} charCount - 当前已拼接的字符长度
   * @param {MutableStyledString[]} styledStrings - 生成的属性字符串数组
   */
  handleExceedingSize(span: CustomSpan, charCount: number, styledStrings: MutableStyledString[]) {
    const ELLIPSIS: string = '...';
    const FULL_TEXT: string = '全文';
    if (span.type === CustomSpanType.Normal) {
      // 正文内容下标140处为普通文本，截取该文本到下标140的字符串并拼接 ...全文
      styledStrings.push(new MutableStyledString(`${span.content.substring(0,
        MAX_STRING_LENGTH - charCount)}${ELLIPSIS}${FULL_TEXT}`, [
        {
          start: MAX_STRING_LENGTH - charCount + ELLIPSIS.length,
          length: FULL_TEXT.length,
          styledKey: StyledStringKey.FONT,
          styledValue: this.textAttribute
        },
        {
          start: MAX_STRING_LENGTH - charCount + ELLIPSIS.length,
          length: FULL_TEXT.length,
          styledKey: StyledStringKey.GESTURE,
          styledValue: this.generateClickStyle(span)
        }]));
    } else {
      // 正文内容下标140处为非普通文本，不截断直接拼接 ...全文，如果链接图标的pixelMap已存在，在对应类型的链接前添加图片类型的属性字符串
      if (span.type === CustomSpanType.VideoLink && this.imagePixelMap !== undefined) {
        styledStrings.push(new MutableStyledString(new ImageAttachment({
          value: this.imagePixelMap,
          size: {
            width: $r('app.integer.styled_text_video_link_icon_size'),
            height: $r('app.integer.styled_text_video_link_icon_size')
          },
          verticalAlign: ImageSpanAlignment.CENTER,
          objectFit: ImageFit.Contain
        })));
      }
      styledStrings.push(new MutableStyledString(`${span.content}${ELLIPSIS}${FULL_TEXT}`, [
        {
          start: 0,
          length: span.content.length,
          styledKey: StyledStringKey.FONT,
          styledValue: this.textAttribute
        },
        {
          start: 0,
          length: span.content.length,
          styledKey: StyledStringKey.GESTURE,
          styledValue: this.generateClickStyle(span)
        },
        {
          start: span.content.length + ELLIPSIS.length,
          length: FULL_TEXT.length,
          styledKey: StyledStringKey.FONT,
          styledValue: this.textAttribute
        },
        {
          start: span.content.length + ELLIPSIS.length,
          length: FULL_TEXT.length,
          styledKey: StyledStringKey.GESTURE,
          styledValue: this.generateClickStyle(span)
        }]));
    }
  }

  /**
   * 处理字符数未超过140的情况，生成属性字符串
   * @param {CustomSpan} span - 自定义文本片段
   * @param {MutableStyledString[]} styledStrings - 属性字符串数组
   */
  processWithinSize(span: CustomSpan, styledStrings: MutableStyledString[]) {
    if (span.type === CustomSpanType.Hashtag || span.type === CustomSpanType.Mention ||
      span.type === CustomSpanType.DetailLink) {
      styledStrings.push(new MutableStyledString(span.content, [
        {
          start: 0,
          length: span.content.length,
          styledKey: StyledStringKey.GESTURE,
          styledValue: this.generateClickStyle(span)
        },
        {
          start: 0,
          length: span.content.length,
          styledKey: StyledStringKey.FONT,
          styledValue: this.textAttribute
        }
      ]));
    } else if (span.type === CustomSpanType.VideoLink) {
      // 如果链接图标的pixelMap已存在，在对应类型的链接前添加图片类型的属性字符串
      if (this.imagePixelMap !== undefined) {
        styledStrings.push(new MutableStyledString(new ImageAttachment({
          value: this.imagePixelMap,
          size: {
            width: $r('app.integer.styled_text_video_link_icon_size'),
            height: $r('app.integer.styled_text_video_link_icon_size')
          },
          verticalAlign: ImageSpanAlignment.CENTER,
          objectFit: ImageFit.Contain
        })));
      }
      styledStrings.push(new MutableStyledString(span.content, [
        {
          start: 0,
          length: span.content.length,
          styledKey: StyledStringKey.GESTURE,
          styledValue: this.generateClickStyle(span)
        },
        {
          start: 0,
          length: span.content.length,
          styledKey: StyledStringKey.FONT,
          styledValue: this.textAttribute
        }
      ]));
    } else {
      styledStrings.push(new MutableStyledString(span.content, []));
    }
  }

  // 分享、点赞、评论UI组件
  @Builder
  otherFunction(imageStr: Resource, text: string | Resource) {
    Row() {
      Image(imageStr)
        .height($r('app.integer.styled_text_other_function_image_width'))
        .width($r('app.integer.styled_text_other_function_image_width'))
        .objectFit(ImageFit.Contain)
        .autoResize(false)
      Text(text)
        .fontSize($r('app.string.ohos_id_text_size_body2'))
        .fontColor($r('app.color.styled_text_default_font_color'))
        .fontFamily('HarmonyHeiTi')
        .opacity($r('app.string.styled_text_other_function_text_opacity'))
        .margin({ left: $r('app.integer.styled_text_other_function_text_margin_left') })
    }
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      promptAction.showToast({
        message: $r('app.string.styled_text_other_function'),
      });
    })
  }

  build() {
    Column() {
      // 用户信息
      Row() {
        Image(this.messageItem.profile)
          .width($r('app.integer.styled_text_profile_image_width'))
          .height($r('app.integer.styled_text_profile_image_width'))
          .borderRadius(BORDER_RADIUS)
          .margin({ right: $r('app.integer.styled_text_profile_image_right') })
        Column() {
          Text(this.messageItem.userName)
            .fontSize($r('app.string.ohos_id_text_size_headline'))
            .fontColor($r('app.color.styled_text_user_name_color'))
          Text(this.messageItem.subTitle)
            .fontSize($r('app.string.ohos_id_text_size_body1'))
            .fontColor($r('app.color.styled_text_subtitle_color'))
        }
        .layoutWeight(LAYOUT_WEIGHT)
        .height($r('app.string.styled_text_layout_full_size'))
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(HorizontalAlign.Start)
      }
      .width($r('app.string.styled_text_layout_full_size'))
      .height($r('app.integer.styled_text_profile_height'))

      Text(undefined, { controller: this.controller })
        .width($r('app.string.styled_text_layout_full_size'))
        .fontSize($r('app.string.ohos_id_text_size_body1'))
        .margin({ top: $r('app.string.ohos_id_card_margin_start') })
        .onAppear(() => {
          // TODO：知识点：在Text组件挂载完成后绑定处理后的属性字符串
          this.controller.setStyledString(this.paragraphStyledString);
        })

      // 附图
      Stack() {
        if (this.messageItem.media) {
          Image(this.messageItem.media)
            .width($r('app.integer.styled_text_message_media'))
            .margin({ top: $r('app.string.ohos_id_card_margin_start') })
        }
      }

      // 分享、点赞、评论组件
      Row() {
        this.otherFunction($r('app.media.styled_text_ic_share'), $r('app.string.styled_text_share'))
        this.otherFunction($r('app.media.styled_text_ic_thumbsup'), $r('app.string.styled_text_thumbsup'))
        this.otherFunction($r('app.media.styled_text_ic_message'), $r('app.string.styled_text_message'))
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .width($r('app.string.styled_text_layout_full_size'))
      .margin({
        top: $r('app.integer.styled_text_other_function_margin_top')
      })
    }
    .backgroundColor(this.messageBackgroundColor)
    .padding($r('app.string.ohos_id_card_padding_start'))
    .onClick(() => {
      promptAction.showToast({
        message: $r('app.string.styled_text_content_details_toast_message')
      });
    })
    .gesture(
      // 长按修改消息卡片整体背景色，可实现长按分享等功能
      LongPressGesture()
        .onAction((event?: GestureEvent) => {
          if (event) {
            this.messageBackgroundColor = $r('app.color.styled_text_long_press_background_color');
            promptAction.showToast({
              message: $r('app.string.styled_text_demo_function_message')
            });
          }
        })
        .onActionEnd(() => {
          // 长按动作一结束触发
          this.messageBackgroundColor = $r('app.color.ohos_id_color_background');
        })
    )
    .alignItems(HorizontalAlign.Start)
  }
}
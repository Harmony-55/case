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

/**
 * 实现步骤
 * 1. 使用CustomDialog创建表情键盘对话框。
 * 2. 使用RichEditor组件接收表情文字输入。
 * 3. 将发送的聊天信息中的表情热键转换为图片在RichText中进行显示。
 */

import { display } from '@kit.ArkUI';
import { logger } from '@ohos/base';
import { FaceGridConstants } from '../constants/ChatConstants';
import { MessageBase, TextDetailData } from '../model/Message'; // 聊天内容数据
import { CustomFaceDialog } from '../components/CustomFaceDialog'; // 表情键盘
import { DynamicsRouter, RouterInfo } from '@ohos/dynamicsrouter/Index';

const TAG = 'ChatWithExpression';
const DESIGN_WIDTH: number = 640; // 设计宽度
const DEVICE_DPR: number = 2; // 设备像素比
const FONT_LINEHEIGHT: number = 1.2; // fontsize与行间距比率
const STROKE_WIDTH: number = 2; // strokeWidth的宽度
const LAYOUT_WEIGHT: number = 1; // layoutWeight参数

// 用户信息:昵称、头像
const USER_NAME_MYSELF: string = '张三';
const USER_NAME_OTHER: string = '李四';
const HEAD_IMAGE_MYSELF: string = 'photo1.jpg';
const HEAD_IMAGE_OTHER: string = 'photo0.jpg';

// 定义聊天界面布局信息
const HEAD_IMAGE_EDGE_PADDING: number = 5; // 头像到左右两边的padding
const HEAD_IMAGE_MSG_PADDING: number = 10; // 头像到聊天信息paddding
const MSG_TOP_BOTTOM_PADDING: number = 5; // 聊天信息上下paddding
const MSG_LEFT_RIGHT_PADDING: number = 20; // 聊天信息左右paddding
const MSG_HEADIMG_SIZE: number = 50; // 用户头像尺寸

// 表情图片样式
const EMOJI_MSG_SUFFIX_1: string = '" height="';
const EMOJI_MSG_SUFFIX_2: string = '" width="';
const EMOJI_MSG_SUFFIX_3: string = '" /image>';

const EMOJI_RESOURCE: string = 'resource:'; // 资源前缀
const EMOJI_SUFFIX: string = '.png'; // 资源图片后缀
const EMOJI_RES_PREFIX: string = '<image align="center" style="vertical-align: middle;padding-bottom:8;" src="'; // 资源转图片前缀
const EMOJI_RES_LEN: number = 25; // 图片资源字符长度（resource://RAWFILE/01.png）

@Component
export struct ChatWithExpression {
  // 滚动条组件
  private scroller: Scroller = new Scroller();
  // 发送的信息条数
  @State msgNums: number = 0;
  @State marginBottomInput: number = 0; // 输入框距底部距离
  private isFaceDlgOpen: boolean = false; // 表情对话框打开状态
  // 组件的控制器
  private textDetailData = new TextDetailData();
  controllerRich: RichEditorController = new RichEditorController()
  // 聊天输入框配置
  private sendMsg: string = ''; // 发送的聊天信息
  private start: number = -1;
  private end: number = -1;
  private focusKey = 'msg_input'; // 输入框焦点
  // 聊天信息参数
  private screenWidth: number = 0; // 屏幕宽度
  private msgFontSize: number = 0; // 字体
  private msgLineHeight: number = 0; // 行高
  private charWidth: number = 0; // 单字所占宽度
  private msgMaxWidth: number = 0; // 聊天信息最大宽度
  private msgDefaultHeight: number = 0; // 聊天信息默认高度
  private msgWidth: number = 0; // 聊天信息宽度
  private msgHeight: number = 0; // 聊天信息高度
  // 自定义表情组件
  customFaceDialogCtl: CustomDialogController = new CustomDialogController({
    builder: CustomFaceDialog({ controller: this.controllerRich, imageSize: this.msgFontSize / 3 }), // 3 输入框中表情图片尺寸
    alignment: DialogAlignment.Bottom,
    autoCancel: true,
    isModal: false,
    customStyle: true,
  })

  aboutToAppear() {
    const displayData: display.Display = display.getDefaultDisplaySync();
    this.screenWidth = px2vp(displayData.width);

    // 根据设计稿及屏幕宽度计算fontsize及行间距
    this.msgFontSize = this.screenWidth * 100 / DESIGN_WIDTH; // 100,百分比
    this.msgLineHeight = this.msgFontSize * FONT_LINEHEIGHT;
    // 聊天信息最大宽度及默认高度
    this.msgMaxWidth = (this.screenWidth - HEAD_IMAGE_EDGE_PADDING * 2 - HEAD_IMAGE_MSG_PADDING * 2 - MSG_HEADIMG_SIZE * 2) * 0.95; // 2、0.95 聊天内容最大长度设为两个聊天对象之间宽度的95%
    this.msgDefaultHeight = this.msgFontSize / DEVICE_DPR + MSG_TOP_BOTTOM_PADDING * 2; // 2、上下padding
    this.charWidth = (this.msgFontSize / DEVICE_DPR) / displayData.scaledDensity;
    // 预加载三条聊天信息
    const chatMsg1: string = this.dealImageMsg(getContext(this)
      .resourceManager
      .getStringSync($r("app.string.chat_msg_1")));
    this.textDetailData.pushData(new MessageBase(chatMsg1, true, this.msgWidth, this.msgHeight, USER_NAME_MYSELF, HEAD_IMAGE_MYSELF, this.msgFontSize, this.msgLineHeight));
    const chatMsg2: string = this.dealImageMsg(getContext(this)
      .resourceManager
      .getStringSync($r("app.string.chat_msg_2")));
    this.textDetailData.pushData(new MessageBase(chatMsg2, false, this.msgWidth, this.msgHeight, USER_NAME_OTHER, HEAD_IMAGE_OTHER, this.msgFontSize, this.msgLineHeight));
    const chatMsg3: string = this.dealImageMsg(getContext(this)
      .resourceManager
      .getStringSync($r("app.string.chat_msg_3")));
    this.textDetailData.pushData(new MessageBase(chatMsg3, true, this.msgWidth, this.msgHeight, USER_NAME_MYSELF, HEAD_IMAGE_MYSELF, this.msgFontSize, this.msgLineHeight));
  }

  /**
   * 处理聊天信息中的表情消息
   * @param strMessage 聊天内容
   */
  dealImageMsg(strMessage: string): string {
    let strContent: string = ''; // 聊天内容
    let charNum: number = strMessage.length * DEVICE_DPR;
    let expressionNum: number = 0; // 表情数
    // TODO 知识点：循环解析聊天信息中的表情图片
    let pos: number = strMessage.indexOf(EMOJI_RESOURCE);
    while (pos !== -1) {
      // 从pos后面找到.png所在位置
      const posPng = strMessage.indexOf(EMOJI_SUFFIX, pos);
      // 获取信息表情前面部分文字
      strContent += strMessage.substring(0, pos);
      if (posPng !== -1) {
        expressionNum += 1;
        // 获取表情资源
        const imgRes: string = strMessage.substring(pos, posPng + EMOJI_SUFFIX.length);
        strContent += EMOJI_RES_PREFIX;
        strContent += imgRes;
        strContent += EMOJI_MSG_SUFFIX_1;
        strContent += this.msgFontSize.toString();
        strContent += EMOJI_MSG_SUFFIX_2;
        strContent += this.msgFontSize.toString();
        strContent += EMOJI_MSG_SUFFIX_3;
        // 信息重新初始化为表情后面部分
        strMessage = strMessage.substring(posPng + EMOJI_SUFFIX.length);
      } else {
        // 没匹配到.png，显示为文字
        strContent += EMOJI_RESOURCE;
        strMessage = strMessage.substring(pos + EMOJI_RESOURCE.length);
      }
      pos = strMessage.indexOf(EMOJI_RESOURCE);
    }
    charNum -= expressionNum * EMOJI_RES_LEN * DEVICE_DPR;
    this.msgWidth = this.charWidth * charNum + (expressionNum) * this.msgLineHeight / DEVICE_DPR + MSG_LEFT_RIGHT_PADDING * 2; // 2 左右padding
    if (this.msgWidth > this.msgMaxWidth) {
      this.msgHeight = this.msgDefaultHeight + this.msgLineHeight / DEVICE_DPR * Math.floor(this.msgWidth / this.msgMaxWidth);
      this.msgWidth = this.msgMaxWidth;
    } else {
      this.msgHeight = this.msgDefaultHeight;
    }
    strContent += strMessage;
    logger.info(TAG, ' expressionNum:' + expressionNum.toString() + ', charNum:' + charNum.toString() + ', msgWidth:' + this.msgWidth.toString() + ', msgHeight:' + this.msgHeight.toString());
    return strContent;
  }

  /**
   * 发送聊天消息
   */
  async sendChatMsg(): Promise<void> {
    // 获取发送信息
    let tmpSentMsg: string = '';
    this.controllerRich.getSpans({
      start: this.start,
      end: this.end
    }).forEach(item => {
      if (typeof (item as RichEditorImageSpanResult)['imageStyle'] !== 'undefined') {
        tmpSentMsg += (item as RichEditorImageSpanResult).valueResourceStr;
      } else {
        tmpSentMsg += (item as RichEditorTextSpanResult).value;
      }
    })
    // 处理表情
    this.sendMsg += this.dealImageMsg(tmpSentMsg);
    const msgBody = new MessageBase(this.sendMsg, true, this.msgWidth, this.msgHeight, USER_NAME_MYSELF, HEAD_IMAGE_MYSELF, this.msgFontSize, this.msgLineHeight);
    this.textDetailData.pushData(msgBody);
    logger.info(TAG, ' CC:' + msgBody);
    this.msgNums = this.textDetailData.totalCount();
    this.scroller.scrollToIndex(this.msgNums - 1);
    this.controllerRich.deleteSpans();
    this.sendMsg = '';
    this.controllerRich.setCaretOffset(-1);
    this.customFaceDialogCtl.close();
    this.isFaceDlgOpen = false;
    this.marginBottomInput = 0;
    focusControl.requestFocus(this.focusKey);
  }

  build() {
    Column() {
      // 聊天对话框
      List({
        scroller: this.scroller,
        initialIndex: this.msgNums - 1
      }) {
        // 性能知识点：使用懒加载组件渲染数据。参考资料：https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-rendering-control-lazyforeach-0000001820879609
        LazyForEach(this.textDetailData, (msg: MessageBase) => {
          ListItem() {
            if (msg.isSelf) {
              MessageItemSelfView({ msg: msg });
            } else {
              MessageItemView({ msg: msg });
            }
          }
        })
      }
      .alignSelf(ItemAlign.End)
      .align(Alignment.End)
      .listDirection(Axis.Vertical)
      .divider({
        strokeWidth: STROKE_WIDTH,
        color: $r('app.color.detail_divider')
      })
      .padding({
        left: $r('app.integer.list_padding_left'),
        right: $r('app.integer.list_padding_right'),
        bottom: $r('app.integer.list_padding_bottom')
      })
      .width($r('app.string.chat_layout_100'))
      .height($r('app.string.chat_layout_80'))
      .layoutWeight(LAYOUT_WEIGHT)

      // 底部输入框
      Row() {
        Image($r('app.media.chatting_mode_voice'))
          .height($r('app.integer.opt_layout_voice_image_width'))
          .margin({
            left: $r('app.integer.chat_font_size'),
            right: $r('app.integer.chat_font_size')
          })
        // 输入框
        RichEditor({ controller: this.controllerRich })
          .height($r('app.integer.chat_input_height'))
          .layoutWeight(LAYOUT_WEIGHT)
          .borderRadius($r('app.integer.chat_border_radius'))
          .backgroundColor($r('app.string.chat_input_background'))
        // 表情功能
        Image($r('app.media.express'))
          .height($r('app.integer.chat_express_size'))
          .width($r('app.integer.chat_express_size'))
          .margin({ top: $r('app.integer.express_margin_top'), left: $r('app.integer.express_margin_left') })
          .id('faceBtn')
          .onClick(() => {
            if (this.isFaceDlgOpen === false) {
              this.customFaceDialogCtl.open();
              this.isFaceDlgOpen = true;
              focusControl.requestFocus(this.focusKey);
              this.marginBottomInput = FaceGridConstants.GRID_HEIGHT;
            } else {
              this.customFaceDialogCtl.close();
              this.isFaceDlgOpen = false;
              this.marginBottomInput = 0;
            }
          })
        Button($r('app.string.input_button'))
          .height($r('app.integer.chat_input_height'))
          .borderRadius($r('app.integer.btn_border_radius'))
          .width($r('app.integer.send_button_width'))
          .margin({
            left: $r('app.integer.chat_font_size'),
            right: $r('app.integer.chat_font_size')
          })
          .fontColor(Color.White)
          .backgroundColor(Color.Green)
          .onClick(async () => {
            this.sendChatMsg();
          })
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .borderRadius({
        topLeft: $r('app.integer.chat_border_radius'),
        topRight: $r('app.integer.chat_border_radius')
      })
      .backgroundColor(Color.White)
      .margin({ bottom: this.marginBottomInput })
      .width($r('app.string.chat_layout_100'))
      .height($r('app.integer.chat_outline_height'))
    }
    .backgroundColor($r('app.color.message_body_background'))
    .height($r('app.string.chat_layout_100'))
  }
}

@Component
  // 性能知识点：组件复用。参考资料：https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/best-practices-long-list-0000001728333749#section36781044162218
@Reusable
  // 本人单条聊天信息
export struct MessageItemSelfView {
  @State msg: MessageBase = new MessageBase('', true, 0, 0, '', '', 0, 0);

  aboutToReuse(params: Record<string, MessageBase>) {
    this.msg = params.msg;
  }

  build() {
    Row() {
      // 聊天信息
      Row() {
        RichText(this.msg.msgBody)
          .backgroundColor($r('app.color.detail_item_message_background'))
          .width($r('app.string.chat_layout_100'))
      }
      .constraintSize({
        minHeight: $r('app.integer.chat_inline_height'),
        minWidth: $r('app.string.chat_layout_10'),
        maxWidth: $r('app.string.chat_layout_80')
      })
      .width(this.msg.width)
      .borderRadius($r('app.integer.chat_item_border'))
      .backgroundColor($r('app.color.detail_item_message_background'))
      .padding({
        top: MSG_TOP_BOTTOM_PADDING,
        bottom: MSG_TOP_BOTTOM_PADDING,
        left: MSG_LEFT_RIGHT_PADDING,
        right: MSG_LEFT_RIGHT_PADDING
      })

      // 用户头像
      Image($rawfile(this.msg.profilePicture))
        .objectFit(ImageFit.Fill)
        .width(MSG_HEADIMG_SIZE)
        .height(MSG_HEADIMG_SIZE)
        .borderRadius($r('app.integer.chat_border_radius'))
        .margin({
          top: 0,
          left: HEAD_IMAGE_MSG_PADDING,
          right: HEAD_IMAGE_EDGE_PADDING,
          bottom: this.msg.height - MSG_HEADIMG_SIZE
        })
    }
    .width($r('app.string.chat_layout_100'))
    .height(this.msg.height)
    .margin({
      top: $r('app.integer.chat_margin_top'),
    })
    .justifyContent(FlexAlign.End)
  }
}

@Component
  // 性能知识点：组件复用。参考资料：https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/best-practices-long-list-0000001728333749#section36781044162218
@Reusable
  // 对方单条聊天信息
export struct MessageItemView {
  @State msg: MessageBase = new MessageBase('', true, 0, 0, '', '', 0, 0);

  aboutToReuse(params: Record<string, MessageBase>) {
    this.msg = params.msg;
  }

  build() {
    Row() {
      // 用户头像
      Image($rawfile(this.msg.profilePicture))
        .objectFit(ImageFit.Fill)
        .width(MSG_HEADIMG_SIZE)
        .height(MSG_HEADIMG_SIZE)
        .borderRadius($r('app.integer.chat_border_radius'))
        .margin({
          top: 0,
          left: HEAD_IMAGE_EDGE_PADDING,
          right: HEAD_IMAGE_MSG_PADDING,
          bottom: this.msg.height - MSG_HEADIMG_SIZE
        })
      // 聊天信息
      Row() {
        RichText(this.msg.msgBody)
          .backgroundColor(Color.White)
          .width($r('app.string.chat_layout_100'))
      }
      .constraintSize({
        minHeight: $r('app.integer.chat_inline_height'),
        minWidth: $r('app.string.chat_layout_10'),
        maxWidth: $r('app.string.chat_layout_80')
      })
      .width(this.msg.width)
      .borderRadius($r('app.integer.chat_item_border'))
      .backgroundColor(Color.White)
      .padding({
        top: MSG_TOP_BOTTOM_PADDING,
        bottom: MSG_TOP_BOTTOM_PADDING,
        left: MSG_LEFT_RIGHT_PADDING,
        right: MSG_LEFT_RIGHT_PADDING
      })
    }
    .width($r('app.string.chat_layout_100'))
    .height(this.msg.height)
    .margin({
      top: $r('app.integer.chat_margin_top'),
    })
    .justifyContent(FlexAlign.Start)
  }
}

// 创建WrappedBuilder对象，动态路由跳转时构建页面
@Builder
export function getChatWithExpressionView(): void {
  ChatWithExpression();
}

// 动态路由第一次加载当前页面时调用，创建WrappedBuilder对象，并注册到路由中
DynamicsRouter.registerRouterPage(RouterInfo.CHAT_WITH_EXPRESSION, wrapBuilder(getChatWithExpressionView));
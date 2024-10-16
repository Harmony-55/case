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
import { AppRouter } from '@ohos/dynamicsrouter/Index';
import { MessageListDataSource } from '../model/DataSource';
import { MESSAGES_DATA } from '../mock/MockData';
import { promptAction } from '@kit.ArkUI';
import { StyledStringMessageItem } from '../components/StyledStringMessageItem';
import { image } from '@kit.ImageKit';

/**
 * 针对多行文字实现部分文本高亮和超链接的场景，提供了以下两种实现方案：
 *
 * 实现方案一：Text组件中使用ForEach遍历自定义Span对象数组，根据Span类型生成不同样式和功能的Span组件
 * 实现步骤：
 * 1. 定义 CustomSpanType 枚举类型，此处定义了 Normal、Hashtag、Mention、VideoLink 和 DetailLink 五种类型。
 * 2. 创建 CustomSpan 数据类，用于表示不同类型的 Span 对象。
 * 3. 使用 Text 组件结合 ForEach 方法遍历 spans 中的 CustomSpan 对象，根据不同的 Span 类型生成不同样式和功能的 Span 组件。
 * 4. 对于 Normal 类型的 Span，直接使用 Span 组件展示文本内容，并设置相应的样式。
 * 5. 对于 Hashtag、Mention 和 DetailLink 类型的 Span，使用 TextLinkSpan 生成带有超链接功能的 Span 组件，根据 CustomSpan 的类型和内容，实现对应的样式和交互功能，例如显示提示信息或执行其他操作。
 * 6. 对于 VideoLink 类型的 Span，使用 VideoLinkSpan 组件添加图标和超链接功能，在点击事件中显示提示信息或执行跳转视频页操作。
 *
 * 实现方案二：遍历自定义Span对象数组生成不同样式和功能的属性字符串，并将拼接后的属性字符串通过TextController控制器绑定到Text组件上
 * 实现步骤：
 * 1. 定义 CustomSpanType 枚举类型，此处定义了 Normal、Hashtag、Mention、VideoLink 和 DetailLink 五种类型。
 * 2. 创建 CustomSpan 数据类，用于表示不同类型的 Span 对象。
 * 3. 在页面的 aboutToAppear 生命周期函数中异步获取链接图标对应的 PixelMap。
 * 4. 遍历 spans 中的 CustomSpan 对象，为每个对象创建 MutableStyledString 属性字符串，并根据不同的 Span 类型给属性字符串添加指定类型样式，生成的所有属性字符创放入数组 styledStrings 中。
 * 5. 创建 paragraphStyledString 属性字符串对象，遍历 styledStrings 将每个文本片段生成的对应属性字符串追加到 paragraphStyledString 中。
 * 6. Text 组件绑定文本控制器 controller，Text组件挂载完成后使用 controller 将处理后的属性字符串 paragraphStyledString 绑定到 Text 组件上。
 * 7. 链接图标的 PixelMap 更新后，重新生成并更新已绑定的属性字符串。
 */

const BACKGROUND_CHANGE_DELAY: number = 100; // 链接变色延迟
const BORDER_RADIUS: number = 24; // 用户头像圆角
const CACHED_COUNT: number = 2; // 消息列表懒加载数量
const LAYOUT_WEIGHT: number = 1; // 组件自动分配剩余空间
const STROKE_WIDTH: number = 2; // tab下划线线宽
const MAX_STRING_LENGTH: number = 140; // 正文内容最大字符长度

/**
 * tab标签类
 */
class TabData {
  id: number; // 标签的唯一标识符
  name: string | Resource; // 标签的名称，可以是字符串或资源对象

  constructor(id: number, name: string | Resource) {
    this.id = id;
    this.name = name;
  }
}

@AppRouter({ name: 'styledtext/StyledTextMainPage' })
@Component
export struct StyledTextMainPage {
  @State currentIndex: number = 0; // 当前tab索引
  @State imagePixelMap: image.PixelMap | undefined = undefined; // 链接图标的PixelMap值
  private mockMessages: MessageListDataSource = new MessageListDataSource(); // 消息列表数据
  private controller: TabsController = new TabsController();
  // tab标签列表
  tabData: TabData[] = [
    new TabData(0, $r('app.string.styled_text_tab_bar1')),
    new TabData(1, $r('app.string.styled_text_tab_bar2'))
  ];

  async aboutToAppear(): Promise<void> {
    // 异步获取视频链接图标的PixelMap
    this.getPixelMapFromMedia($r('app.media.styled_text_ic_public_video'));
    // 初始化数据
    this.loadData();
  }

  /**
   * 从指定的媒体资源中获取PixelMap
   *
   * @param {Resource} resource - 要获取图像的媒体资源，包含资源的 bundle 名称、模块名称和 ID。
   */
  private async getPixelMapFromMedia(resource: Resource) {
    let unit8Array = await getContext(this).resourceManager.getMediaContent({
      bundleName: resource.bundleName,
      moduleName: resource.moduleName,
      id: resource.id
    });
    let imageSource = image.createImageSource(unit8Array.buffer.slice(0, unit8Array.buffer.byteLength));
    this.imagePixelMap = await imageSource.createPixelMap({
      desiredPixelFormat: image.PixelMapFormat.RGBA_8888
    });
  }

  /**
   * 加载数据
   */
  loadData() {
    MESSAGES_DATA.forEach((item => {
      this.mockMessages.pushData(item);
    }))
  }

  // 顶部tab
  @Builder
  tabBuilder(index: number, name: string | Resource) {
    Column() {
      Text(name)
        .fontColor(this.currentIndex === index ? $r('app.color.styled_text_selected_tab_name') :
        $r('app.color.styled_text_tab_name'))
        .font({
          weight: this.currentIndex === index ? FontWeight.Bold : FontWeight.Regular
        })
        .lineHeight($r('app.integer.styled_text_line_height'))
        .margin({
          top: $r('app.integer.styled_text_tab_bar_margin_top'),
          bottom: $r('app.integer.styled_text_tab_bar_margin_bottom')
        })
      Divider()
        .strokeWidth(STROKE_WIDTH)
        .color($r('app.color.styled_text_selected_tab_name'))
        .visibility(this.currentIndex === index ? Visibility.Visible : Visibility.Hidden)
    }
    .width($r('app.string.styled_text_layout_full_size'))
    .onClick(() => {
      this.currentIndex = index;
      this.controller.changeIndex(index);
    })
  }

  build() {
    Tabs({
      barPosition: BarPosition.Start, index: this.currentIndex, controller: this.controller
    }) {
      ForEach(this.tabData, (item: TabData, index: number) => {
        TabContent() {
          Column() {
            List() {
              if (this.currentIndex === 0) {
                ListItemGroup() {
                  /**
                   * 性能知识点：列表中数据较多且不确定的情况下，使用LazyForEach进行数据循环渲染。
                   * 当组件滑出可视区域外时，框架会进行组件销毁回收以降低内存占用。
                   * 文档参考链接：https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/arkts-rendering-control-lazyforeach-V5
                   */
                  LazyForEach(this.mockMessages, (messageItem: CustomMessage) => {
                    ListItem() {
                      // 实现方案一：Text组件中使用ForEach遍历自定义Span对象数组，根据Span类型生成不同样式和功能的Span组件
                      MessageItem({ messageItem: messageItem })
                    }
                  },(messageItem: CustomMessage,index: number)=> index.toString())
                }
                .divider({
                  strokeWidth: $r('app.integer.styled_text_list_divider_width'),
                  color: $r('app.color.styled_text_list_divider_color'),
                  startMargin: $r('app.string.ohos_id_card_margin_start'),
                  endMargin: $r('app.string.ohos_id_card_margin_start')
                })
              } else {
                ListItemGroup() {
                  LazyForEach(this.mockMessages, (messageItem: CustomMessage) => {
                    ListItem() {
                      // 实现方案二：遍历自定义Span对象数组生成不同样式和功能的属性字符串，并将拼接后的属性字符串通过TextController控制器绑定到Text组件上
                      StyledStringMessageItem({ messageItem: messageItem, imagePixelMap: this.imagePixelMap })
                    }
                  },(messageItem: CustomMessage,index: number)=> index.toString())
                }
                .divider({
                  strokeWidth: $r('app.integer.styled_text_list_divider_width'),
                  color: $r('app.color.styled_text_list_divider_color'),
                  startMargin: $r('app.string.ohos_id_card_margin_start'),
                  endMargin: $r('app.string.ohos_id_card_margin_start')
                })
              }
            }
            .cachedCount(CACHED_COUNT)
            .width($r('app.string.styled_text_layout_full_size'))
            .height($r('app.string.styled_text_layout_full_size'))
            .onReachEnd(() => {
              this.loadData();
            })
          }
          .width($r('app.string.styled_text_layout_full_size'))
          .height($r('app.string.styled_text_layout_full_size'))
        }
        .tabBar(this.tabBuilder(item.id, item.name))
      }, (item: TabData, index: number) => item.id.toString())
    }
    .vertical(false)
    .barMode(BarMode.Fixed)
    .barWidth($r('app.integer.styled_text_tab_bar_width'))
    .barHeight($r('app.integer.styled_text_tab_bar_height'))
    .onAnimationStart((index: number, targetIndex: number) => {
      this.currentIndex = targetIndex;
    })
    .width($r('app.string.styled_text_layout_full_size'))
    .height($r('app.string.styled_text_layout_full_size'))
    .backgroundColor($r('app.color.styled_text_bar_background_color'))
  }
}

// 消息组件
@Reusable
@Component
struct MessageItem {
  @State messageBackgroundColor: Color | Resource = $r('app.color.ohos_id_color_background'); // 消息卡片背景色
  @State clickSpanContent: string = '';
  private messageItem: CustomMessage = new CustomMessage($r('app.media.styled_text_user_image1'), ``, ``, []);
  private spans: CustomSpan[] = []; // 经过处理后的自定义span列表数据

  aboutToAppear(): void {
    this.processCustomMessage(this.messageItem);
  }

  aboutToReuse(params: Record<string, CustomMessage>): void {
    this.messageItem = params.messageItem;
  }

  // 判断正文内容是否超过140字符，超过140需要截取字符串并显示...全文
  processCustomMessage(customMessage: CustomMessage): void {
    let charCount = 0; // 遍历拼接customMessage.spans，记录已拼接的字符串长度
    let spans: CustomSpan[] = []; // 用于存储处理后的文本

    customMessage.spans.forEach((span, index) => {
      if (charCount >= MAX_STRING_LENGTH) {
        return;
      }
      if (charCount + span.content.length >= MAX_STRING_LENGTH) {
        if (span.type === CustomSpanType.Normal) {
          // 正文内容下标140处为普通文本，截取该文本到下标140的字符串并拼接...
          spans.push(new CustomSpan(CustomSpanType.Normal, `${span.content.substring(0, MAX_STRING_LENGTH - charCount)}...`));
        } else {
          // 正文内容下标140处为非普通文本，不截断直接拼接...
          spans.push(new CustomSpan(CustomSpanType.Normal, '...'));
        }
        // 添加全文链接文本
        spans.push(new CustomSpan(CustomSpanType.DetailLink, '全文'));
        return;
      } else {
        spans.push(span);
      }
      charCount += span.content.length;
    })
    this.spans = spans;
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

  // 仅文本的超链接Span组件
  @Builder
  textLinkSpanBuilder(item: CustomSpan){
    Span(item.content)
      .fontColor($r('app.color.styled_text_link_font_color'))// 超链接字体颜色
      .fontSize($r('app.string.ohos_id_text_size_body1'))
      .textBackgroundStyle({ color: this.clickSpanContent === item.content ? $r('app.color.styled_text_link_clicked_background_color') : Color.Transparent })
      .onClick(() => {
        setTimeout(() => {
          this.clickSpanContent = '';
        }, BACKGROUND_CHANGE_DELAY)
        this.clickSpanContent = item.content;
        // 根据文本超链接的类型做相应处理
        if (item.type === CustomSpanType.Hashtag) {
          promptAction.showToast({
            message: $r('app.string.styled_text_hashtag_toast_message')
          });
        } else if (item.type === CustomSpanType.Mention) {
          promptAction.showToast({
            message: $r('app.string.styled_text_user_page_toast_message')
          });
        } else {
          promptAction.showToast({
            message: $r('app.string.styled_text_content_details_toast_message')
          });
        }
      })
  }

  // 带有图标的视频链接Span组件
  @Builder
  videoLinkSpanBuilder(item: CustomSpan){
    ContainerSpan() {
      ImageSpan($r('app.media.styled_text_ic_public_video'))
        .height($r('app.integer.styled_text_video_link_icon_height'))
        .verticalAlign(ImageSpanAlignment.CENTER)
      Span(item.content)
        .fontColor($r('app.color.styled_text_link_font_color'))
        .fontSize($r('app.string.ohos_id_text_size_body1'))
        .onClick(() => {
          setTimeout(() => {
            this.clickSpanContent = '';
          }, BACKGROUND_CHANGE_DELAY)
          promptAction.showToast({
            message: $r('app.string.styled_text_video_function_message')
          });
        })
    }
    .textBackgroundStyle({ color: this.clickSpanContent === item.content ? $r('app.color.styled_text_link_clicked_background_color') : Color.Transparent })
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

      // 文本消息，一次加载完成，不使用LazyForEach
      // TODO：知识点：Text组件通过ForEach遍历文本数据，根据文本数据的类型渲染相应的组件，实现部分文本的特殊样式和点击处理。
      Text() {
        ForEach(this.spans, (item: CustomSpan) => {
          if (item.type === CustomSpanType.Normal) {
            Span(item.content)
              .fontSize($r('app.string.ohos_id_text_size_body1'))
          } else if (item.type === CustomSpanType.Hashtag || item.type === CustomSpanType.Mention || item.type === CustomSpanType.DetailLink) {
            this.textLinkSpanBuilder(item)
          } else {
            this.videoLinkSpanBuilder(item)
          }
        }, (item: CustomSpan, index: number) => index.toString())
      }
      .width($r('app.string.styled_text_layout_full_size'))
      .fontSize($r('app.string.ohos_id_text_size_body1'))
      .margin({ top: $r('app.string.ohos_id_card_margin_start') })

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

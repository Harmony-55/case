// 新闻浏览界面，新闻内容使用web实现，评论区用List，web的滚动和list组件滚动能无缝衔接，像同一个滚动组件


import { CommentData, CommentModel } from '../model/CommentMode';
import { promptAction } from '@kit.ArkUI';
import { curUser, mockData } from '../mock/DetailData';
import { CommentInputDialog } from './CommentInputDialog';
import { CommentPage } from './CommentPage';
import { webview } from '@kit.ArkWeb';
import { AppRouter } from '@ohos/dynamicsrouter/Index';
import util from '@ohos.util';
import web_webview from '@ohos.web.webview';


const SEARCH_BUTTON: string = '搜索'; // 搜索按钮文字

class Detail {
  type: number = 0;
  content: string = "";
}

@AppRouter({ name: "containernestedslide/NewsDetailPage" })
@Component
export struct NewsDetailPage {
  @State isTopShowAvatar: boolean = false;
  webviewController: webview.WebviewController = new webview.WebviewController();
  @State detail: Detail[] = [];
  @State changeValue: string = ''; // 搜索框关键词
  private listScroller: Scroller = new Scroller();
  // 评论列表
  @State commentList: CommentData = new CommentData();
  // 当前用户
  @State curUser: string = curUser;
  // 被回复人昵称
  @State replyUser: string = "";
  // 被回复人id
  @State replyId: string = "";
  // 评论中的文字
  @State textInComment: string = "";
  @LocalStorageLink('currentBreakPoint') currentBreakPoint: string = 'sm';
  @State isLargeDevice: boolean = false;
  scroller: Scroller = new Scroller();
  private controllerSearch: SearchController = new SearchController();
  @State listPosition: number = 0; // 0代表滚动到List顶部，1代表中间值，2代表滚动到List底部。
  @State ifFollow: boolean = false; // 0代表滚动到List顶部，1代表中间值，2代表滚动到List底部。
  @State webHeight: number = 0;
  private isWebAtEnd: boolean = false; // web组件是否滚动到底部，ture到Web底部，false还未到底部。
  private scrollTop: number = 0;
  // 评论输入弹窗
  dialogController: CustomDialogController | null = new CustomDialogController({
    builder: CommentInputDialog({
      textInComment: $textInComment,
      placeholder: '@' + this.replyUser, // 回复样式为：@回复人昵称
      publish: () => this.publishComment()
    }),
    autoCancel: true,
    alignment: DialogAlignment.Bottom,
    customStyle: true,
    offset: {
      dx: 0,
      dy: -20
    }
  });

  getWebHeight() { // 获取web组件可视内容高度
    try {
      this.webviewController?.runJavaScriptExt('window.innerHeight', (error, result) => { // 获取web组件可视内容高度
        if (error || !result) {
          return;
        }
        if (result.getType() === webview.JsMessageType.NUMBER) {
          this.webHeight = result.getNumber()
        }
      })
    } catch (error) {
    }
  }

  // 发布评论
  publishComment(): void {
    // 生成评论id
    const uuid: string = util.generateRandomUUID();
    // 添加一条评论，包含评论id、头像、昵称、回复id、回复昵称、回复文本
    const comment: CommentModel =
      new CommentModel(uuid, $r('app.media.user_select'), this.curUser, this.replyId, this.replyUser,
        this.textInComment, new CommentData());
    // 通过回复id获取该评论的父评论
    const parentComment = this.commentList.getParentData(this.replyId);
    // 如果获取到了父评论，则将该评论加到父评论下
    if (parentComment) {
      parentComment.replyList.addDataFirst(comment);
    } else {
      // 否则自己作为父评论
      this.commentList.addDataFirst(comment);
    }
    // 评论完成将回复人信息置空
    this.replyId = "";
    this.replyUser = "";
    // 滑动置顶
    this.scroller.scrollToIndex(0, true, ScrollAlign.START);
  }

  getWebScrollTop() { // 检测web组件是否滚动到边界，ture到Web底部，false还未到底部。
    try {
      this.webviewController.runJavaScriptExt('document.documentElement.scrollTop || document.body.scrollTop',
        // 获取web组件滚动偏移量
        (error, result) => {
          if (error || !result) {
            return;
          }
          let type = result.getType();
          if (type === webview.JsMessageType.NUMBER) {
            this.scrollTop = result.getNumber();
            let pageHeight = this.webviewController.getPageHeight(); // 获取web组件自身高度
            this.isWebAtEnd = false;
            if (this.scrollTop + this.webHeight >= pageHeight) {
              this.isWebAtEnd = true;
            }
          }
        });
    } catch (error) {
      console.error('error'+error);
    }
  }

  aboutToAppear() {
    // 添加模拟数据
    this.commentList = mockData();
    // TODO: 高性能知识点: 提前初始化WebView内核
    webview.WebviewController.initializeWebEngine();
  }

  aboutToDisappear() {
    // 将dialogController置空
    this.dialogController = null;
  }

  build() {
    RelativeContainer() {
      Row() {
        Image($r('app.media.batman'))
          .height(40)
          .width(40)
          .borderRadius(30)
          .id('pic')
          .autoResize(true)
        Row() {
          if (!this.ifFollow) {
            Text("+关注")
              .fontColor('#ff3d36')
              .fontSize(11)
              .borderRadius(3)
              .height(16)
              .width(40)
              .backgroundColor('#ffeeee')
              .textAlign(TextAlign.Center)
              .alignRules({
                top: { anchor: 'pic', align: VerticalAlign.Bottom },
                left: { anchor: 'pic', align: HorizontalAlign.Start }
              })
              .id('follow')
              .onClick(() => {
                this.ifFollow = true;
              })
          } else {
            Text("已关注")
              .fontColor('#a0a1a6')
              .borderRadius(3)
              .fontSize(11)
              .height(16)
              .width(40)
              .backgroundColor('#f4f5f7')
              .textAlign(TextAlign.Center)
              .alignRules({
                top: { anchor: 'pic', align: VerticalAlign.Bottom },
                left: { anchor: 'pic', align: HorizontalAlign.Start }
              })
              .id('follow')
              .onClick(() => {
                this.ifFollow = false;
              })
          }
        }
        .margin({ left: -40, bottom: -30 })
        .alignRules({
          top: { anchor: 'pic', align: VerticalAlign.Bottom },
          left: { anchor: 'pic', align: HorizontalAlign.Start }
        })
        .id('follow')

        Search({
          value: this.changeValue,
          placeholder: "搜你想看的",
          controller: this.controllerSearch
        })
          .enableKeyboardOnFocus(false)
          .searchButton(SEARCH_BUTTON)
          .width('780px')
          .margin({ left: 15 })
          .height('75%')
          .backgroundColor(Color.White)
          .placeholderColor(Color.Grey)
          .placeholderFont({
            size: 14,
            weight: 400
          })
          .onSubmit((value: string) => {
            promptAction.showToast({ message: '仅做样式展示' });
          })
          .onChange((value: string) => {
            this.changeValue = value;
          })
        Row() {
          Text('听')
            .fontSize(18)
            .margin({ left: 15 })

          Image($r('app.media.more'))
            .height(30)
            .width(30)
            .margin({ left: 15 })
        }.alignRules({
          left: { anchor: "__container__", align: HorizontalAlign.Start }
        })
        .width('253px')
      }
      .justifyContent(FlexAlign.Start)
      .width('100%')
      .height(55)
      .padding({ left: 10, right: 10 })
      .id("row_title")
      .alignRules({
        top: { anchor: "__container__", align: VerticalAlign.Top }
      })

      Scroll(this.scroller) {
        Column() {
          // web
          Web({ src: $rawfile("news.html"), controller: this.webviewController })
            .onPageEnd(() => {
              // TODO：知识点：调用Web滚动控制器方法，设置Web禁用触摸的滚动
              this.webviewController.setScrollable(false, webview.ScrollType.EVENT);
              this.getWebHeight();
            })
            // 给组件绑定自定义手势识别器判定回调方法。
            .onGestureRecognizerJudgeBegin((event: BaseGestureEvent, current: GestureRecognizer,
              others: Array<GestureRecognizer>) => {
              if (current.isBuiltIn() && current.getType() == GestureControl.GestureType.PAN_GESTURE) {
                // TODO：知识点：使用onGestureRecognizerJudgeBegin方法，禁用web自带的pan手势触发。
                return GestureJudgeResult.REJECT; // 禁用web自带的pan手势触发
              }
              return GestureJudgeResult.CONTINUE;
            })
            .verticalScrollBarAccess(false)

          Row() {
            Text("评论 306")
              .fontSize(20)
              .fontWeight(FontWeight.Bold)

            Blank()

            Text("526 赞 | 49 转发")
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
          }
          .width('95%')
          .height(30)

          // List
          List({ scroller: this.listScroller }) {
            LazyForEach(this.commentList, (item: CommentModel) => {
              ListItem() {
                CommentPage(
                  {
                    commonData: item,
                    replyId: $replyId,
                    replyUser: $replyUser,
                    curUser: this.curUser,
                    dialogController: this.dialogController
                  }
                )
              }
            }, (item: CommentModel) => JSON.stringify(item))
          }
          .alignListItem(ListItemAlign.Center)
          .scrollBar(BarState.Off)
          .maintainVisibleContentPosition(true)
          .enableScrollInteraction(false) // TODO：知识点：禁用List组件的手势
          .height('100%')
          .backgroundColor('#ffffff')
        }
        .width('100%')
      }
      // TODO：知识点：让scroll不滚动，通过绑定onScrollFrameBegin，将剩余滚动偏移量返回0，scroll就不会滚动，也不会停止惯性滚动动画。
      .onScrollFrameBegin((offset: number, state: ScrollState) => {
        this.getWebScrollTop(); // 检测web组件是否滚动到边界
        if (offset > 0) { // 当页面下滑
          if (!this.isWebAtEnd) { // 还没触到web底部
            this.webviewController.scrollBy(0, offset) // 通过调用Web的WebController.scrollBy接口，滚动偏移派发给web
            return { offsetRemain: 0 } // 将Scroll剩余滚动偏移量返回0，scroll就不会滚动，也不会停止惯性滚动动画
          } else if (this.scroller.isAtEnd()) { // 检测scroll组件滚动到了下边界
            this.listScroller.scrollBy(0, offset) // 通过调用List滚动控制器的scrollBy接口，滚动偏移派发给List
            return { offsetRemain: 0 }
          }
        } else if (offset < 0) { // 当页面上滑
          if (this.listScroller.currentOffset().yOffset > 0) { // 检测List还没到上边界
            this.listScroller.scrollBy(0, offset) // 通过调用List滚动控制器的scrollBy接口，滚动偏移派发给List
            return { offsetRemain: 0 } // 将Scroll剩余滚动偏移量返回0，scroll就不会滚动，也不会停止惯性滚动动画
          } else if (this.scroller.currentOffset().yOffset <= 0) { // 检测scroll组件滚动到了上边界
            this.webviewController.scrollBy(0, offset) // 通过调用Web的WebController.scrollBy接口，滚动偏移派发给web
            return { offsetRemain: 0 }
          }
        }
        return { offsetRemain: offset } // 否则，scroll自身滚动
      })
      .scrollable(ScrollDirection.Vertical)
      .width("100%")
      .scrollBar(BarState.Off)
      .id('scroll_content')
      .alignRules({
        top: { anchor: "row_title", align: VerticalAlign.Bottom },
        bottom: { anchor: "relative_publish", align: VerticalAlign.Top },
        middle: { anchor: "__container__", align: HorizontalAlign.Center },
      })

      Column() {
        Text("发布评论")
          .width('100%')
          .height(40)
          .borderRadius(30)
          .backgroundColor(Color.White)
          .border({
            width: $r('app.integer.text_flow_text_input_hint_border_width'),
            color: $r('app.color.text_flow_color_comment_text_border')
          })
          .padding({left:15})
          .onClick(() => {
            if (this.dialogController !== null) {
              this.textInComment = "";
              this.replyId = "";
              this.replyUser = "";
              // 打开评论输入弹窗
              this.dialogController.open();
            }
          })
        PublishView();
      }
      .id('relative_publish')
      .width('100%')
      .padding({ left: 10, right: 10, top: 10 })
      .height(100)
      .alignRules({
        bottom: { anchor: "__container__", align: VerticalAlign.Bottom },
        middle: { anchor: "__container__", align: HorizontalAlign.Center }
      })
    }
    .height('100%')
    .width("100%")
  }
}

@Component
export struct PublishView {
  build() {
    Row() {
      Text() {
        ImageSpan($r('app.media.share'))
          .width(20)
          .height(20)
          .objectFit(ImageFit.Fill)
          .verticalAlign(ImageSpanAlignment.CENTER)
          .margin({ left: 5, right: 8 })
        Span('分享')

      }.width('25%')


      Text() {
        ImageSpan($r('app.media.comment'))
          .width(20)
          .height(20)
          .objectFit(ImageFit.Fill)
          .verticalAlign(ImageSpanAlignment.CENTER)
          .margin({ left: 18, right: 8 })
        Span('评论')
      }.width('25%')

      Text() {
        ImageSpan($r('app.media.follow'))
          .width(20)
          .height(20)
          .verticalAlign(ImageSpanAlignment.CENTER)
          .margin({ left: 18, right: 8 })
        Span('点赞')

      }.width('25%')

      Text() {
        ImageSpan($r('app.media.star'))
          .width(20)
          .height(20)
          .verticalAlign(ImageSpanAlignment.CENTER)
          .margin({ left: 18, right: 8 })
        Span('收藏')
      }.width('25%')
    }.height(60)
    .width('100%')
  }
}
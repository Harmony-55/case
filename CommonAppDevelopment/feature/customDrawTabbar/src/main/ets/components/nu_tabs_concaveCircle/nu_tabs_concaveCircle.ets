import { CanvasClipGroove, CanvasCreateRectangle } from './utils/CanvasApi'
// import { RaisedCircle } from './utils/RaisedCircle'
import animator, { AnimatorResult } from '@ohos.animator';
import componentUtils from '@ohos.arkui.componentUtils'
import inspector from '@ohos.arkui.inspector'
import { getImageUrl } from '../../Utils/Functions';
import { TabMenusInterface_IRequired } from '../../Types/TabMenusInterface';
import { RaisedCircle } from '../../Utils/CirclClass';


@Component
export struct nu_tabs_concaveCircle {
  /**
   * 当前选中项
   */
  @Link selectIndex: number;
  /**
   * Tabs 高度
   */
  @Prop TabHeight: number = 60;
  /**
   * 选项数据集合
   */
  @Link TabsMenu: TabMenusInterface_IRequired[];
  /**
   * 背景色
   */
  @Prop TabsBgColor: string | number | CanvasGradient | CanvasPattern = Color.White;
  /**
   * 选中球填充色
   */
  @Prop TabsSelectBgColor: Color | number | string | Resource = "rgba(92, 187, 183,1)";
  /**
   * 字体颜色
   */
  @Prop TabsFontColor: Color | number | string | Resource = Color.Black;
  /**
   * 选中时字体颜色
   */
  @Prop TabsSelectFontColor: Color | number | string | Resource = Color.Black;
  // *******************************************************************************************
  // canvas 数据
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings)
  // 悬浮球半径
  @State RaisedCircleInfo: RaisedCircle | undefined = undefined;
  // 动画
  private canvasAnimator: AnimatorResult | undefined = undefined
  // 当前凹槽位置
  @State AnimationPositionX: number = 0
  // 图片选中偏移量
  @State imageOffsetY: number = 0
  // 图片宽高
  @State imageWH: number = 0;
  // 获取第一份
  listener: inspector.ComponentObserver | undefined = undefined;
  @State concaveCircleId: string = `nu_concaveCircle_image_${new Date().getTime()}_`;

  // 创建移动动画
  createAnimation() {
    let _this = this
    if (!this.RaisedCircleInfo) {
      return;
    }
    this.canvasAnimator = animator.create({
      duration: 1000,
      easing: "ease",
      delay: 0,
      fill: "forwards",
      direction: "normal",
      iterations: 1,
      begin: _this.AnimationPositionX,
      end: _this.RaisedCircleInfo?.getMenuCenterX(_this.selectIndex)
    })
    this.canvasAnimator.onFrame = (value: number) => {
      _this.AnimationPositionX = value;
      _this.RaisedCircleInfo?.setPositionXY({ x: value - _this.RaisedCircleInfo.CircleRadius })
      _this.createCanvas()
    }
    this.canvasAnimator.play()
  }

  // 创建 canvas 背景 和 凹槽
  createCanvas() {
    if (this.RaisedCircleInfo) {
      this.context.reset()
      CanvasCreateRectangle({
        context: this.context,
        // height: 100,
        TabsBgColor: this.TabsBgColor
      })
      CanvasClipGroove({
        context: this.context,
        // height: 100,
        menuLength: this.TabsMenu.length,
        center: this.AnimationPositionX,
      })
    }
  }

  // 初始化 canvas 数据
  initCanvas() {
    this.RaisedCircleInfo = new RaisedCircle(this.context, this.TabsMenu.length);
    this.imageWH = this.RaisedCircleInfo.CircleRadius * 2 * 0.7;
    this.createAnimation()
  }

  /**
   * 初始化获取 选中图片偏移量
   */
  getImageOffsetY() {
    let onLayoutComplete: () => void = (): void => {
      let modePosition = componentUtils.getRectangleById(`${this.concaveCircleId}0`)
      if (modePosition.localOffset) {
        this.imageOffsetY = px2vp(modePosition.localOffset.y) + px2vp(modePosition.size.height) / 2;
        // this.imageWH / 2;
        this.listener?.off('draw')
      }
    }
    let FuncDraw = onLayoutComplete;
    this.listener?.on('draw', FuncDraw)
  }

  aboutToAppear(): void {
    this.listener = inspector.createComponentObserver(`${this.concaveCircleId}0`)
    this.getImageOffsetY()
  }


  @Builder
  TabItem(item: TabMenusInterface_IRequired, index: number) {
    Column() {
      /**
       * 当具有图片时才显示图片
       */
      if (item.image) {
        Image(getImageUrl(item as TabMenusInterface_IRequired, index, this.selectIndex))
          .size({
            width: this.imageWH,
            height: this.imageWH,
          })
          .interpolation(ImageInterpolation.High)
          .offset({
            y: this.selectIndex == index ? -this.imageOffsetY : 0,
          })
          .id(`${this.concaveCircleId}${index}`)
      }

      /**
       * 菜单文字
       */
      Text(`${item.text}`)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .textAlign(TextAlign.Center)
        .width("100%")
        .fontColor(this.selectIndex == index ? (item.TabsFontColor || this.TabsFontColor) :
          (item.TabsSelectFontColor || this.TabsSelectFontColor))


    }
    .onClick(() => {
      animateTo({
        duration: 1000
      }, () => {
        this.selectIndex = index;
      })
      this.createAnimation()
    })
    .layoutWeight(1)
    .height("100%")
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Stack() {

      /**
       * 背景 - 实现 凹槽 部分
       */
      Canvas(this.context)
        .width('100%')
        .height('100%')
        .onReady(() => this.initCanvas())

      /**
       * 凹槽 上方球体部分
       */
      if (this.RaisedCircleInfo) {
        Column()
          .width(this.RaisedCircleInfo.CircleRadius * 2)
          .height(this.RaisedCircleInfo.CircleRadius * 2)
          .borderRadius(this.RaisedCircleInfo.CircleRadius)
          .backgroundColor(this.TabsSelectBgColor)
          .position({
            x: this.RaisedCircleInfo.positionX,
            y: this.RaisedCircleInfo.positionY
          })
      }

      /**
       * 菜单选项
       */
      Row() {
        ForEach(this.TabsMenu || [], (item: TabMenusInterface_IRequired, index: number) => {
          this.TabItem(item, index)
        })
      }
      .width("100%")
      .height("100%")

    }
    .width("100%")
    .height(this.TabHeight)

  }
}

import { CommonConstants } from "../common/CommonConstants";
import { display, promptAction, window } from "@kit.ArkUI";
import { BusinessError } from "@kit.BasicServicesKit";
import { vibrator } from "@kit.SensorServiceKit";
import { AttributeInterface } from "../model/AttributeInterface";

enum Direction {
  LEFT,
  RIGHT
}

@Component
export struct FloatingWindow {
  // 工具栏UI
  @BuilderParam content: () => void = this.toolBox;
  // 悬浮球UI
  @BuilderParam floatBall: ($$: AttributeInterface) => void = this.toolTouch;
  // 单位: vp
  threshold: number | string = CommonConstants.ADSORPTION_THRESHOLD;
  // 悬浮球堆叠优先级
  level: number = Number.MAX_VALUE;

  // 工具栏是否可见
  @State visible: Visibility = Visibility.Hidden;
  @State offsetX: number | undefined = undefined;
  @State offsetY: number | undefined = undefined;
  // 工具栏展开方向
  @State unfoldDirection: Direction = Direction.LEFT;
  @State cW: number = 0;
  @State cH: number = 0;
  @State toolBoxWidth: number = 0;
  // 悬浮窗禁用标志
  @State disable: boolean = false;

  private initialH: number = 0;
  private initialW: number = 0;
  private screenH: number = 0;
  private screenW: number = 0;
  private offsetX_: number = 0;
  private offsetY_: number = 0;
  private screenOrientation: number = 0; // 0: 竖屏, 1: 横屏
  // 系统非安全区域
  private avoidSysHeight: number = 0;
  private avoidNavHeight: number = 0;
  // 悬浮球吸边的阈值距离
  private adpThreshold: number = 0;

  aboutToAppear() {
    let displayClass: display.Display = display.getDefaultDisplaySync();
    this.initialW = this.screenW = px2vp(displayClass.width);
    this.initialH = this.screenH = px2vp(displayClass.height);
    window.getLastWindow(this.getUIContext().getHostContext(), (err: BusinessError, mainWindow: window.Window) => {
      let avoidArea = mainWindow.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM);
      this.avoidSysHeight = px2vp(avoidArea.topRect.height);
      avoidArea = mainWindow.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR);
      this.avoidNavHeight = px2vp(avoidArea.bottomRect.height);
      this.screenOrientation = 1 & display.getDefaultDisplaySync().orientation;
      this.screenH -= this.screenOrientation === 0 ? this.avoidSysHeight + this.avoidNavHeight : this.avoidNavHeight;
      console.log(`${avoidArea.topRect.height}, ${avoidArea.leftRect.width}, ${avoidArea.bottomRect.height}, ${avoidArea.rightRect.width}`)
    });
    this.threshold = this.threshold.toString();
    this.threshold = this.threshold.trim();
    this.checkArguments();
  }

  checkArguments() {
    // TODO: 检测输入阈值是否符合百分比以及数字要求
  }

  build() {
    RelativeContainer() {

      Row() {
        Blank()
          .height(CommonConstants.FULL_PERCENT)
          .width(CommonConstants.HALF_PERCENT)
          .visibility(Visibility.Hidden)
        Row() {
          Blank()
            .height(CommonConstants.FULL_PERCENT)
            .width(this.unfoldDirection === Direction.RIGHT ? this.cW * CommonConstants.LEFT_PADDING : this.cW * (CommonConstants.LEFT_PADDING - 0.5))
            .backgroundColor(Color.Transparent)
          Column() {
            this.content();
          }
          .backgroundColor(Color.Transparent)
          .onSizeChange((oldValue: SizeOptions, newValue: SizeOptions) => {
            if (newValue.width !== undefined) {
              this.toolBoxWidth = Number.parseFloat(newValue.width.toString());
            }
          })
          Blank()
            .height(CommonConstants.FULL_PERCENT)
            .width(this.unfoldDirection === Direction.LEFT ? this.cW * CommonConstants.LEFT_PADDING : this.cW * (CommonConstants.LEFT_PADDING - 0.5))
            .backgroundColor(Color.Transparent)
        }
        .height(CommonConstants.FULL_PERCENT)
        .width(this.cW * (2 * CommonConstants.LEFT_PADDING - 0.5) + this.toolBoxWidth)
        .backgroundColor(Color.Transparent)
      }
      .id("toolBox")
      .visibility(this.visible)
      .animation({
        duration: CommonConstants.ANIMATION_DURATION,
        iterations: 1
      })
      .reverse(this.unfoldDirection === Direction.RIGHT ? false : true)
      .height(CommonConstants.FULL_PERCENT)
      .width(CommonConstants.FULL_PERCENT)
      .alignRules(
        this.unfoldDirection === Direction.RIGHT ?
          {
            left: {anchor: "button", align: HorizontalAlign.Start},
            top: {anchor: "button", align: VerticalAlign.Top},
            bottom: {anchor: "button", align: VerticalAlign.Bottom}
          } :
          {
            right: {anchor: "button", align: HorizontalAlign.End},
            top: {anchor: "button", align: VerticalAlign.Top},
            bottom: {anchor: "button", align: VerticalAlign.Bottom}
          }
      )

      Column() {
        this.floatBall({disable: this.disable});
      }
      .id("button")
      .height(CommonConstants.FULL_PERCENT)
      .width(CommonConstants.FULL_PERCENT)
      .backgroundColor(Color.Transparent)
      // .backgroundColor(0xD3D3D3)
      .gesture(
        GestureGroup(GestureMode.Exclusive,
          PanGesture()
            .onActionStart((event: GestureEvent) => {
              this.offsetX_ = 0;
              this.offsetY_ = 0;
            })
            .onActionUpdate((event: GestureEvent) => {
              // 保证悬浮球保持在屏幕内
              let curX = Math.max(this.offsetX! + event.offsetX - this.offsetX_, 0);
              let curY = Math.max(this.offsetY! + event.offsetY - this.offsetY_, 0);
              curX = Math.min(curX, this.screenW - this.cW);
              curY = Math.min(curY, this.screenH - this.cH);
              // console.log(`PanGesture, ${curX}, ${curY}, ${this.offsetX + event.offsetX - this.offsetX_}, ${this.offsetY + event.offsetY - this.offsetY_}`)
              this.offsetX_ += curX - this.offsetX!;
              this.offsetY_ += curY - this.offsetY!;
              this.offsetX = curX;
              this.offsetY = curY;
            })
            .onActionEnd((event: GestureEvent) => {
              let left: number = this.offsetX!;
              let leftMargin: number = left;
              let rightMargin: number = this.screenW - leftMargin - this.cW;
              // 更新工具栏展开方向
              this.unfoldDirection = leftMargin <= rightMargin ? Direction.RIGHT : Direction.LEFT;
              // 吸附效果实现
              this.closeToBorder(left, left + this.cW, 0, this.screenW, this.adpThreshold);
            }),
          LongPressGesture()
            .onAction((event: GestureEvent) => {
              console.log(`LongPressGesture Start`)
              // TODO: 工具箱禁用逻辑
              this.disable = !this.disable;
              vibrator.startVibration({
                type: 'preset',
                effectId: 'haptic.clock.timer',
                count: 1,
              }, {
                id: 0,
                usage: 'alarm'
              }, (error: BusinessError) => {
              })
              if (this.disable)
                this.rebuildForDisable();
              else
                this.rebuildForAble();
            })
            .onActionEnd((event: GestureEvent) => {
              console.log(`LongPressGesture End`)
            })
            .onActionCancel(() => {
              console.log(`LongPressGesture Cancel`)
              this.disable = !this.disable;
              if (this.disable)
                this.rebuildForDisable();
              else
                this.rebuildForAble();
            }),
          TapGesture()
            .onAction((event: GestureEvent) => {
              console.log(`TapGesture`)
              this.visible = this.visible === Visibility.Hidden ? Visibility.Visible : Visibility.Hidden;
            })
        ))
      // TODO: 知识点: 通过拒绝点击手势保证点击手势顺利向上传递
      .onGestureJudgeBegin((gestureInfo: GestureInfo, event: BaseGestureEvent) => {
        if (gestureInfo.type === GestureControl.GestureType.TAP_GESTURE) {
          return this.disable ? GestureJudgeResult.REJECT : GestureJudgeResult.CONTINUE;
        }
        return GestureJudgeResult.CONTINUE;
      })
    }
    .offset({
      x: this.offsetX + "vp",
      y: this.offsetY + "vp"
    })
    .onAreaChange((oldValue: Area, newValue: Area) => {
      // console.log(`onAreaChange`)
      this.cW = Number.parseFloat(newValue.width.toString());
      this.cH = Number.parseFloat(newValue.height.toString());
      let left: number = 0;
      let right: number = 0;
      if (this.offsetX === undefined || this.offsetY === undefined) {
        this.offsetX =
          newValue.globalPosition.x === undefined ? 0 : Number.parseFloat(newValue.globalPosition.x.toString());
        this.offsetY =
          newValue.globalPosition.y === undefined ? 0 : Number.parseFloat(newValue.globalPosition.y.toString());
        left = this.offsetX;
        right = this.screenW - left - this.cW;
      } else if ((1 & display.getDefaultDisplaySync().orientation) !== this.screenOrientation) { // 横竖屏切换
        this.screenOrientation ^= 1;
        // console.log(`${this.offsetX}, ${this.offsetY}, ${this.screenW}, ${this.screenH}`)
        left = this.offsetX;
        right = this.screenW - left - this.cW;
        let top: number = this.offsetY;
        let bottom: number = this.screenH - top - this.cH;
        this.unfoldDirection = left <= right ? Direction.RIGHT : Direction.LEFT;
        // console.log(`onAreaChange: ${(left / this.screenW)}`)
        // console.log(`onAreaChange, ${top / this.screenH}`)
        let newScreenW = this.screenOrientation === 0 ? this.initialW : this.initialH;
        let newScreenH = this.screenOrientation === 0 ? (this.initialH - this.avoidSysHeight - this.avoidNavHeight) : (this.initialW - this.avoidNavHeight);
        // TODO: 知识点: 通过悬浮球与左右屏之间的大小比例，来判断是使用左边距百分比还是右边距百分比实现等效转换
        this.offsetX = left <= right ? (left / this.screenW * newScreenW) : (newScreenW - (right / this.screenW) * newScreenW - this.cW);
        // TODO: 知识点: 通过悬浮球与上下屏之间的大小比例，来判断是使用上边距百分比还是下边距百分比实现等效转换
        this.offsetY = top <= bottom ? (top / this.screenH * newScreenH) : (newScreenH - (bottom / this.screenH) * newScreenH - this.cH);
        this.screenH = newScreenH;
        this.screenW = newScreenW;
      }
      this.unfoldDirection = left <= right ? Direction.RIGHT : Direction.LEFT;
      // TODO: 百分比转换
      this.threshold = this.threshold.toString();
      if (this.threshold.includes("%")) {
        this.adpThreshold = Number.parseFloat(this.threshold.replace("%", "")) / 100 * this.screenW;
        return;
      }
      this.adpThreshold = Number.parseFloat(this.threshold.toString());
    })
    .zIndex(this.level)
    .height(CommonConstants.FULL_PERCENT)
    .width(CommonConstants.FULL_PERCENT)

  }

  rebuildForDisable() {
    // TODO: 禁用悬浮窗后的UI逻辑
    this.visible = Visibility.Hidden;
  }

  rebuildForAble() {
    // TODO: 启用悬浮窗的UI逻辑
  }

  closeToBorder(left: number, right: number, parentLeft: number, parentRight: number, threshold: number): void {
    let distance: number = 0;
    if ((distance = left - parentLeft) < threshold || (distance = right - parentRight) > -threshold) {
      animateTo({
        duration: CommonConstants.ANIMATION_DURATION,
        iterations: 1,
        playMode: PlayMode.Normal
      }, () => {
        this.offsetX! -= distance;
      })
    }
  }

  @Builder
  toolBox() {
    Row() {
      Image($r("app.media.AI_circle_viewfinder"))
        .height(this.cH * CommonConstants.COMPONENT_SIZE)
        .width(this.cH * CommonConstants.COMPONENT_SIZE)
        .objectFit(ImageFit.Fill)
        .onClick(() => {
          promptAction.showToast({
            message: '点击逻辑自行实现',
            duration: 2000
          });
        })
      Blank()
        .height(CommonConstants.FULL_PERCENT)
        .width(this.cH * CommonConstants.INTERVAL_BETWEEN_COMPONENTS)
      Image($r("app.media.AI_form"))
        .height(this.cH * CommonConstants.COMPONENT_SIZE)
        .width(this.cH * CommonConstants.COMPONENT_SIZE)
        .objectFit(ImageFit.Fill)
        .onClick(() => {
          promptAction.showToast({
            message: '点击逻辑自行实现',
            duration: 2000
          });
        })
      Blank()
        .height(CommonConstants.FULL_PERCENT)
        .width(this.cH * CommonConstants.INTERVAL_BETWEEN_COMPONENTS)
      Image($r("app.media.AI_keyboard"))
        .height(this.cH * CommonConstants.COMPONENT_SIZE)
        .width(this.cH * CommonConstants.COMPONENT_SIZE)
        .objectFit(ImageFit.Fill)
        .onClick(() => {
          promptAction.showToast({
            message: '点击逻辑自行实现',
            duration: 2000
          });
        })
      Blank()
        .height(CommonConstants.FULL_PERCENT)
        .width(this.cH * CommonConstants.INTERVAL_BETWEEN_COMPONENTS)
      Image($r("app.media.AI_lightbulb_max"))
        .height(this.cH * CommonConstants.COMPONENT_SIZE)
        .width(this.cH * CommonConstants.COMPONENT_SIZE)
        .objectFit(ImageFit.Fill)
        .onClick(() => {
          promptAction.showToast({
            message: '点击逻辑自行实现',
            duration: 2000
          });
        })
    }
    .height(CommonConstants.FULL_PERCENT)
    .width(this.cW * (4 * CommonConstants.COMPONENT_SIZE+ 3 * CommonConstants.INTERVAL_BETWEEN_COMPONENTS))
  }

  @Builder
  toolTouch() {
    Button(){
      Button()
        .height(CommonConstants.EIGHTY_PERCENT)
        .width(CommonConstants.EIGHTY_PERCENT)
        .backgroundColor(!this.disable ? Color.Gray : Color.Red)
        .opacity(0.5)
    }
    .height(CommonConstants.FULL_PERCENT)
    .width(CommonConstants.FULL_PERCENT)
    .backgroundColor(!this.disable ? 0xD3D3D3 : 0xFFA28F)
    .opacity(0.5)
  }
}
import { FloatingWindow } from '../utils/FloatingWindow';
import { camera } from '@kit.CameraKit';
import { image } from '@kit.ImageKit';
import { promptAction, window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { common } from '@kit.AbilityKit';
import { CommonConstants } from '../common/CommonConstants';
import { AttributeInterface } from '../model/AttributeInterface';

@Component
@Entry
export struct ToolBoxView {

  private windowClass: window.Window | undefined = undefined;


  aboutToAppear(): void {
    let windowStage: window.WindowStage = (this.getUIContext().getHostContext() as common.UIAbilityContext).windowStage;
    windowStage.getMainWindow((err: BusinessError, data) => {
      const errCode: number = err.code;
      if (errCode) {
        console.error(`Failed to obtain the main window. Cause code: ${err.code}, message: ${err.message}`);
        return;
      }
      this.windowClass = data;
      this.setOrientation(window.Orientation.USER_ROTATION_PORTRAIT);
    });
  }

  build() {
    RelativeContainer() {
      Image($r("app.media.mainPage"))
        .height(CommonConstants.FULL_PERCENT)
        .width(CommonConstants.FULL_PERCENT)
        .objectFit(ImageFit.Contain)
        .alignRules({
          center: {anchor: "__container__", align: VerticalAlign.Center},
          middle: {anchor: "__container__", align: HorizontalAlign.Center}
        })
      /**
       * 构建工具箱
       *
       * content: 工具箱内容
       * floatBall: 悬浮球样式
       * toolBoxAttribute: 工具箱属性
       */
      FloatingWindow({
        content: this.toolBox,
        floatBall: this.toolTouch
      })
        .height("250px")
        .width("250px")
    }
    .height('100%')
    .width('100%')
    .onClick(() => {
      // router.pushUrl({url: "pages/Second"})
      if (this.windowClass !== undefined) {
        console.log(`${this.windowClass.getPreferredOrientation()}`)
        if (this.windowClass.getPreferredOrientation() === window.Orientation.USER_ROTATION_PORTRAIT) {
          this.setOrientation(window.Orientation.USER_ROTATION_LANDSCAPE);
        } else if (this.windowClass.getPreferredOrientation() === window.Orientation.USER_ROTATION_LANDSCAPE) {
          this.setOrientation(window.Orientation.USER_ROTATION_PORTRAIT);
        }
      }
    })
  }

  // 横竖屏切换
  setOrientation(orientation: number) {
    console.log(`setOrientation`)
    if (this.windowClass !== undefined) {
      console.log(`setOrientation enter`)
      this.windowClass.setPreferredOrientation(orientation).then(() => {
        console.info('setWindowOrientation: ' + orientation + ' Succeeded.');
      }).catch((err: BusinessError) => {
        console.info('setWindowOrientation: ' + orientation + ' Failed. Cause: ' + JSON.stringify(err));
      });
    }
  }

  /**
   * 工具箱样式
   *
   */
  @Builder
  toolBox() {
    Flex({wrap: FlexWrap.Wrap, alignItems: ItemAlign.Center}) {
      Image($r("app.media.AI_circle_viewfinder"))
        .height("125px")
        .width("125px")
        .objectFit(ImageFit.Fill)
        .onClick(() => {
          promptAction.showToast({
            message: '点击逻辑自行实现',
            duration: 2000
          });
        })
      Blank()
        .height(CommonConstants.FULL_PERCENT)
        .width("75px")
      Image($r("app.media.AI_form"))
        .height("125px")
        .width("125px")
        .objectFit(ImageFit.Fill)
        .onClick(() => {
          promptAction.showToast({
            message: '点击逻辑自行实现',
            duration: 2000
          });
        })
      Blank()
        .height(CommonConstants.FULL_PERCENT)
        .width("75px")
      Image($r("app.media.AI_keyboard"))
        .height("125px")
        .width("125px")
        .objectFit(ImageFit.Fill)
        .onClick(() => {
          promptAction.showToast({
            message: '点击逻辑自行实现',
            duration: 2000
          });
        })
      Blank()
        .height(CommonConstants.FULL_PERCENT)
        .width("75px")
      Image($r("app.media.AI_lightbulb_max"))
        .height("125px")
        .width("125px")
        .objectFit(ImageFit.Fill)
        .onClick(() => {
          promptAction.showToast({
            message: '点击逻辑自行实现',
            duration: 2000
          });
        })
    }
    .height(CommonConstants.FULL_PERCENT)
    .width("725px")
    .opacity(0.4)
  }

  /**
   * 悬浮球样式
   * @param $$
   */
  @Builder
  toolTouch($$: AttributeInterface) {
    Button(){
      Button()
        .height(CommonConstants.EIGHTY_PERCENT)
        .width(CommonConstants.EIGHTY_PERCENT)
        .backgroundColor(!$$.disable ? Color.Gray : Color.Red)
        .opacity(0.5)
    }
    .height(CommonConstants.FULL_PERCENT)
    .width(CommonConstants.FULL_PERCENT)
    .backgroundColor(!$$.disable ? 0xD3D3D3 : 0xFFA28F)
    .opacity(0.5)
  }
}
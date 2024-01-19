@Component
export struct LaunchAppView {
  build() {
    Column({space: 40}) {
      Image($r('app.media.launch_logo'))
        .width(100)
        .height(100)
        .objectFit(ImageFit.Contain)

      Text('欢迎进入HarmonyOS的世界')
        .fontColor(Color.Black)
        .fontSize(20)
    }
    .justifyContent(FlexAlign.Center)
    .backgroundColor(Color.White)
    .width('100%')
    .height('100%')
  }
}
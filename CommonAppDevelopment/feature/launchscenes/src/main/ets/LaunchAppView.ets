@Component
export struct LaunchAppView {
  build() {
    // TODO 知识点: 展示应用启动页，logo + 简介
    Stack() {
      Column({space: 40}) {
        Image($r('app.media.launch_logo'))
          .width(100)
          .height(100)
          .objectFit(ImageFit.Contain)

        Text($r('app.string.launch_string'))
          .fontColor(Color.Black)
          .fontSize(20)
      }
      .justifyContent(FlexAlign.Center)
      .backgroundColor(Color.White)
      .width('100%')
      .height('100%')

      Text($r('app.string.launch_title'))
        .margin({top:30})
    }
    .align(Alignment.Top)
    .width('100%')
    .height('100%')
  }
}
@Component
export struct LaunchAppView {
  columnSpace: number = 40

  build() {
    // 展示应用启动页，logo + 简介
    Stack() {
      Column({ space: this.columnSpace }) {
        Image($r('app.media.launch_logo'))
          .width($r('app.integer.launch_logo_size'))
          .height($r('app.integer.launch_logo_size'))
          .objectFit(ImageFit.Contain)

        Text($r('app.string.launch_string'))
          .fontColor($r('app.color.launch_text_color'))
          .fontSize($r('app.integer.launch_logo_font_size'))
      }
      .justifyContent(FlexAlign.Center)
      .backgroundColor($r('app.color.launch_background_color'))
      .width($r('app.string.full_size'))
      .height($r('app.string.full_size'))

      Text($r('app.string.launch_title'))
        .margin({ top: $r('app.integer.launch_title_top_space') })
    }
    .align(Alignment.Top)
    .width($r('app.string.full_size'))
    .height($r('app.string.full_size'))
  }
}
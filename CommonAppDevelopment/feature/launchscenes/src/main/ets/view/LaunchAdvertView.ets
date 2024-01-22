@Component
export struct LaunchAdvertView {
  // 点击进入首页回调
  enterClicked?: () => void

  build() {
    // 此处应用根据自己需要，展现广告页，如轮播视图、视频或一张图片。
    Stack() {
      Swiper() {
        Image($r('app.media.launch_image1'))
          .width($r('app.string.full_size'))
          .height($r('app.string.full_size'))
          .objectFit(ImageFit.Fill)

        Image($r('app.media.launch_image2'))
          .width($r('app.string.full_size'))
          .height($r('app.string.full_size'))
          .objectFit(ImageFit.Fill)

        Image($r('app.media.launch_image3'))
          .width($r('app.string.full_size'))
          .height($r('app.string.full_size'))
          .objectFit(ImageFit.Fill)

        Image($r('app.media.launch_image4'))
          .width($r('app.string.full_size'))
          .height($r('app.string.full_size'))
          .objectFit(ImageFit.Fill)
      }
      .autoPlay(true)
      .loop(false)
      .indicator(true)
      .width($r('app.string.full_size'))
      .height($r('app.string.full_size'))

      Text($r('app.string.launch_advert_title'))
        .width($r('app.string.full_size'))
        .textAlign(TextAlign.Center)
        .margin({ top: $r('app.integer.launch_title_top_space') })

      Button($r('app.string.enter_main'))
        .backgroundColor($r('app.color.enter_button_background_color'))
        .margin({
          top: $r('app.integer.launch_enter_button_top_space'),
          right: $r('app.integer.launch_enter_button_right_space')
        })
        .onClick(() => {
          if (this.enterClicked) {
            this.enterClicked()
          }
        })
    }
    .align(Alignment.TopEnd)
    .width($r('app.string.full_size'))
    .height($r('app.string.full_size'))
  }
}
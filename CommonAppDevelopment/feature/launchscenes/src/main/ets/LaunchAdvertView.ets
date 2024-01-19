@Component
export struct LaunchAdvertView {
  enterClicked?: () => void
  build() {
    Stack() {
      Swiper() {
        Image($r('app.media.launch_image1'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Fill)

        Image($r('app.media.launch_image2'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Fill)

        Image($r('app.media.launch_image3'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Fill)

        Image($r('app.media.launch_image4'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Fill)
      }
      .autoPlay(true)
      .loop(false)
      .indicator(true)
      .width('100%')
      .height('100%')

      Button('进入首页')
        .backgroundColor('#888888')
        .margin({top: 50,right: 20})
        .onClick(() => {
          if (this.enterClicked) {
            this.enterClicked()
          }
        })
    }
    .align(Alignment.TopEnd)
    .width('100%')
    .height('100%')
  }
}
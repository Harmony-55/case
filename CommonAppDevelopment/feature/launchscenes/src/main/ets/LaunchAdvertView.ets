@Component
export struct LaunchAdvertView {
  // TODO 知识点: 点击进入首页回调
  enterClicked?: () => void
  build() {
    // TODO 知识点: 此处应用根据自己需要，展现广告页，如轮播视图、视频或一张图片。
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

      Text($r('app.string.launch_advert_title'))
        .width('100%')
        .textAlign(TextAlign.Center)
        .margin({top:30})

      Button($r('app.string.enter_main'))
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

// 自定义卡片对象格式
interface CASES {
  name: string,
  url: string,
  describe: string,
  img: string
}

let casesCardInfo = new LocalStorage();

@Entry(casesCardInfo)
@Component
struct Widget_DynamicCard {
  @LocalStorageProp('detail') detail: CASES[] = []; // 卡片对象集合
  private swiperController: SwiperController = new SwiperController();

  aboutToAppear(): void {
    // 执行一次更新，发送数据请求获取案例数据
    postCardAction(this, {
      action: $r('app.string.widget_action_type_message'),
      params: {
        method: $r('app.string.widget_message_content'),
      }
    })
  }

  build() {
    Column() {
      if (this.detail.length) {
        Swiper(this.swiperController){
          ForEach(this.detail, (item: CASES) => {
            Column(){
              Text(item.name)
                .fontSize($r('app.integer.widget_name_fontsize'))
                .fontColor(Color.White)
                .fontWeight(FontWeight.Medium)
              Text(item.describe)
                .fontSize($r('app.integer.widget_describe_fontsize'))
                .fontColor(Color.White)
                .fontWeight(FontWeight.Medium)
                .margin({left: $r('app.integer.widget_display_margin'), right: $r('app.integer.widget_display_margin')})
              Image($r(`app.media.${item.img}`))
                .width($r('app.string.widget_display_part_width_percent'))
            }
            .justifyContent(FlexAlign.SpaceAround)
            .width($r('app.string.widget_display_full_width_percent'))
            .height($r('app.string.widget_display_full_height_percent'))
            .onClick(() => {
              postCardAction(this, {
                action: $r('app.string.widget_action_type_router'),
                abilityName: $r('app.string.widget_ui_ability_name'),
                params: { targetPage: item.url }
              });
            })
          })
        }
      }
    }
    .backgroundImage($r('app.media.background'))
    .backgroundBlurStyle(BlurStyle.Thin)
    .backgroundImageSize({width: $r('app.string.widget_display_full_width_percent'), height: $r('app.string.widget_display_full_height_percent')})
    .width($r('app.string.widget_display_full_width_percent'))
    .height($r('app.string.widget_display_full_height_percent'))
  }
}
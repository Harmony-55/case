import { router } from '@kit.ArkUI'
import { AppRouter, DynamicsRouter } from '@ohos/dynamicsrouter/Index'

@AppRouter({ name: "highlyloadedcomponentrender/MainPage" })
@Component
export struct MainPage {
  build() {
    Column({space:30}) {

      Button('组件复用')
        .width('90%')
        .backgroundColor(Color.Blue)
        .fontColor(Color.White)
        .onClick(()=>{
          DynamicsRouter.pushUri('highlyloadedcomponentrender/ReusePage');
        })

      Button('组件复用+frame 5 个')
        .width('90%')
        .backgroundColor(Color.Blue)
        .fontColor(Color.White)
        .onClick(()=>{
          DynamicsRouter.pushUri('highlyloadedcomponentrender/ReuseFramePage');
        })

    }
    .alignItems(HorizontalAlign.Center)
    .padding({
      top: 20
    })
  }
}
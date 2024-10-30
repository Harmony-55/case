import { AppRouter } from "@ohos/dynamicsrouter";
import { BottomDrawerSlideCaseComponent } from "./view/BottomDrawerSlideCase";

@AppRouter({ name: "bottomdrawerslidecase/BottomDrawerSlideCase" })
@Component
export struct BottomDrawerSlideCase {
  build() {
    BottomDrawerSlideCaseComponent()
  }
}
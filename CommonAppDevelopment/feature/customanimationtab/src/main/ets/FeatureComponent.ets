import { AppRouter } from "@ohos/dynamicsrouter";
import { CustomAnimationTabViewComponent } from "./view/CustomAnimationTabView";

@AppRouter({ name: "customanimationtab/CustomAnimationTabView" })
@Component
export struct CustomAnimationTabView {
  build() {
    CustomAnimationTabViewComponent()
  }
}
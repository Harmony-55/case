import { AppRouter } from "@ohos/dynamicsrouter";
import { SecondFloorLoadAnimationComponent } from "./view/SecondFloorLoadAnimation";

@AppRouter({ name: "secondfloorloadanimation/SecondFloorLoadAnimation" })
@Component
export struct SecondFloorLoadAnimation {
  build() {
    SecondFloorLoadAnimationComponent()
  }
}
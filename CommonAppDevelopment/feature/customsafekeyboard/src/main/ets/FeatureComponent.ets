import { AppRouter } from "@ohos/dynamicsrouter";
import { CustomSafeKeyboardViewComponent } from "./view/CustomSafeKeyboardView";

@AppRouter({ name: "customsafekeyboard/CustomSafeKeyboardView" })
@Component
export struct CustomSafeKeyboardView {
  build() {
    CustomSafeKeyboardViewComponent()
  }
}
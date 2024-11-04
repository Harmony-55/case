import { AppRouter } from "@ohos/dynamicsrouter";
import { FitForDarkModeComponent } from "./view/FitForDarkMode";

@AppRouter({ name: "fitfordarkmode/FitForDarkMode" })
@Preview
@Component
export struct FitForDarkMode {
  build() {
    FitForDarkModeComponent()
  }
}
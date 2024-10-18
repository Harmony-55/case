import { AppRouter } from "@ohos/dynamicsrouter";
import { StyledTextMainPageComponent } from "./pages/StyledText";

@AppRouter({ name: "styledtext/StyledTextMainPage" })
@Component
export struct StyledTextMainPage {
  build() {
    StyledTextMainPageComponent()
  }
}
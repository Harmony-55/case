import { AppRouter } from "@ohos/dynamicsrouter";
import { MainPageComponent } from "./components/mainpage/MainPage";

@AppRouter({ name: "effectKit/MainPage" })
@Component
export struct MainPage {
  build() {
    MainPageComponent()
  }
}
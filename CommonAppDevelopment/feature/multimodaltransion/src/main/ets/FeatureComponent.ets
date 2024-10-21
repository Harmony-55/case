import { AppRouter } from "@ohos/dynamicsrouter";
import { HalfModalWindowComponent } from "./view/HalfModalWindow";

@AppRouter({ name: "multimodaltransion/HalfModalWindow" })
@Component
export struct HalfModalWindow {
  build() {
    HalfModalWindowComponent()
  }
}
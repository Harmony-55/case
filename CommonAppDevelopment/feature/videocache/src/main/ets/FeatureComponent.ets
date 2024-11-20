import { AppRouter } from "@ohos/dynamicsrouter";
import { VideoCacheViewComponent } from "./view/VideoCacheView";

@AppRouter({ name: "videocache/VideoCacheView" })
@Component
export struct VideoCacheView {
  build() {
    VideoCacheViewComponent()
  }
}
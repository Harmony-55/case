import { AppRouter } from "@ohos/dynamicsrouter";
import { ImageViewComponent } from "./view/ImageView";

@AppRouter({ name: "imageenableanalyzer/ImageView" })
@Component
export struct ImageView {
  build() {
    ImageViewComponent()
  }
}
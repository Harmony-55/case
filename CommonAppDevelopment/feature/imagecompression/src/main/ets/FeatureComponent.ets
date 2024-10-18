import { AppRouter } from "@ohos/dynamicsrouter";
import { ImageCompressionComponent } from "./view/ImageCompression";

@AppRouter({ name: "imagecompression/ImageCompression" })
@Component
export struct ImageCompression {
  build() {
    ImageCompressionComponent()
  }
}
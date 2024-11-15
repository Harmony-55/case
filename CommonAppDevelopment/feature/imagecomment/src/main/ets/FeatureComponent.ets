import { AppRouter } from "@ohos/dynamicsrouter";
import { ImageCommentViewComponent } from "./components/view/ImageCommentView";

@AppRouter({ name: "imagecomment/ImageCommentView" })
@Component
export struct ImageCommentView {
  build() {
    ImageCommentViewComponent()
  }
}
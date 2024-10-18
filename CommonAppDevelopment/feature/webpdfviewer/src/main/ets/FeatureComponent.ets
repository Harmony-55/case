import { AppRouter } from "@ohos/dynamicsrouter";
import { WebPDFViewerComponent } from "./view/WebPDFViewer";

@AppRouter({ name: "webpdfviewer/WebPDFViewer" })
@Component
export struct WebPDFViewer {
  build() {
    WebPDFViewerComponent()
  }
}
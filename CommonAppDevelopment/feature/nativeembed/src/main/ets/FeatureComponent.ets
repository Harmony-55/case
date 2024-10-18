import { AppRouter } from "@ohos/dynamicsrouter";
import { WebViewDemoComponent } from "./view/NativeEmbedView";

@AppRouter({ name: "nativeembed/WebViewDemo" })
@Component
export struct WebViewDemo {
  build() {
    WebViewDemoComponent()
  }
}
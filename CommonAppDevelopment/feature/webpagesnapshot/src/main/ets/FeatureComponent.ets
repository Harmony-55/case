import { AppRouter } from "@ohos/dynamicsrouter";
import { WebPageSnapshotComponent } from "./components/mainpage/MainPage";

@AppRouter({ name: "webpagesnapshot/WebPageSnapshot" })
@Component
export struct WebPageSnapshot {
  build() {
    WebPageSnapshotComponent()
  }
}
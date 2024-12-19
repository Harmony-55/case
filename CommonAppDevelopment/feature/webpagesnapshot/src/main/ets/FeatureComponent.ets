import { AppRouter } from "routermodule";
import { WebPageSnapshotComponent } from "./components/mainpage/MainPage";

@AppRouter({ name: "webpagesnapshot/WebPageSnapshot" })
@Component
export struct WebPageSnapshot {
  build() {
    WebPageSnapshotComponent()
  }
}
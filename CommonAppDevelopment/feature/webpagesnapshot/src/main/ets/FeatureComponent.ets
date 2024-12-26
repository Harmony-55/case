import { AppRouter, DynamicsRouter } from "@ohos/dynamicsrouter";
import { WebPageSnapshotComponent } from "./components/mainpage/MainPage";

@AppRouter({ name: "webpagesnapshot/WebPageSnapshot" })
@Component
export struct WebPageSnapshot {
  // 路由返回
  popRouter() {
    DynamicsRouter.popAppRouter();
  }

  build() {
    WebPageSnapshotComponent({ popRouter: this.popRouter })
  }
}
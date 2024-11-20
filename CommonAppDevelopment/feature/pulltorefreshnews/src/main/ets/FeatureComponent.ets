import { AppRouter } from "@ohos/dynamicsrouter";
import { PullToRefreshNewsComponent } from "./pages/PullToRefreshNews";

@AppRouter({ name: "pulltorefreshnews/PullToRefreshNews" })
@Component
export struct PullToRefreshNews {
  build() {
    PullToRefreshNewsComponent()
  }
}
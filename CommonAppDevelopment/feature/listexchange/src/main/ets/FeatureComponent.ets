import { AppRouter } from "@ohos/dynamicsrouter";
import { ListExchangeViewComponent } from "./view/ListExchangeView";

@AppRouter({ name: "listexchange/ListExchangeView" })
@Component
export struct ListExchangeView {
  build() {
    ListExchangeViewComponent()
  }
}
import { AppRouter } from "@ohos/dynamicsrouter";
import { AddressExchangeViewComponent } from "./view/AddressExchangeView";

@AppRouter({ name: "addressexchange/AddressExchangeView" })
@Component
export struct AddressExchangeView {
  build() {
    AddressExchangeViewComponent()
  }
}
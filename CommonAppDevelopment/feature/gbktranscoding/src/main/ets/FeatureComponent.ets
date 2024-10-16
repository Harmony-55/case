import { AppRouter } from "@ohos/dynamicsrouter";
import { FriendsBookComponent } from "./pages/FriendsBook";

@AppRouter({ name: "gbktranscoding/FriendsBook" })
@Component
export struct FriendsBook {
  build() {
    FriendsBookComponent()
  }
}
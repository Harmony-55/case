import { AppRouter } from "@ohos/dynamicsrouter";
import { VerifyCodeViewComponent } from "./view/VerifyCodeView";

@AppRouter({ name: "verifycode/VerifyCodeView" })
@Component
export struct VerifyCodeView {
  build() {
    VerifyCodeViewComponent()
  }
}
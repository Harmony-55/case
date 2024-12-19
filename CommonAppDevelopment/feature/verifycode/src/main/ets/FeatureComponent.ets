import { AppRouter } from "routermodule";
import { VerifyCodeViewComponent } from "./view/VerifyCodeView";

@AppRouter({ name: "verifycode/VerifyCodeView" })
@Component
export struct VerifyCodeView {
  build() {
    VerifyCodeViewComponent()
  }
}
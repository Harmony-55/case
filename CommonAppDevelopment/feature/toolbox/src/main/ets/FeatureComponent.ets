import { AppRouter } from "@ohos/dynamicsrouter";
import { CommonConstants } from "./common/CommonConstants";
import { ToolBoxView } from "./pages/ToolBoxView";

@AppRouter({ name: "toolbox/ToolBoxComponent" })
@Component
export struct ToolBoxComponent {

  build() {
    ToolBoxView()
      .height(CommonConstants.FULL_PERCENT)
      .width(CommonConstants.FULL_PERCENT)
  }
}
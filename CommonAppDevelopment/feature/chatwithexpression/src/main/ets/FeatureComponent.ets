import { AppRouter } from "@ohos/dynamicsrouter";
import { ChatWithExpressionComponent } from "./view/ChatWithExpression";

@AppRouter({ name: "chatwithexpression/ChatWithExpression" })
@Component
export struct ChatWithExpression {
  build() {
    ChatWithExpressionComponent()
  }
}
import { AppRouter, DynamicsRouter } from "routermodule";
import { openShare } from "./components/ShareButton";

@AppRouter({ name: "sharebutton/MockSharePage" })
@Component
export struct MockSharePage {
  aboutToAppear(): void {
    openShare(getContext(), "https://appgallery.huawei.com/app/detail?id=com.north.cases", () => {
      // 关闭弹窗后回调，退出案例
      DynamicsRouter.popAppRouter();
    });
  }

  build() {
  }
}
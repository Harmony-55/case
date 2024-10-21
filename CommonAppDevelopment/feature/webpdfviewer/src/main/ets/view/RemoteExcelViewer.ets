import { webview } from "@kit.ArkWeb";
import { promptAction } from "@kit.ArkUI";

const START_VALUE: number = 0; // 指定当前进度值，初始化开始位置为0
const TOTAL_VALUE: number = 100; // 指定进度总长，进度条总长度为100

@Component
export struct RemoteExcelViewer {
  @State remoteProgressValue: number = 0; // 设置加载网络进度，进度条初始值为0
  @State isHiddenRemoteProgress: Boolean = true; // 记录加载网络进度条显隐，进入页面默认加载
  controller: webview.WebviewController = new webview.WebviewController();

  build() {
    Column() {
      Stack() {
        if (this.isHiddenRemoteProgress) {
          Progress({ value: START_VALUE, total: TOTAL_VALUE, type: ProgressType.Linear })
            .width($r("app.string.web_pdf_viewer_progress_width"))
            .height($r("app.integer.web_pdf_viewer_progress_height"))
            .value(this.remoteProgressValue)
            .color(Color.Green)
        }
      }

      // TODO: 知识点：加载网络PDF文件，可以直接访问网络地址的方式。
      Web({
        src: $rawfile(`web_excel.html`),
        controller: this.controller
      })
        .onProgressChange((event) => {
          if (event) {
            this.remoteProgressValue = event.newProgress;
            if (this.remoteProgressValue >= TOTAL_VALUE) {
              this.isHiddenRemoteProgress = false;
            }
          }
        })
        .domStorageAccess(true) // 设置是否开启文档对象模型存储接口（DOM Storage API）权限，默认未开启。
        .onErrorReceive((event) => {
          if (event) {
            promptAction.showToast({ message: event.error.getErrorInfo() });
          }
        })
    }
  }

}
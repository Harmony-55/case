import { webview } from '@kit.ArkWeb';

const START_VALUE: number = 0; // 指定当前进度值，初始化开始位置为0
const TOTAL_VALUE: number = 100; // 指定进度总长，进度条总长度为100

@Component
export struct LocalExcelViewer {
  @State localProgressValue: number = 0; // 设置加载本地进度，进度条初始值为0
  @State isHiddenLocalProgress: Boolean = true; // 记录加载本地进度条显隐，进入页面默认加载
  controller: webview.WebviewController = new webview.WebviewController();

  build() {
    Column() {
      Stack() {
        if (this.isHiddenLocalProgress) {
          Progress({ value: START_VALUE, total: TOTAL_VALUE, type: ProgressType.Linear })
            .width($r("app.string.web_pdf_viewer_progress_width"))
            .height($r("app.integer.web_pdf_viewer_progress_height"))
            .value(this.localProgressValue)
            .color(Color.Green)
        }
      }

      // TODO：需求：实现本地excel文件在web端的预览效果。
      // TODO: 知识点：通过sheetjs插件来帮助实现渲染效果。
      Web({
        src: $rawfile(`web_local_excel/web_local_excel.html`),
        controller: this.controller
      })
        .onProgressChange((event) => {
          if (event) {
            this.localProgressValue = event.newProgress;
            if (this.localProgressValue >= TOTAL_VALUE) {
              this.isHiddenLocalProgress = false;
            }
          }
        })
        .domStorageAccess(true) // 设置是否开启文档对象模型存储接口（DOM Storage API）权限，默认未开启。
    }
  }

}
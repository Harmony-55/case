import { webview } from '@kit.ArkWeb';

const START_VALUE: number = 0; // 指定当前进度值，初始化开始位置为0
const TOTAL_VALUE: number = 100; // 指定进度总长，进度条总长度为100

@Component
export struct LocalDocxViewer {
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

      // TODO: 依赖docx-preview插件 实现对本地文件的预览
      Web({
        src: $rawfile(`web_local_docx/web_local_docx.html`),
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
/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
import web_webview from '@ohos.web.webview';
import ConfigurationConstant from '@ohos.app.ability.ConfigurationConstant';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { display, promptAction } from '@kit.ArkUI';
import { connection } from '@kit.NetworkKit';
import { AvoidRepeatClick } from '../common/AvoidRepeatClick';

const logTag: string = 'ProtocolWebView';
const domainId: number = 0x0000;

@Component
export struct ProtocolWebView {
  storage: LocalStorage = LocalStorage.getShared();
  @State progress: number = 0;
  @State webViewWidth: string = this.getWebviewWidth();
  private controller: web_webview.WebviewController = new web_webview.WebviewController();
  private url: string = '';
  @StorageProp('colorMode') @Watch('onColorModeModify') colorMode?: number = ColorMode.LIGHT;
  private isFromDialog: boolean = false;
  @Consume('pageInfos') pageInfos?: NavPathStack;
  params?: Record<string, Object>;

  aboutToAppear(): void {
    hilog.info(domainId, logTag, 'ProtocolWebView aboutToAppear');
    // 获取传递过来的参数对象
    if (this.params !== undefined && this.params !== null) {
      this.isFromDialog = (this.params['isFromDialog'] ?? false) as boolean;
      this.url = (this.params['protocolUrl'] ?? '') as string;
    }
    hilog.info(domainId, logTag, `webView aboutToAppear isFromDialog: ${this.isFromDialog}`);
  }

  backPress(): void {
    const params: Record<string, Object> = {
      'isFromWeb': this.isFromDialog
    };
    hilog.info(domainId, logTag, `webView backPress isFromDialog: ${this.isFromDialog}`);
    if (this.isFromDialog) {
      this.pageInfos?.popToName('QuickLoginPage', params, true);
    }
  }

  // Toast提示
  showToast(resource: Resource) {
    try {
      promptAction.showToast({
        message: resource,
        duration: 2000
      });
    } catch (error) {
      const message = error.message as string;
      const code = error.code as string;
      hilog.error(domainId, logTag, `Failed to showToast, errCode is ${code}, errMessage is ${message}`);
    }
  }

  getWebviewWidth() {
    const WEB_PAGE_MARGIN = 32;
    const UI_PAGE_MARGIN = 16;
    const displayWidth: number = px2vp(display.getDefaultDisplaySync().width);
    return ((displayWidth + (WEB_PAGE_MARGIN - UI_PAGE_MARGIN) * 2) * 100 / displayWidth).toFixed(2) + '%';
  }

  onColorModeModify() {
    if (this.colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT) {
      this.controller.loadUrl(this.url);
    } else {
      this.controller.loadUrl(this.url + '&bgmode=black');
    }
  }

  // 判断是否为内部网页链接，手势返回到上一个URL
  onCheckOtherWeb(): boolean {
    if (this.controller) {
      const url = this.controller.getUrl();
      if (url !== this.url) {
        this.controller.backward();
        return true;
      }
    }
    return false;
  }

  build() {
    NavDestination() {
      Column() {
        Button({ type: ButtonType.Normal }) {
          Image($r('app.media.hwid_next_ic_appback'))
            .backgroundColor(Color.Transparent)
            .borderRadius(20)
            .width(40)
            .height(40)
            .draggable(false)
            .autoResize(false)
            .focusable(true)
            .fillColor($r('sys.color.ohos_id_color_titlebar_icon'))
            .matchTextDirection(true)
        }
        .alignSelf(ItemAlign.Start)
        .backgroundColor($r('sys.color.ohos_id_color_button_normal'))
        .borderRadius(20)
        .width(40)
        .height(40)
        .margin({
          top: 36,
          bottom: $r('sys.float.ohos_id_elements_margin_horizontal_m'),
          left: 16
        })
        .onClick(() => {
          AvoidRepeatClick.avoidRepeatClick(() => {
            if (this.isFromDialog) {
              this.backPress();
            } else {
              if (this.pageInfos && this.pageInfos.size() > 1) {
                this.pageInfos.pop();
              }
            }
          });
        })

        Progress({ value: this.progress, type: ProgressType.Linear })
          .width('100%')
          .visibility(this.progress <= 99 ? Visibility.Visible : Visibility.None)
        Web({ src: this.url, controller: this.controller })
          .javaScriptAccess(true)
          .geolocationAccess(false)
          .fileAccess(false)
          .width(this.webViewWidth)
          .margin({
            bottom: 60
          })
          .darkMode(WebDarkMode.Auto)
          .forceDarkAccess(this.colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT ? false : true)
          .backgroundColor(Color.Transparent)
          .onProgressChange((event) => {
            hilog.info(domainId, logTag,
              'onProgressChange: ', (event !== undefined ? event.newProgress : -1));
            this.progress = event !== undefined ? event.newProgress : 0;
          })
          .onAppear(() => {
            try {
              const checkNetConn = connection.hasDefaultNetSync();
              hilog.info(domainId, logTag, `network status: ${checkNetConn}`);
              if (!checkNetConn) {
                this.showToast($r('app.string.service_error'));
                return;
              }
            } catch (error) {
              const message = error.message as string;
              const code = error.code as string;
              hilog.error(domainId, logTag, `Failed to hasDefaultNetSync, errCode is ${code}, errMessage is ${message}`);
            }
            try {
              this.controller.loadUrl(this.url);
            } catch (error) {
              hilog.error(domainId, logTag,
                `Failed to load ProtocolWebView. errCode is ${error.code}, errMessage is ${error.message}`);
            }
          })
      }
      .width('100%')
      .height('100%')
      .padding({ bottom: 60 })
      .onSizeChange(() => {
        this.webViewWidth = this.getWebviewWidth();
      })
    }.hideTitleBar(true)
    .onBackPressed(() => {
      if (this.onCheckOtherWeb()) {
        return true;
      }
      this.backPress();
      // 弹窗跳转的情况直接返回登录页，不触发手势返回
      return this.isFromDialog;
    })
  }
}
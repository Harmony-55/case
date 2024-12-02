import { common } from "@kit.AbilityKit";
import { webview } from "@kit.ArkWeb";

const PRIVACY_AGREEMENT =
  'https://agreement-drcn.hispace.dbankcloud.cn/index.html?lang=zh&agreementId=1543545320858760832';
const USER_AGREEMENT = 'http://113.44.157.14/user-agreement/';

/**
 * 用户隐私弹窗
 */
@CustomDialog
export struct PrivacyAgreementDialog {
  @StorageLink('isConfirmPrivacyAgreement') isConfirmPrivacyAgreement: boolean = false; // 是否同意隐私弹窗
  @State isSheetShow: boolean = false;
  @State agreementSrc: string = '';
  webDialogController: CustomDialogController = new CustomDialogController({
    builder: PrivacyAgreementWeb({ uri: this.agreementSrc }),
    height: '100%',
    width: '100%'
  });
  dialogController?: CustomDialogController;

  build() {
    Column() {
      Text($r('app.string.privacy_agreement_dialog_title'))
        .fontWeight(FontWeight.Medium)
        .fontSize($r('app.integer.privacy_agreement_dialog_title_font_size'))
        .margin({ top: $r('app.integer.privacy_agreement_dialog_title_font_margin') })
      Column() {
        Text($r('app.string.privacy_agreement_dialog_content0'))
          .fontSize($r('app.integer.privacy_agreement_dialog_content_font_size'))
        Text() {
          Span($r('app.string.privacy_agreement_dialog_content1'))
            .fontSize($r('app.integer.privacy_agreement_dialog_content_font_size'))
          Span($r('app.string.privacy_agreement_dialog_content2'))
            .onClick(() => {
              //点击用户协议打开弹窗展示用户协议
              this.agreementSrc = USER_AGREEMENT;
              this.webDialogController.open();
            })
            .fontColor(Color.Blue)
            .fontSize($r('app.integer.privacy_agreement_dialog_content_font_size'))
          Span($r('app.string.privacy_agreement_dialog_content3'))
            .fontSize($r('app.integer.privacy_agreement_dialog_content_font_size'))
          Span($r('app.string.privacy_agreement_dialog_content4'))
            .onClick(() => {
              //点击隐私协议打开弹窗展示隐私协议
              this.agreementSrc = PRIVACY_AGREEMENT;
              this.webDialogController.open();
            })
            .fontColor(Color.Blue)
            .fontSize($r('app.integer.privacy_agreement_dialog_content_font_size'))
          Span($r('app.string.privacy_agreement_dialog_content5'))
            .fontSize($r('app.integer.privacy_agreement_dialog_content_font_size'))
        }
        .lineHeight($r('app.integer.privacy_agreement_dialog_content_text_line_height'))
        .textAlign(TextAlign.JUSTIFY)
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ top: $r('app.integer.privacy_agreement_dialog_content_column_margin') })
      .opacity(0.8)

      Column() {
        Button($r('app.string.privacy_agreement_dialog_confirm'))
          .width($r('app.integer.privacy_agreement_dialog_confirm_button_width'))
          .backgroundColor(Color.Blue)
          .fontColor(Color.White)
          .id('btn_privacy_agreement')
          .onClick(() => {
            this.isConfirmPrivacyAgreement = true;
            this.dialogController?.close();
          })
        Text($r('app.string.privacy_agreement_dialog_refuse'))
          .opacity(0.7)
          .margin({ top: $r('app.integer.privacy_agreement_dialog_content_column_margin') })
          .onClick(() => {
            this.isConfirmPrivacyAgreement = false;
            let context = getContext() as common.UIAbilityContext;
            context.terminateSelf();
          })
      }
      .margin({ top: $r('app.integer.privacy_agreement_dialog_button_margin') })
    }
    .padding({
      left: $r('app.integer.privacy_agreement_dialog_button_padding'),
      right: $r('app.integer.privacy_agreement_dialog_button_padding')
    })
    .width('100%')
    .height('100%')
  }
}

@CustomDialog
struct PrivacyAgreementWeb {
  @Link uri: string
  webDialogController?: CustomDialogController;
  webController: webview.WebviewController = new webview.WebviewController();

  build() {
    Column() {
      Column() {
        Image($r('app.media.ic_public_cancel'))
          .width($r('app.integer.privacy_agreement_dialog_button_padding'))
          .height($r('app.integer.privacy_agreement_dialog_button_padding'))
      }
      .onClick(() => {
        this.webDialogController?.close();
      })
      .alignItems(HorizontalAlign.End)
      .width('100%')

      Web({ src: this.uri, controller: this.webController })
        .verticalScrollBarAccess(false)
        .width('100%')
    }
    .backgroundColor(Color.White)
    .padding($r('app.integer.privacy_agreement_dialog_title_font_margin'))
    .width('100%')
    .height('100%')
  }
}
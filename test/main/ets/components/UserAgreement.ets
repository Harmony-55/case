/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
import { hilog } from '@kit.PerformanceAnalysisKit';
import { loginComponentManager } from '@kit.AccountKit';
import { common } from '@kit.AbilityKit';
import { connection } from '@kit.NetworkKit';
import { promptAction } from '@kit.ArkUI';

const logTag: string = 'UserAgreement';
const domainId: number = 0x0000;

@Component
export struct UserAgreement {
  onChange?: (value: boolean) => void;
  privacyText: loginComponentManager.PrivacyText[] = []
  @Prop enableStatus: boolean; // 是否启用
  @Link isSelected: boolean; // 是否勾选协议
  @Consume('pageInfos') pageInfos?: NavPathStack;

  // 跳转华为账号用户认证协议页
  jumpToPrivacyWebView(item: loginComponentManager.PrivacyText) {
    hilog.info(domainId, logTag, 'Click protocol url');
    const hasNet: boolean = connection.hasDefaultNetSync();
    if (!hasNet) {
      const hint: string = getContext().resourceManager.getStringSync($r('app.string.hwid_no_internet_connect'));
      promptAction.showToast({
        message: hint,
        duration: 2000,
      });
      return;
    }
    if (item.tag !== undefined && item.tag !== '') {
      // 获取系统多语言环境信息
      const systemLanguage: string = (getContext() as common.UIAbilityContext).config.language ?? '';
      hilog.info(domainId, logTag, `systemLanguage is ${systemLanguage}`);
      const params: Record<string, Object> = {
        'isFromDialog': false,
        'protocolUrl': item.tag + systemLanguage
      };
      // 拼接链接参数
      this.pageInfos?.pushPathByName('ProtocolWebView', params, true);
    }
  }

  build() {
    // 协议
    Flex({
      justifyContent: FlexAlign.Center,
      alignItems: ItemAlign.Start
    }) {
      Row() {
        Checkbox({ name: 'privacyCheckbox', group: 'privacyCheckboxGroup' })
          .width(24)
          .height(24)
          .focusable(true)
          .focusOnTouch(true)
          .selectedColor(this.enableStatus ? 'rgba(206,14,45,1)' : 'rgba(206,14,45,0.6)')
          .select(this.isSelected)
          .enabled(this.enableStatus)
          .margin({ top: 0 })
          .onChange((value: boolean) => {
            this.isSelected = value;
            if(this.onChange !== undefined) {
              this.onChange(value);
            }
          })
      }.padding({
        right: 12
      })

      Row() {
        Text() {
          if (this.privacyText && this.privacyText.length > 0) {
            ForEach(this.privacyText, (item: loginComponentManager.PrivacyText) => {
              if (item?.type === loginComponentManager.TextType.PLAIN_TEXT && item?.text) {
                Span(item?.text)
                  .fontColor($r('sys.color.ohos_id_color_text_secondary'))
                  .fontFamily($r('sys.string.ohos_id_text_font_family_regular'))
                  .fontWeight(FontWeight.Regular)
                  .opacity(this.enableStatus ? 1 : 0.6)
                  .fontSize($r('sys.float.ohos_id_text_size_body3'))
              } else if (item?.type === loginComponentManager.TextType.RICH_TEXT && item?.text) {
                Span(item?.text)
                  .fontColor(this.enableStatus ? $r('sys.color.ohos_id_color_text_primary') :
                  $r('sys.color.ohos_id_color_text_secondary'))
                  .opacity(this.enableStatus ? 1 : 0.6)
                  .fontFamily($r('sys.string.ohos_id_text_font_family_medium'))
                  .fontWeight(FontWeight.Medium)
                  .fontSize($r('sys.float.ohos_id_text_size_body3'))
                  .focusable(true)
                  .focusOnTouch(true)
                  .enabled(this.enableStatus)
                  .onClick(() => {
                    hilog.info(domainId, logTag, 'protocol url click');
                    if (this.enableStatus) {
                      try {
                        this.jumpToPrivacyWebView(item);
                      } catch (error) {
                        const code: number = error.code;
                        const message: string = error.message;
                        hilog.error(domainId, logTag,
                          `Failed to jump privacy webview , errCode: ${code}, errMessage: ${message}`);
                      }
                    }
                  })
              }
            })
          }
        }
        .opacity(this.enableStatus ? 1 : 0.6)
      }
      .constraintSize({ minHeight: 24 })
    }
  }
}
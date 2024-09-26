/*
 * Copyright (c) 2024 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import { Permissions } from '@kit.AbilityKit';
import { interactiveLiveness } from '@kit.VisionKit';
import { startFacialRecognition } from '../components/StartFacialFecognition'
import { image } from '@kit.ImageKit';
import { arrayBufferToBase64, encryptMessagePromise } from '../components/Encode';
import { BusinessError } from '@ohos.base';
import { promptAction } from '@kit.ArkUI';
import cryptoFramework from '@ohos.security.cryptoFramework'
import { util } from '@kit.ArkTS';
import { AppRouter } from '@ohos/dynamicsrouter';

/**
 * 实现步骤
 * 活体检测：
 * 1.调用视觉服务API（VisionKit）的interactiveLiveness.startLivenessDetection实现活体检测功能
 * 2.调用视觉服务API（VisionKit）的interactiveLiveness.getInteractiveLivenessResult获取活体检测结果和图片数据
 * 加解密：
 * 1.活体检测获取到的图片数据通过image的packing接口压缩获取到图片的arraybuffer或者输入的string文字
 * 2.通过cipher实例对数据进行AES对称加解密返回Uint8Array类型的数据
 */

@AppRouter({ name: 'livedetectionandencryptiond / liveDetectionAndEncryptionPage' })
@Component
export struct liveDetectionAndEncryptionPage {
  @State imageData: PixelMap | undefined = undefined; // 活体检测返回图片数据
  @State identifyType: string[] = ['动作活体检测', '静默活体检测'];
  @State identifyTypeIndex: number | number[] = 0;
  @State actionNumber: string[] = ['1', '2', '3', '4'];
  @State identifyIsShow: boolean = false;
  @State identifyTypeValue: string | string [] = '';
  @State actionNumberValue: string | string [] = '1';
  @State isSilentMode: string = "INTERACTIVE_MODE"; // 活体检测模式默认值
  @State routeMode: string = "back"; // 活体检测完成后返回模式
  @State encryptionText: string = ''; // 文字加密内容
  @State encryptionResult: string = ''; // 加密结果
  @State decryptionResult: string = ''; // 文字解密结果
  @State imageDecryptionResult: PixelMap | undefined = undefined; // 图片解密结果
  @State isShowTextResult: boolean = true; // 控制页面只显示图片或者文字解密结果中的一种
  private array: Array<Permissions> = ["ohos.permission.CAMERA"]; // 相机权限

  // 每次页面显示查询活体检测结果，未进行活体检测imageData值为undefined不处理
  aboutToAppear() {
    startFacialRecognition.getDetectionResultInfo().then((data: interactiveLiveness.InteractiveLivenessResult) => {
      this.imageData = data.mPixelMap
    })
  }

  // 活体检测模式与动作数量选择半模态弹窗
  @Builder
  identifyPatterns() {
    Column({ space: 20 }) {
      Row() {
        TextPicker({ range: this.identifyType })
          .onChange((value, index) => {
            this.identifyTypeIndex = index;
            this.identifyTypeValue = value;
          })
        TextPicker({ range: this.actionNumber })
          .onChange((value) => {
            this.actionNumberValue = value;
          })
      }
      .padding({ top: $r('app.integer.identify_patterns_padding') })

      Button($r('app.string.facial_recognition_confirm'))
        .width($r('app.integer.facial_recognition_confirm_width'))
        .height($r('app.integer.facial_recognition_confirm_height'))
        .onClick(() => {
          this.identifyIsShow = false
          if (this.identifyTypeIndex === 0) {
            this.isSilentMode = 'INTERACTIVE_MODE';
          } else {
            this.isSilentMode = 'SILENT_MODE';
          }
          // 活体检测启动参数
          let routerOptions: interactiveLiveness.InteractiveLivenessConfig = {
            isSilentMode: this.isSilentMode as interactiveLiveness.DetectionMode,
            routeMode: this.routeMode as interactiveLiveness.RouteRedirectionMode,
            actionsNum: parseFloat(this.actionNumberValue.toString())
          };
          startFacialRecognition.privateStartDetection(routerOptions, this.array);
        })
    }
  }

  build() {
    Column() {
      Tabs() {
        TabContent() {
          Column() {
            Image(this.imageData === undefined ? $r('app.media.ic_user_portrait') : this.imageData)
              .width($r('app.integer.facial_recognition_confirm_width'))
              .height($r('app.integer.facial_recognition_confirm_width'))
            Button($r('app.string.facial_recognition_check_start'))
              .width($r('app.integer.facial_recognition_confirm_width'))
              .height($r('app.integer.facial_recognition_confirm_height'))
              .margin({ top: $r('app.integer.column_row_space_margin_padding') })
              .bindSheet(this.identifyIsShow, this.identifyPatterns(), {
                height: $r('app.integer.facial_recognition_confirm_bind_sheet_height'),
                onDisappear: () => {
                  this.identifyIsShow = false;
                }
              })
              .onClick(() => {
                this.identifyIsShow = true;
              })
          }
        }
        .tabBar($r('app.string.facial_recognition_tab_bar_title'))

        TabContent() {
          Column({ space: 20 }) {
            Column() {
              Text('加密结果：' + this.encryptionResult)
                .width('100%')
                .visibility(this.encryptionResult === '' ? Visibility.None : Visibility.Visible)
                .fontSize($r('app.integer.facial_recognition_result_font_size'))
                .maxLines(5)
              if (this.isShowTextResult) {
                Text('文字解密结果：' + this.decryptionResult)
                  .width('100%')
                  .visibility(this.decryptionResult === '' ? Visibility.None : Visibility.Visible)
                  .fontSize($r('app.integer.facial_recognition_result_font_size'))
                  .maxLines(5)
              } else {
                Column() {
                  Text($r('app.string.decryption_result_image'))
                    .width('100%')
                    .fontSize($r('app.integer.facial_recognition_result_font_size'))
                    .maxLines(5)
                  Image(this.imageDecryptionResult)
                    .width($r('app.integer.facial_recognition_confirm_width'))
                    .height($r('app.integer.facial_recognition_confirm_width'))
                }
                .visibility(this.imageDecryptionResult === undefined ? Visibility.None : Visibility.Visible)
              }
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')

            // 手动输入文字进行加密
            TextInput({ placeholder: $r('app.string.encryption_content_text_input') })
              .onChange((value) => {
                this.encryptionText = value;
              })
            Row({ space: 20 }) {
              Button($r('app.string.start_encrypt_facial_check_image'))
                .width($r('app.integer.start_encrypt_facial_check_button_width'))
                .height($r('app.integer.start_encrypt_facial_check_button_height'))
                .onClick(() => {
                  // 当没有进行活体检测情况下，提醒没有图片数据
                  if (this.imageData === undefined) {
                    promptAction.showToast({ message: '未进行活体检测', duration: 2000 });
                    return
                  }
                  // 防止图片过大加密时间过长对图片进行压缩
                  const imagePackerApi = image.createImagePacker();
                  let packOpts: image.PackingOption = { format: "image/jpeg", quality: 60 };
                  imagePackerApi.packing(this.imageData, packOpts).then(async (data: ArrayBuffer) => {
                    // data 为打包获取到的文件流，写入文件保存即可得到一张图片
                    encryptMessagePromise(arrayBufferToBase64(data), cryptoFramework.CryptoMode.ENCRYPT_MODE)
                      .then((res) => {
                        let base = new util.Base64Helper();
                        // 获取到的uint8array转换成字符串
                        this.encryptionResult = base.encodeToStringSync(res);
                      })
                  }).catch((error: BusinessError) => {
                  })
                })
              Button($r('app.string.start_encrypt_text_input_content'))
                .width($r('app.integer.start_encrypt_facial_check_button_width'))
                .height($r('app.integer.start_encrypt_facial_check_button_height'))
                .onClick(() => {
                  encryptMessagePromise(this.encryptionText, cryptoFramework.CryptoMode.ENCRYPT_MODE).then((res) => {
                    let base = new util.Base64Helper();
                    // 获取到的uint8array转换成字符串
                    this.encryptionResult = base.encodeToStringSync(res);
                  })
                })
            }

            Row({ space: 20 }) {
              Button($r('app.string.start_decrypt_image'))
                .width($r('app.integer.start_encrypt_facial_check_button_width'))
                .height($r('app.integer.start_encrypt_facial_check_button_height'))
                .onClick(() => {
                  encryptMessagePromise(this.encryptionResult, cryptoFramework.CryptoMode.DECRYPT_MODE)
                    .then(async (res) => {
                      this.isShowTextResult = false
                      // 解密后的数据无法直接使用image组件展示，需要先将base64字符串解析成arraybuffer，然后利用这个arraybuffer构建新PixelMap
                      let helper = new util.Base64Helper();
                      let buffer: ArrayBuffer = helper.decodeSync(res, util.Type.MIME).buffer as ArrayBuffer;
                      let imageSource = image.createImageSource(buffer);
                      let opts: image.DecodingOptions = { editable: true };
                      this.imageDecryptionResult = await imageSource.createPixelMap(opts);
                    })
                })
              Button($r('app.string.start_decrypt_text'))
                .width($r('app.integer.start_encrypt_facial_check_button_width'))
                .height($r('app.integer.start_encrypt_facial_check_button_height'))
                .onClick(() => {
                  encryptMessagePromise(this.encryptionResult, cryptoFramework.CryptoMode.DECRYPT_MODE)
                    .then((res) => {
                      this.isShowTextResult = true
                      // 文字解密结果转换成utf-8编码，否则汉字会出现乱码
                      let textDecoder = util.TextDecoder.create('utf-8');
                      this.decryptionResult = textDecoder.decodeToString(res);
                    })
                })
            }
          }
        }
        .padding({
          left: $r('app.integer.column_row_space_margin_padding'),
          right: $r('app.integer.column_row_space_margin_padding')
        })
        .tabBar($r('app.string.encryption_tab_bar_title'))
      }
      .barBackgroundColor($r('app.color.page_background'))
    }
    .height('100%')
    .width('100%')
  }
}
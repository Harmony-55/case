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

import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { promptAction, window } from '@kit.ArkUI';
import { EntityType, textProcessing } from '@kit.NaturalLanguageKit';
import { textRecognition } from '@kit.CoreVisionKit';
import { loading, clearLoading } from '../components/loading/Loading';
import { GlobalContext } from '../components/loading/GlobalContext';
import { common } from '@kit.AbilityKit';
import { ImageEditParam } from '../models/ImageEditParam';
import { ImageEdit } from './ImageEdit';
import { image } from '@kit.ImageKit';
import { DialogUtil, DialogBuilderParam, DialogTypeEnum } from '@lvnanqing/lvdialog';
import { AppRouter } from '@ohos/dynamicsrouter/Index';
import { cameraPicker } from '@kit.CameraKit';
import { camera } from '@kit.CameraKit';
import { CommonConstants } from '../common/CommonConstants';

@Builder
function imageEditDialogBuilder(param: DialogBuilderParam) {
  ImageEdit({ param: param })
}

@AppRouter({ name: "addressrecognize/AddressRecognize" })
@Component
export struct AddressRecognize {
  @State bottomHeight: number = 0; // 底部系统导航栏高度
  context: common.UIAbilityContext | undefined = (getContext(this) as common.UIAbilityContext);
  savePath: string = getContext().filesDir;
  dialogId: string = '1';
  //显示
  @State showMenu: boolean = false;
  loadingId: number = -1;
  @State phone: string = "";
  //识别文本
  @State recognizeText: string = "";
  @State name: string = "";
  @State textError: string = ''
  @State address: string = "";

  aboutToAppear(): void {
    DialogUtil.setUIContext(this.getUIContext());
    GlobalContext.getContext().setObject('UIContext', this);
    // 初始化窗口管理model
    const windowStage: window.WindowStage | undefined = AppStorage.get('windowStage');
    // 获取底部导航条高度
    if (!windowStage) {
      return;
    }
    windowStage.getMainWindow((_err, windowClass: window.Window) => {
      const avoidArea = windowClass.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR);
      this.bottomHeight = px2vp(avoidArea.bottomRect.height);
    });
  }

  @Builder
  builderMenus() {
    Column() {
      Text($r('app.string.take_photo_button'))
        .margin($r('app.integer.length_ten'))
        .fontSize($r('app.integer.font_size_16'))
        .onClick(() => {
          this.showMenu = false;
          this.takePhoto();
        })

      Divider().height(CommonConstants.DIVIDER_HEIGHT).color($r('app.color.divider_color'));

      Text($r('app.string.picker_button'))
        .margin($r('app.integer.length_ten'))
        .fontSize($r('app.integer.font_size_16'))
        .onClick(() => {
          this.showMenu = false;
          this.imagePicker();
        })

      Divider().height(CommonConstants.DIVIDER_HEIGHT).color($r('app.color.divider_color'));

      Text($r('app.string.cancel_button'))
        .margin($r('app.integer.length_ten'))
        .fontSize($r('app.integer.font_size_16'))
        .onClick(() => {
          this.showMenu = false;
        })

      Divider().height(CommonConstants.DIVIDER_HEIGHT).color($r('app.color.divider_color'));
    }
    .width($r('app.string.width_percent_full'))
    .height($r('app.integer.menu_height'))
  }

  /**
   * 保存地址
   */
  saveAddress(): void {
    if (!this.name || this.name === '') {
      promptAction.showToast({
        message: $r('app.string.name_null_msg'),
        duration: CommonConstants.TOAST_DURATION,
        textColor: Color.Red
      });
      return;
    }
    if (!this.phone || this.phone === '') {
      promptAction.showToast({
        message: $r('app.string.tel_null_msg'),
        duration: CommonConstants.TOAST_DURATION,
        textColor: Color.Red
      });
      return;
    }
    if (!this.address || this.address === '') {
      promptAction.showToast({
        message: $r('app.string.address_null_msg'),
        duration: CommonConstants.TOAST_DURATION,
        textColor: Color.Red
      });
      return;
    }
    promptAction.showToast({
      message: $r('app.string.save_success'),
      duration: CommonConstants.TOAST_DURATION,
      textColor: Color.Green
    });
  }

  /**
   * 智能识别
   */
  doEntityRecognition(): void {
    textProcessing.getEntity(this.recognizeText, {
      entityTypes: [EntityType.NAME, EntityType.PHONE_NO, EntityType.LOCATION]
    }).then(result => {
      this.formatEntityResult(result);
    }).catch((err: BusinessError) => {
      console.error(`getEntity errorCode: ${err.code} errorMessage: ${err.message}`);
      promptAction.showToast({
        message: $r('app.string.recognize_fail_text'),
        duration: CommonConstants.TOAST_DURATION
      });
      //清除loading
      clearLoading(this.loadingId);
    })
  }

  /**
   * 识别图片转文字
   * @param pixelMap
   */
  recognizeImageToText(pixelMap: image.PixelMap) {
    if (!pixelMap) {
      promptAction.showToast({
        message: $r('app.string.recognize_image_fail_text'),
        duration: CommonConstants.TOAST_DURATION
      });
      // 清除loading
      clearLoading(this.loadingId);
      return;
    }
    // 调用文本识别接口
    let visionInfo: textRecognition.VisionInfo = {
      pixelMap: pixelMap
    };
    let textConfiguration: textRecognition.TextRecognitionConfiguration = {
      isDirectionDetectionSupported: false
    };
    setTimeout(() => {
      try {
        textRecognition.recognizeText(visionInfo, textConfiguration,
          (error: BusinessError, data: textRecognition.TextRecognitionResult) => {
            // 识别成功，获取对应的结果
            if (error.code == 0) {
              // 将结果更新到Text中显示
              this.recognizeText = data.value;
            }
          });
      } catch (e) {
        promptAction.showToast({
          message: $r('app.string.recognize_fail_text'),
          duration: CommonConstants.TOAST_DURATION
        });
      } finally {
        // 清除loading
        clearLoading(this.loadingId);
      }
    }, CommonConstants.TOAST_DURATION);
  }

  /**
   * 打开图片裁剪弹窗
   * @param uri
   */
  openSnapshotEditDialog(uri: string): void {
    DialogUtil.showCustomDialog({
      dialogId: this.dialogId,
      builder: wrapBuilder(imageEditDialogBuilder),
      dialogType: DialogTypeEnum.BOTTOM,
      dialogBuilderParam: {
        onConfirm: (isCloseDialog?: boolean, data?: ESObject) => {
          if (isCloseDialog) {
            DialogUtil.closeCustomDialogById(this.dialogId);
            loading($r('app.string.recognize_text')).then((loadingId) => {
              this.loadingId = loadingId;
              this.recognizeImageToText(data);
            });
          } else {
            promptAction.showToast({
              message: data,
              duration: CommonConstants.TOAST_DURATION
            });
          }
        },
        data: new ImageEditParam(uri, this.bottomHeight)
      },
      isSlideToClose: false,
      isModalClosedByOverlayClick: false
    });
  }

  /**
   * 拍摄照片
   * @returns
   */
  async takePhoto(): Promise<void> {
    // 拉起拍照功能
    if (this.context) {
      let pickerProfile: cameraPicker.PickerProfile = {
        cameraPosition: camera.CameraPosition.CAMERA_POSITION_BACK
      };
      let pickerResult: cameraPicker.PickerResult = await cameraPicker.pick(this.context,
        [cameraPicker.PickerMediaType.PHOTO, cameraPicker.PickerMediaType.VIDEO], pickerProfile);
      // 打开照片裁剪弹窗
      this.openSnapshotEditDialog(pickerResult.resultUri);
    }
  }

  /**
   * 格式化识别结果
   * @param entities
   */
  formatEntityResult(entities: textProcessing.Entity[]): void {
    if (!entities || !entities.length) {
      // 清除loading
      setTimeout(() => {
        promptAction.showToast({
          message: $r('app.string.recognize_fail_text'),
          duration: CommonConstants.TOAST_DURATION
        });
        clearLoading(this.loadingId);
      }, CommonConstants.TOAST_DURATION)
      return;
    }
    for (let i = 0; i < entities.length; i++) {
      let entity = entities[i];
      if (entity.type === EntityType.NAME) {
        // 姓名
        this.name = entity.text;
      } else if (entity.type === EntityType.PHONE_NO) {
        // 电话
        this.phone = entity.text;
      } else if (entity.type === EntityType.LOCATION) {
        // 地址
        this.address = entity.text;
      }
    }
    //定时2秒清除loading，模拟下识别等待，不然刷新loading太快
    setTimeout(() => {
      clearLoading(this.loadingId);
    }, CommonConstants.TOAST_DURATION)
  }

  /**
   * 选择图库照片
   */
  imagePicker(): void {
    // 选择选项
    const photoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
    // 过滤选择媒体文件类型为IMAGE
    photoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
    // 选择媒体文件的最大数目
    photoSelectOptions.maxSelectNumber = 1;
    const photoViewPicker = new photoAccessHelper.PhotoViewPicker();
    photoViewPicker.select(photoSelectOptions).then((photoSelectResult: photoAccessHelper.PhotoSelectResult) => {
      let uris = photoSelectResult.photoUris;
      if (uris.length > 0) {
        // 打开照片裁剪弹窗
        this.openSnapshotEditDialog(uris[0]);
      }
    }).catch((err: BusinessError) => {
      console.error(`Invoke photoViewPicker.select failed, code is ${err.code}, message is ${err.message}`);
    })
  }

  /**
   * 识别文本
   */
  recognizeAddress(): void {
    if (!this.recognizeText) {
      promptAction.showToast({
        message: $r('app.string.address_recognize_toast'),
        duration: CommonConstants.TOAST_DURATION,
        textColor: Color.Red
      });
      return;
    }
    loading($r('app.string.recognize_text')).then((loadingId) => {
      this.loadingId = loadingId;
      this.doEntityRecognition();
    });
  }

  build() {
    Column() {
      Column() {
        //标题行
        Row() {
          Text($r('app.string.page_title'))
            .width($r('app.string.width_percent_full'))
            .fontSize($r('app.integer.font_size_16'))
            .textAlign(TextAlign.Center)
        }.width($r('app.string.width_percent_full'))
        .height($r('app.integer.length_sixty'))
        .backgroundColor(Color.White)

        // 输入、识别地址
        Column() {
          Row() {
            TextArea({ text: this.recognizeText, placeholder: $r('app.string.address_placeholder') })
              .placeholderFont({ size: $r('app.integer.font_size_12') })
              .fontSize($r('app.integer.font_size_12'))
              .maxLength(CommonConstants.ADDRESS_MAX_LENGTH)
              .height($r('app.integer.address_text_area_height'))
              .width($r('app.string.width_percent_full'))
              .backgroundColor(Color.White)
              .onChange((value) => {
                this.recognizeText = value;
              })
          }

          Row() {
            Button($r('app.string.recognize_image_button'))
              .height($r('app.integer.recognize_button_height'))
              .fontSize($r('app.integer.font_size_12'))
              .fontColor(Color.Black)
              .backgroundColor(Color.White)
              .borderWidth(CommonConstants.MIN_BORDER_WIDTH)
              .borderColor($r('app.color.recognize_background'))
              .borderRadius($r('app.integer.length_twenty'))
              .onClick(() => {
                this.showMenu = true;
              })
              .bindSheet($$this.showMenu, this.builderMenus(), {
                height: $r('app.integer.bind_sheet_height'),
                borderStyle: {},
                backgroundColor: Color.White,
                showClose: false
              })
            Button($r('app.string.transfer_address_button'))
              .height($r('app.integer.recognize_button_height'))
              .fontSize($r('app.integer.font_size_12'))
              .fontColor(Color.White)
              .backgroundColor(Color.Red)
              .borderRadius($r('app.integer.length_twenty'))
              .margin({ left: $r('app.integer.length_ten') })
              .onClick(() => {
                this.recognizeAddress();
              })
          }
        }
        .width($r('app.string.width_percent_full'))
        .height($r('app.integer.input_address_height'))
        .margin({
          top: $r('app.integer.length_ten'),
          left: $r('app.integer.length_twenty'),
          right: $r('app.integer.length_twenty')
        })
        .borderRadius($r('app.integer.length_ten'))
        .backgroundColor(Color.White)

        // 地址详情
        Column() {
          Row() {
            Text($r('app.string.contact_label'))
              .fontSize($r('app.integer.font_size_16'))
              .fontWeight(CommonConstants.FONT_WEIGHT)
          }
          .height($r('app.integer.contact_title_height'))
          .justifyContent(FlexAlign.Start)

          Row() {
            TextInput({ text: this.name, placeholder: $r('app.string.input_placeholder_name') })
              .width($r('app.string.width_percent_full'))
              .backgroundColor(Color.White)
              .contentType(ContentType.PERSON_FULL_NAME)
              .selectionMenuHidden(true)
              .cancelButton({ style: CancelButtonStyle.INPUT })
              .onChange((value: string) => {
                this.name = value
              })
          }

          Divider().height(CommonConstants.DIVIDER_HEIGHT).color($r('app.color.divider_color'));

          Row() {
            TextInput({ text: this.phone, placeholder: $r('app.string.input_placeholder_tel') })
              .width($r('app.string.width_percent_full'))
              .backgroundColor(Color.White)
              .contentType(ContentType.PHONE_NUMBER)
              .selectionMenuHidden(true)
              .cancelButton({ style: CancelButtonStyle.INPUT })
              .onChange((value: string) => {
                this.phone = value
              })
          }

          Divider().height(CommonConstants.DIVIDER_HEIGHT).color($r('app.color.divider_color'));

          Row() {
            TextInput({ text: this.address, placeholder: $r('app.string.input_placeholder_address') })
              .width($r('app.string.width_percent_full'))
              .backgroundColor(Color.White)
              .contentType(ContentType.FORMAT_ADDRESS)
              .selectionMenuHidden(true)
              .cancelButton({ style: CancelButtonStyle.INPUT })
              .showError(this.textError)
              .onChange((value: string) => {
                this.address = value
              })
              .onSubmit((enterKey: EnterKeyType, event: SubmitEvent) => {
                // 用户名不正确会清空输入框和用户名并提示错误文本
                if (!this.address) {
                  this.textError = '请输入详细地址';
                  event.keepEditableState();
                } else {
                  this.textError = '';
                }
              })
          }

          Divider().height(CommonConstants.DIVIDER_HEIGHT).color($r('app.color.divider_color'));
        }
        .width($r('app.string.width_percent_full'))
        .height($r('app.integer.address_detail_height'))
        .margin({
          top: $r('app.integer.length_ten'),
          left: $r('app.integer.length_twenty'),
          right: $r('app.integer.length_twenty')
        })
        .borderRadius($r('app.integer.length_ten'))
        .backgroundColor(Color.White)
      }

      // 底部
      Column() {
        // 保存按钮
        Row() {
          Button($r('app.string.ok_button'))
            .width($r('app.integer.bottom_button_width'))
            .backgroundColor(Color.Red)
            .onClick(() => {
              this.saveAddress();
            })
        }
        .width($r('app.string.width_percent_full'))
        .height($r('app.integer.bottom_row_height'))
        .backgroundColor(Color.White)
        .margin({ top: $r('app.integer.length_twenty') })
        .justifyContent(FlexAlign.Center)
      }
      .height($r('app.integer.bottom_row_height'))
      .margin({ bottom: this.bottomHeight + CommonConstants.BOTTOM_MARGIN })
      .justifyContent(FlexAlign.End)
    }
    .width($r('app.string.width_percent_full'))
    .height($r('app.string.width_percent_full'))
    .backgroundColor($r('app.color.recognize_background'))
    .justifyContent(FlexAlign.SpaceBetween)
  }
}


/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
import { hilog } from '@kit.PerformanceAnalysisKit';
import { AvoidRepeatClick } from '../common/AvoidRepeatClick';
import { shippingAddress } from '@kit.AccountKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { showErrorMessage } from '../common/Utils';

const storage: LocalStorage = LocalStorage.getShared();

const domainId: number = 0x0000;
const logTag: string = 'Address';

@Component
export struct Address {
  @Link address: shippingAddress.AddressInfo;

  private chooseAddress() {
    const context = getContext(this);
    try {
      shippingAddress.chooseAddress(context).then((data: shippingAddress.AddressInfo) => {
        this.address = data;
        storage.setOrCreate('address', this.address);
        hilog.info(domainId, logTag, 'Succeeded get address')
      }).catch((error: BusinessError) => {
        showErrorMessage(error);
      })
    } catch (error) {
      showErrorMessage(error);
    }
  }

  build() {
    // 收货地址
    Flex({ direction: FlexDirection.RowReverse, alignItems: ItemAlign.Center }) {
      Image($r('app.media.ic_public_arrow_right'))
        .fillColor($r('sys.color.ohos_id_color_foreground'))
        .opacity(0.2)
        .width(12)
        .height(24)
        .margin({ left: 4 })

      Row() {
        Text($r('app.string.shippingAddress'))
          .fontSize($r('sys.float.ohos_id_text_size_sub_title2'))
          .fontWeight(FontWeight.Medium)

        Row() {
          if (this.address !== undefined) {
            Column() {
              Text(`${this.address.userName} ${this.address.mobileNumber}`)
                .fontSize($r('sys.float.ohos_id_text_size_sub_title3'))
                .fontColor($r('sys.color.ohos_id_color_text_secondary'))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .wordBreak(WordBreak.BREAK_ALL)
              Text(`${this.address.provinceName} ${this.address.cityName} ${this.address.districtName} ${this.address.streetName} ${this.address.detailedAddress}`)
                .fontSize($r('sys.float.ohos_id_text_size_sub_title3'))
                .fontColor($r('sys.color.ohos_id_color_text_secondary'))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .wordBreak(WordBreak.BREAK_ALL)
            }
            .alignItems(HorizontalAlign.End)
          } else {
            Text($r('app.string.addAddress'))
              .fontSize($r('sys.float.ohos_id_text_size_sub_title3'))
              .fontColor($r('sys.color.ohos_id_color_text_secondary'))
              .fontWeight(FontWeight.Medium)
              .textAlign(TextAlign.End)
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .wordBreak(WordBreak.BREAK_ALL)
          }
        }.padding({ top: 8, bottom: 8 })
        .justifyContent(FlexAlign.End)
        .constraintSize({ minHeight: 48, maxWidth: '60%' })
        .width('100%')

      }.justifyContent(FlexAlign.SpaceBetween)
      .layoutWeight(1)
    }
    .width('100%')
    .constraintSize({ minHeight: 56 })
    .padding({
      left: 12,
      right: 12,
      top: 4,
      bottom: 4
    })
    .margin({ top: 16 })
    .backgroundColor(Color.White)
    .borderRadius(20)
    .onClick(() => {
      AvoidRepeatClick.avoidRepeatClick(() => {
        this.chooseAddress();
      });
    })
  }
}
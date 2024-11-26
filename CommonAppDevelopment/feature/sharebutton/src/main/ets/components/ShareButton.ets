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
import { common } from '@kit.AbilityKit';
import { harmonyShare, systemShare } from '@kit.ShareKit';
import { uniformTypeDescriptor as utd } from '@kit.ArkData';
// 导入码图生成需要的图片模块、错误码模块
import { generateBarcode, scanCore } from '@kit.ScanKit';
import { image } from '@kit.ImageKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { fileIo, fileUri } from '@kit.CoreFileKit';
import { BusinessError } from '@kit.BasicServicesKit';

/**
 * 二维码生成自动分享实现思路
 * 1.通过createBarcode生成二维码。
 * 2.将生成的二维码与当前图片合并。
 * 3.调用系统的Share Kit，构建出分享对象，拉起系统分享框。
 */
@Component
export struct ShareButton {
  @BuilderParam slot: () => void;
  @Prop @Watch("refreshUrl") url: string = '';
  private ctx: Context = getContext(this);
  private imageBarCode: image.PixelMap | null = null;
  private imageBackground: image.PixelMap | null = null;
  private generatedImage: image.PixelMap | null = null;
  private path: string = this.ctx.tempDir + `/${(new Date()).getTime()}.jpg`;
  private shareData: systemShare.SharedData | null = null;
  private hmShareFun: ((sharableTarget: harmonyShare.SharableTarget) => void) | null = null;
  private sharedController: systemShare.ShareController | null = null;

  aboutToAppear(): void {
    Promise.all([getPixelFromResource(this.ctx, $r('app.media.lighthouse')), createBarcode(this.url, 400)])
      .then(async (result) => {
        this.imageBackground = result[0];
        this.imageBarCode = result[1];
        if (this.imageBackground && this.imageBarCode) {
          this.generatedImage = mixPixels(this.imageBackground, this.imageBarCode);
          const file = fileIo.openSync(this.path,
            fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE);
          // 创建ImagePacker实例
          const imagePackerApi = image.createImagePacker();
          let picture = image.createPicture(this.generatedImage);
          /**
           * 设置打包参数
           * format：图片打包格式，只支持 jpg 和 webp
           * quality：JPEG 编码输出图片质量
           * bufferSize：图片大小，默认 10M
           */
          let fullBuffer: ArrayBuffer = await imagePackerApi.packing(picture, {
            format: 'image/jpeg',
            quality: 98
          });
          let thumbnailBuffer: ArrayBuffer = await imagePackerApi.packing(picture, {
            format: 'image/jpeg',
            quality: 10
          });
          fileIo.writeSync(file.fd, fullBuffer);
          fileIo.close(file.fd);
          // 构造ShareData，需配置一条有效数据信息
          this.shareData = new systemShare.SharedData({
            utd: utd.UniformDataType.JPEG,
            uri: fileUri.getUriFromPath(this.path),
          });

          this.shareData.addRecord({
            utd: utd.UniformDataType.HYPERLINK,
            content: this.url, // 仅为示例 使用时请替换为自己的链接
            thumbnail: new Uint8Array(thumbnailBuffer),
          });
          // 构造hm碰一碰分享的data
          this.hmShareFun = (sharableTarget: harmonyShare.SharableTarget) => {
            let hmShareData: systemShare.SharedData = new systemShare.SharedData({
              utd: utd.UniformDataType.JPEG,
              uri: fileUri.getUriFromPath(this.path),
            });
            // 发起分享
            sharableTarget.share(hmShareData);
          }
          // 注册华为分享'knockShare'监听事件
          harmonyShare.on('knockShare', this.hmShareFun);

          // 构建ShareController
          this.sharedController = new systemShare.ShareController(this.shareData);
          // 获取UIAbility上下文对象
          // 注册分享面板关闭监听
          this.sharedController.on('dismiss', () => {
            console.info('Share panel closed');
          });
        }
      })
  }

  aboutToDisappear(): void {
    try {
      //删除落盘图片
      fileIo.unlinkSync(this.path);
    } catch (error) {
      console.error(`ShareController show error. code: ${error.code}, message: ${error.message}`);
    }

    if (this.hmShareFun) {
      harmonyShare.off('knockShare', this.hmShareFun);
    }
  }

  /**
   * 如果url发生了变化，需要重新生成
   */
  async refreshUrl() {
    // 二维码建议最小大小为400，不然可能会扫描不出。
    this.imageBarCode = await createBarcode(this.url, 400);
  }

  build() {
    Stack() {
      if (this.slot == undefined) {
        Column() {
        }
        .width($r('app.string.bg_width'))
        .height($r('app.string.bg_height'))
        .borderRadius($r('app.string.bg_border_radius'))
        .backgroundColor(Color.White)
        .opacity($r('app.float.background_opacity'))

        Button() {
          Image($r("sys.media.ohos_ic_public_share"))
            .fillColor(Color.White)
            .width($r('app.string.icon_width'))
            .height($r('app.string.icon_height'))
            .draggable(false)
        }
        .backgroundColor(Color.Transparent)
      } else {
        this.slot()
      }
    }
    .id('ShareButton')
    .onClick(async () => {
      // 进行分享面板显示
      this.sharedController?.show(this.ctx as common.UIAbilityContext, {
        anchor: "ShareButton",
        selectionMode: systemShare.SelectionMode.SINGLE,
        previewMode: systemShare.SharePreviewMode.DETAIL
      }).then(() => {
        console.info('ShareController show success.');
      }).catch((error: BusinessError) => {
        console.error(`ShareController show error. code: ${error.code}, message: ${error.message}`);
      });
    })
  }
}

/**
 * 生成QR方形码
 * @param content 内容
 * @param size 大小
 * @returns PixelMap
 */
async function createBarcode(content: string, size: number): Promise<image.PixelMap | null> {
  if (canIUse("SystemCapability.Multimedia.Scan.Core") && canIUse("SystemCapability.Multimedia.Scan.GenerateBarcode")) {
    try {
      // 以QR码为例，码图生成参数
      let options: generateBarcode.CreateOptions = {
        scanType: scanCore.ScanType.QR_CODE,
        height: size,
        width: size
      };
      let pixelMap: image.PixelMap = await generateBarcode.createBarcode(content, options);
      console.debug("生成码图成功");
      return pixelMap;
    } catch (error) {
      hilog.error(0x0001, '[generateBarcode]',
        `Failed to createBarcode by promise with options. Code: ${error.code}, message: ${error.message}`);
      return null;
    }
  } else {
    console.error("该设备暂不支持生成二维码");
    return null;
  }
}

/**
 * 从Resource获取pixelMap·
 * @param context 上下文
 * @param res 资源
 * @returns PixelMap
 */
async function getPixelFromResource(context: Context, res: Resource): Promise<image.PixelMap | null> {
  try {
    let tempArray: Uint8Array = context.resourceManager.getMediaContentSync(res.id);
    let imageSource: image.ImageSource = image.createImageSource(tempArray.buffer);
    console.debug("从Resource获取pixelMap成功");
    return imageSource.createPixelMapSync({
      editable: true,
    });
  } catch (error) {
    hilog.error(0x0001, '[generateBarcode]',
      `Failed to getPixelFromResource. Code: ${error.code}, message: ${error.message}`);
    return null;
  }
}

/**
 * 合成图片，此操作会修改src图片
 * @param context 上下文
 * @param res 资源
 * @returns PixelMap
 */
function mixPixels(src: image.PixelMap, dst: image.PixelMap): image.PixelMap {
  try {
    let srcSize = src.getImageInfoSync().size;
    let dstSize = dst.getImageInfoSync().size;
    let dstBuffer = new ArrayBuffer(dstSize.height * dstSize.width * 4);
    dst.readPixelsToBufferSync(dstBuffer);
    src.writePixelsSync({
      pixels: dstBuffer,
      offset: 0,
      stride: dstSize.width * 4,
      region: {
        size: dstSize,
        x: (srcSize.width - dstSize.width) / 2,
        y: (srcSize.height - dstSize.height) / 2
      }
    });
    hilog.debug(0x0001, '[generateBarcode]',
      `Succeeded to mixPixels`);
    return src
  } catch (error) {
    hilog.error(0x0001, '[generateBarcode]',
      `Failed to mixPixels. Code: ${error.code}, message: ${error.message}`);
    return src;
  }
}

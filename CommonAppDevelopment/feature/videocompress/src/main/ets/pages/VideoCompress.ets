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

/**
 * 实现步骤
 * 1. 在aboutToAppear中读取原始视频文件的大小。
 * 2. 输入分辨率压缩比(当前默认90%)。
 * 3. 点击”开始压缩“，调用native侧暴露的compressVideoCallback接口对所选文件进行压缩，返回压缩后文件的沙箱地址，在当前页面video组件中播放。
 */

import fileUri from '@ohos.file.fileuri';
import fs from '@ohos.file.fs';
import resourceManager from '@ohos.resourceManager';
import { AppRouter } from '@ohos/dynamicsrouter/Index';
import { BusinessError } from '@ohos.base';
import { logger } from '@ohos/base';
import testNapi from 'libvideocompress.so';

export enum CompressStatus {
  START, // 开始压缩
  COMPRESSING, // 压缩中
}

const TAG = 'video_compress';
// TODO: 知识点： 开启调试FFmpeg日志。
const IS_DEBUG_FFMPEG: number = 1; // 是否打印ffmpeg日志
const BYTE_CONVERSION: number = 1024; // 字节转换
const SPACE_TEN: number = 10; // 组件间距
const ANIMATION_DURATION: number = 200;
const MIN_PERCENT: number = 10; // 最小分辨率压缩比
const MAX_PERCENT: number = 99; // 最大分辨率压缩比

@AppRouter({ name: "videocompress/VideoCompress" })
@Component
export struct VideoCompress {
  private fileDir = getContext().filesDir; // 获取应用的文件路径
  private resMgr = getContext().resourceManager; // 获取js的资源对象
  private rawfileVideo: string = "inputVideo.mp4"; // rawfile中的视频名
  private resolvingpower: number = 90; // 分辨率压缩比率,默认90%
  @State btnCompressStatus: boolean = true; // 压缩按钮是否可用
  // 压缩前变量
  private controllerInput: VideoController = new VideoController(); // 原始视频控制器
  private isPlayInput: Boolean = false; // 原始视频是否处于播放状态
  @State videoSizeInput: string = ""; // 压缩前视频大下
  // 压缩后变量
  private controllerOutput: VideoController = new VideoController(); // 输出视频控制器
  private isPlayOutput: Boolean = false; // 输出视频是否处于播放状态
  @State videoSandBoxPath: string = ""; // 压缩后的视频文件地址
  @State compressStatus: CompressStatus = CompressStatus.START;
  @State videoSizeOutput: string = ""; // 压缩后视频大下

  getRawFileSize(): void {
    try {
      this.resMgr.getRawFd(this.rawfileVideo, (error: BusinessError, value: resourceManager.RawFileDescriptor) => {
        if (error != null) {
          console.error(`callback getRawFd failed error code: ${error.code}, message: ${error.message}.`);
        } else {
          this.videoSizeInput = (value.length / BYTE_CONVERSION).toFixed(1) + "kb";
          logger.info(TAG, "openSync inputFile ok,size:" + this.videoSizeInput);
        }
      });
    } catch (error) {
      let code = (error as BusinessError).code;
      let message = (error as BusinessError).message;
      logger.error(TAG, `callback getRawFd failed, error code: ${code}, message: ${message}.`);
    }
  }

  // TODO: 知识点：将所选视频文件的fd传入Native侧暴露的compressVideoCallback接口进行文件的压缩。
  async videoCompress(): Promise<void> {
    this.videoSandBoxPath = "";
    // 设置压缩状态
    this.compressStatus = CompressStatus.COMPRESSING;
    // TODO：知识点：通过Native暴露的接口compressVideoCallback接口对所选视频进行压缩，成功则返回压缩后视频保存的沙箱路径。
    testNapi.compressVideoCallback(this.fileDir, this.resolvingpower, this.resMgr, IS_DEBUG_FFMPEG, ((result: string) => {
      this.compressStatus = CompressStatus.START;
      if (result === undefined || result === '') {
        this.videoSandBoxPath = "";
        AlertDialog.show({
          message: $r('app.string.videocompress_compress_fail'),
          alignment: DialogAlignment.Center
        });

      } else {
        this.videoSandBoxPath = fileUri.getUriFromPath(result);
        const outputFile = fs.openSync(this.videoSandBoxPath, fs.OpenMode.READ_ONLY);
        if (!outputFile) {
          logger.error(TAG, "openSync outputFile fail");
        } else {
          const stat = fs.statSync(outputFile.fd);
          this.videoSizeOutput = (stat.size / BYTE_CONVERSION).toFixed(1) + "kb";
          logger.info(TAG, "openSync outputFile ok, fd:" + outputFile.fd.toString() + " ,size:" + this.videoSizeOutput);
        }
      }
    }))
  }

  aboutToAppear(): void {
    this.getRawFileSize();
  }

  build() {
    Column() {
      // 设置压缩参数
      Row({ space: SPACE_TEN }) {
        Text($r('app.string.videocompress_resolving_power'))
          .fontSize($r('app.integer.videocompress_comm_fontsize'))
          .margin($r('app.integer.videocompress_comm_margin'))
          .alignSelf(ItemAlign.Start)
          .textAlign(TextAlign.Start)
          .align(Alignment.Start)
        TextInput({ text: this.resolvingpower.toString() })
          .type(InputType.Number)
          .textAlign(TextAlign.Center)
          .fontSize($r('app.integer.videocompress_comm_fontsize'))
          .width($r('app.string.videocompress_input_width'))
          .onChange((value: string) => {
            const inputDate = Number(value);
            if (inputDate < MIN_PERCENT || inputDate > MAX_PERCENT) {
              this.btnCompressStatus = false;
            } else {
              this.resolvingpower = inputDate;
              this.btnCompressStatus = true;
            }
          })
      }

      // 开始压缩
      Button((this.compressStatus === CompressStatus.START) ? $r("app.string.videocompress_begin_compress") : $r("app.string.videocompress_compressing"))
        .align(Alignment.Center)
        .margin({ bottom: $r('app.integer.videocompress_comm_margin') })
        .onClick(async () => {
          this.videoCompress();
        })
        .enabled((this.compressStatus === CompressStatus.START && this.btnCompressStatus === true) ? true : false)

      if (this.rawfileVideo !== undefined && this.rawfileVideo !== "") {
        Row() {
          Text($r('app.string.videocompress_size_input'))
            .fontSize($r('app.integer.videocompress_comm_fontsize'))
            .alignSelf(ItemAlign.Start)
            .textAlign(TextAlign.Start)
            .align(Alignment.Start)
          Text(this.videoSizeInput)
            .fontSize($r('app.integer.videocompress_comm_fontsize'))
        }

        // 压缩前的视频界面
        Video({
          // 使用Video组件实现播放视频并控制其播放状态
          src: $rawfile(this.rawfileVideo),
          controller: this.controllerInput
        })
          .width($r('app.string.videocompress_per95'))
          .height($r('app.string.videocompress_video_height'))
          .alignSelf(ItemAlign.Center)
          .animation({ duration: ANIMATION_DURATION })
          .objectFit(ImageFit.Cover)
          .loop(true)
          .autoPlay(true)
          .controls(false)
          .onStart(() => {
            this.isPlayInput = true;
          })
          .onPause(() => {
            this.isPlayInput = false;
          })
          .onClick(() => {
            if (this.isPlayInput) {
              this.controllerInput.pause();
            } else {
              this.controllerInput.start();
            }
          })
      }
      // 压缩后的视频界面
      if (this.videoSandBoxPath !== "") {
        Row() {
          Text($r('app.string.videocompress_size_output'))
            .fontSize($r('app.integer.videocompress_comm_fontsize'))
            .alignSelf(ItemAlign.Start)
            .textAlign(TextAlign.Start)
            .align(Alignment.Start)
          Text(this.videoSizeOutput)
            .fontSize($r('app.integer.videocompress_comm_fontsize'))
        }

        Text($r('app.string.videocompress_sandbox_path'))
          .fontWeight(FontWeight.Normal)
          .fontSize($r('app.integer.videocompress_comm_fontsize'))
          .alignSelf(ItemAlign.Start)
          .textAlign(TextAlign.Start)
          .align(Alignment.Start)
        Text(this.videoSandBoxPath)
          .align(Alignment.Start)
          .fontSize($r('app.integer.videocompress_comm_fontsize'))
          .alignSelf(ItemAlign.Start)

        Video({
          // 使用Video组件实现播放视频并控制其播放状态
          src: this.videoSandBoxPath,
          controller: this.controllerOutput
        })
          .width($r('app.string.videocompress_per95'))
          .height($r('app.string.videocompress_video_height'))
          .alignSelf(ItemAlign.Center)
          .animation({ duration: ANIMATION_DURATION })
          .objectFit(ImageFit.Cover)
          .loop(true)
          .autoPlay(true)
          .controls(false)
          .onStart(() => {
            this.isPlayOutput = true;
          })
          .onPause(() => {
            this.isPlayOutput = false;
          })
          .onClick(() => {
            if (this.isPlayOutput) {
              this.controllerOutput.pause();
            } else {
              this.controllerOutput.start();
            }
          })
          .width($r('app.string.videocompress_full_width'))
      }
    }
    .alignItems(HorizontalAlign.Start)
    .padding({
      left: $r('app.integer.videocompress_comm_padding'),
      right: $r('app.integer.videocompress_comm_padding')
    })
    .width($r('app.string.videocompress_full_width'))
  }
}

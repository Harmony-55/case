/*
 * Copyright (c) 2025 Huawei Device Co., Ltd.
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

import { DialogBuilderParam } from "../../dialog/dto/DialogBuilderParam"
import { FileItem, FileType } from "../dto/FileItem"
import { promptAction } from "@kit.ArkUI";

@Component
export struct AddFileComponent {
  @Prop param: DialogBuilderParam;
  fileName: string = '';
  fileType: FileType = FileType.PPT;
  typeArr: FileType[] = [FileType.PPT, FileType.WORD, FileType.EXCEL, FileType.PDF, FileType.TXT];

  build() {
    Column() {
      Text('新增文件')
        .fontSize(20)
      Row() {
        Text('文件名：')
        TextInput()
          .onChange((value: string) => {
            this.fileName = value;
          }).layoutWeight(1)
      }.width('100%')
      .padding({ left: 20, right: 20 })
      .margin({ top: 10 })

      Row() {
        Text('文件类型：')
        Select([{ value: FileType.PPT, icon: $r("app.media.encapsulation_dialog_sift_ppt") },
          { value: FileType.WORD, icon: $r("app.media.encapsulation_dialog_sift_word") },
          { value: FileType.EXCEL, icon: $r("app.media.encapsulation_dialog_sift_excel") },
          { value: FileType.PDF, icon: $r("app.media.encapsulation_dialog_sift_pdf") },
          { value: FileType.TXT, icon: $r("app.media.encapsulation_dialog_sift_txt") }])
          .selected(0)
          .value(FileType.PPT)
          .font({ size: 16, weight: 500 })
          .fontColor('#182431')
          .selectedOptionFont({ size: 16, weight: 400 })
          .optionFont({ size: 16, weight: 400 })
          .arrowPosition(ArrowPosition.END)
          .menuAlign(MenuAlignType.START, { dx: 0, dy: 0 })
          .optionWidth(200)
          .optionHeight(300)
          .divider(null)
          .onSelect((index: number, text?: string | undefined) => {
            this.fileType = this.typeArr[index];
          })
      }.width('100%')
      .padding({ left: 20, right: 20 })
      .margin({ top: 10 })

      Row() {
        Button('确定')
          .width('50%')
          .type(ButtonType.Normal)
          .backgroundColor(Color.White)
          .fontColor(Color.Blue)
          .onClick(() => {
            if (this.fileName === '') {
              promptAction.showToast({ message: '文件名不能为空' });
              return;
            }
            this.param.onConfirm!(true, new FileItem(this.fileName, this.fileType));
          })
        Button('取消')
          .width('50%')
          .type(ButtonType.Normal)
          .fontColor(Color.Black)
          .backgroundColor(Color.White)
          .onClick(() => {
            this.param.closeDialog!();
          })
      }.width('100%')
    }
    .height(200)
    .width('80%')
    .backgroundColor(Color.White)
    .justifyContent(FlexAlign.SpaceBetween)
    .borderRadius({
      topLeft: 10,
      topRight: 10,
      bottomLeft: 10,
      bottomRight: 10
    })
    .padding({ top: 10 })
    .clip(true)
  }
}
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

import { AddFileComponent } from "../components/AddFileComponent";
import { DialogBuilderParam } from "../../dialog/dto/DialogBuilderParam";
import { FileType } from "../dto/FileItem";

@Builder
export function addFileDialogBuilder(param: DialogBuilderParam) {
  AddFileComponent({ param: param })
}

@Builder
export function siftFileDialogBuilder(param: DialogBuilderParam) {
  Column() {
    Text('文件类型')
      .fontSize(24)
    Divider()
      .width('100%')
      .strokeWidth('1px')
      .color(Color.Black)
    Row() {
      siftItem(param, $r("app.media.encapsulation_dialog_sift_ppt"), FileType.PPT)
      siftItem(param, $r("app.media.encapsulation_dialog_sift_word"), FileType.WORD)
      siftItem(param, $r("app.media.encapsulation_dialog_sift_excel"), FileType.EXCEL)
      siftItem(param, $r("app.media.encapsulation_dialog_sift_pdf"), FileType.PDF)
      siftItem(param, $r("app.media.encapsulation_dialog_sift_txt"), FileType.TXT)
    }
    .width('100%')
    .layoutWeight(1)
    .padding({ left: 20, right: 20 })
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)

    Text('清除筛选')
      .onClick(() => {
        param.onConfirm!(true, FileType.UN_KNOWN);
      })
  }.width('100%')
  .height('20%')
  .backgroundColor(Color.White)
  .padding({ top: px2vp(param.data.topHeight) })
}

@Builder
function siftItem(param: DialogBuilderParam, icon: Resource, fileType: FileType) {
  Column({ space: 5 }) {
    Image(icon)
      .height(30)
      .width(30)
    Text(fileType)
      .fontSize(14)
  }
  .onClick(() => {
    param.onConfirm!(true, fileType);
  })
  .backgroundColor(param.data.siftType === fileType ? Color.Green : undefined)
  .height(60)
  .width(60)
  .padding({ top: 5 })
}

@Builder
export function deleteConfirmDialogBuilder(param: DialogBuilderParam) {
  Column({ space: 8 }) {
    Text('提示')
      .fontSize(16)
      .fontWeight(FontWeight.Bold)
    Text('确认删除该文件吗？')
      .fontSize(16)
    Row() {
      Button('确认')
        .height(40)
        .width('45%')
        .type(ButtonType.Normal)
        .backgroundColor(Color.White)
        .fontColor('#FFFF0000')
        .onClick(() => {
          param.onConfirm!(true);
        })
      Divider()
        .width('2px')
        .height(24)
        .color(Color.Gray)
      Button('取消')
        .height(40)
        .width('45%')
        .type(ButtonType.Normal)
        .backgroundColor(Color.White)
        .fontColor('#FF0A59F7')
        .onClick(() => {
          param.closeDialog!();
        })
    }
    .height(64)
    .width('100%')
    .padding(16)
    .alignItems(VerticalAlign.Center)
    .justifyContent(FlexAlign.SpaceAround)
  }
  .backgroundColor(Color.White)
  .width(356)
  .height(187)
  .borderRadius(20)
  .justifyContent(FlexAlign.SpaceAround)
}

@Builder
export function fileInfoDialogBuilder(param: DialogBuilderParam) {
  Column() {
    Stack({ alignContent: Alignment.TopEnd }) {
      // 关闭按钮
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Image($r("app.media.encapsulation_dialog_close_button"))
          .width(20)
          .height(20)
      }
      .backgroundColor('#fefefe')
      .width(20)
      .height(20)
      .margin({ left: 300 })
      .onClick(() => {
        param.closeDialog!();
      })
    }.margin({ top: 10 })

    Column({ space: 10 }) {
      Image(param.data.icon)
        .width(100)
        .height(100)
      Text(param.data.name)
        .fontSize(16)
      Text('文件类型：' + param.data.type)
        .fontSize(14)
      Text('文件大小：25kb')
        .fontSize(14)
      Text('更新日期：' + new Date().toString())
        .fontSize(10)
        .margin({ top: 20 })
    }
    .alignItems(HorizontalAlign.Center)
    .layoutWeight(1)
  }.width('100%')
  .height('40%')
  .backgroundColor(Color.White)
  .borderRadius({ topLeft: 20, topRight: 20 })
}
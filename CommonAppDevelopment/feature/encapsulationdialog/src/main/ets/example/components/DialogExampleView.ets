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

import { FileItem, FileType } from "../dto/FileItem";
import { MEMO_DATA } from "../dto/MockData";
import { ListExchangeCtrl } from "../util/ListExchangeCtrl";
import { DialogUtil } from "../../dialog/util/DialogUtil";
import {
  addFileDialogBuilder,
  deleteConfirmDialogBuilder,
  fileInfoDialogBuilder,
  siftFileDialogBuilder
} from "../builder/CustomBuilder";
import { DialogTypeEnum } from "../../dialog/enum/DialogTypeEnum";
import { window } from "@kit.ArkUI";
import { AppRouter } from "routermodule";

@Component
export struct DialogExampleView {
  @State siftFileType: FileType = FileType.UN_KNOWN;
  listScroll: Scroller = new Scroller();
  // 初始化列表数据
  @State fileList: FileItem[] = MEMO_DATA;
  // 列表项元素交换类
  @State listExchangeCtrl: ListExchangeCtrl<FileItem> = new ListExchangeCtrl();
  // 当前选定的列表项
  @State currentListItem: Object | undefined = undefined;
  // 初始化长按状态
  @State isLongPress: boolean = false;
  @State topHeight: number = 0;
  @StorageLink('avoidAreaTop') avoidAreaTop: number = 0;

  aboutToAppear(): void {
    DialogUtil.init(this.getUIContext());
    window.getLastWindow(getContext(), (err, windowClass) => {
      // 获取状态栏高度
      this.topHeight = windowClass.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM).topRect.height;
    })
    this.listExchangeCtrl.initData(this.fileList);
  }

  build() {
    Column() {
      Row() {
        Image($r("app.media.encapsulation_dialog_add"))
          .width($r("app.string.encapsulation_dialog_add_icon_size"))
          .height($r("app.string.encapsulation_dialog_add_icon_size"))
          .onClick(() => {
            this.addFile();
          })
        Blank()
        Text($r('app.string.encapsulation_dialog_title'))
          .fontSize($r("app.string.encapsulation_dialog_title_size"))
          .fontWeight(400)
          .fontColor(Color.Black)
        Blank()
        Image($r("app.media.encapsulation_dialog_sift"))
          .width($r("app.string.encapsulation_dialog_sift_icon_size"))
          .height($r("app.string.encapsulation_dialog_sift_icon_size"))
          .fillColor(this.siftFileType !== FileType.UN_KNOWN ? Color.Green : undefined)
          .onClick(() => {
            this.siftFile();
          })
      }
      .alignItems(VerticalAlign.Center)
      .height($r("app.string.encapsulation_dialog_title_bar_height"))
      .width($r("app.string.encapsulation_dialog_hundred_percent"))
      .justifyContent(FlexAlign.SpaceBetween)
      .backgroundColor($r('sys.color.comp_background_list_card'))
      .padding({
        left: $r("app.string.encapsulation_dialog_title_bar_padding"),
        right: $r("app.string.encapsulation_dialog_title_bar_padding")
      })
      .margin({ bottom: "24px" })


      List({ scroller: this.listScroll }) {
        ForEach(this.fileList, (item: FileItem, index: number) => {
          if (this.siftFileType === FileType.UN_KNOWN || this.siftFileType === item.type) {
            ListItem() {
              this.itemBuilder(item)
            }
            .id(item.name + index)
            .width("100%")
            .height("82px")
            .backgroundColor($r('sys.color.white'))
            .borderRadius("12px")
            .zIndex(this.currentListItem === item ? 2 : 1) // 层级属性
            .swipeAction({ end: this.defaultDeleteBuilder(item) }) // 用于设置ListItem的划出组件
            .transition(TransitionEffect.OPACITY)
            .attributeModifier(this.listExchangeCtrl.getModifier(item)) //动态设置组件的属性方法， 参数为属性修改器
            .gesture(
              // 以下组合手势为顺序识别，当长按手势事件未正常触发时，则不会出发拖动手势事件
              GestureGroup(GestureMode.Sequence,
                // 长按
                LongPressGesture()
                  .onAction((event: GestureEvent) => {
                    this.currentListItem = item;
                    this.isLongPress = true;
                    this.listExchangeCtrl.onLongPress(item);
                  }),
                // 拖动
                PanGesture()
                  .onActionUpdate((event: GestureEvent) => {
                    this.listExchangeCtrl.onMove(item, event.offsetY);
                  })
                  .onActionEnd((event: GestureEvent) => {
                    this.listExchangeCtrl.onDrop(item);
                    this.isLongPress = false;
                  })
              ).onCancel(() => {
                if (!this.isLongPress) {
                  return;
                }
                this.listExchangeCtrl.onDrop(item);
              }))
            .onClick(() => {
              this.showFileInfo(item);
            })
          }
        }, (item: FileItem, index) => item.name + index)
      }
      .padding({ left: "15px", right: "15px" })
      .width('100%')
      .layoutWeight(1)
    }.width('100%')
    .height('100%')
    .backgroundColor("#F5F7FA")
    .padding({ top: px2vp(this.avoidAreaTop) })
  }

  showFileInfo(item: FileItem) {
    // 打开筛选弹窗
    DialogUtil.showCustomDialog({
      builder: wrapBuilder(fileInfoDialogBuilder),
      dialogType: DialogTypeEnum.BOTTOM,
      dialogBuilderParam: {
        data: item
      }
    })
  }

  siftFile() {
    let siftFileDialogParam: Record<string, ESObject> = {
      'topHeight': this.topHeight,
      'siftType': this.siftFileType
    };
    // 打开筛选弹窗
    DialogUtil.showCustomDialog({
      builder: wrapBuilder(siftFileDialogBuilder),
      dialogType: DialogTypeEnum.TOP,
      dialogBuilderParam: {
        onConfirm: (isCloseDialog?: boolean, data?: ESObject) => {
          this.siftFileType = data;
        },
        data: siftFileDialogParam
      }
    });
  }

  addFile() {
    // 打开添加文件弹窗
    DialogUtil.showCustomDialog({
      builder: wrapBuilder(addFileDialogBuilder),
      dialogType: DialogTypeEnum.CENTER,
      dialogBuilderParam: {
        onConfirm: (isCloseDialog?: boolean, data?: ESObject) => {
          this.listExchangeCtrl.addItem(data as FileItem);
        }
      }
    });
  }

  @Builder
  itemBuilder(item: FileItem) {
    Row() {
      Image(item.icon)
        .width("50px")
        .height("50px")
        .objectFit(ImageFit.Cover)
        .draggable(false)// TODO：知识点：保持默认值true时，图片有默认拖拽效果，会影响Grid子组件拖拽判断，所以修改为false
        .margin({ left: "20px" })
      Column() {
        Text(item.name)
          .fontSize("15px")
          .fontWeight(400)

        Text()
          .fontSize("13px")
          .fontWeight(400)
          .fontColor("#8A9095")
          .margin({ top: "7px" })
      }.margin({ left: "15px" })
      .height("100%")
      .alignItems(HorizontalAlign.Start)

      Blank()
      Image($r("app.media.encapsulation_dialog_drawer"))
        .width(35)
        .height(35)
        .objectFit(ImageFit.Cover)
        .draggable(false) // TODO：知识点：保持默认值true时，图片有默认拖拽效果，会影响Grid子组件拖拽判断，所以修改为false
    }.width('100%')
    .height("100%")
  }

  /**
   * 删除按钮
   * @param item: 删除的列表项
   */
  @Builder
  defaultDeleteBuilder(item: FileItem) {
    Image($r("app.media.encapsulation_dialog_delete"))
      .width(30)
      .height(30)
      .objectFit(ImageFit.Cover)
      .margin({ right: 12 })
      .interpolation(ImageInterpolation.High)// 抗锯齿
      .id('delete_button')
      .onClick(() => {
        this.deleteFile(item);
      })
  }

  deleteFile(item: FileItem) {
    // 打开删除文件确认弹窗
    DialogUtil.showCustomDialog({
      builder: wrapBuilder(deleteConfirmDialogBuilder),
      dialogType: DialogTypeEnum.CENTER,
      dialogBuilderParam: {
        onConfirm: (isCloseDialog?: boolean, data?: ESObject) => {
          this.listExchangeCtrl.deleteItem(item);
        }
      }
    })
  }
}

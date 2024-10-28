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
 * 功能描述：拓展富文本组件文字选择菜单选项，增加额外功能按钮。
 *
 * 推荐场景：备忘录、短信等编辑文字场景
 *
 * 核心组件：
 * 1. RichEditor
 *
 * 实现步骤：
 * 1. 子组件中使用RichEditor富文本组件实现文本编辑功能。
 * 2. 使用富文本组件的editMenuOptions属性扩展文本选择菜单。
 * 3. 父组件传入需要新增的菜单选项，并在点击选项后获取到当前选项和当前选中的文本信息。
 * 
 */

import { CreateMenuCallback, MenuItemClickCallback } from '../model/SelectMenuOption';

@Component
export struct RichEditorComponent {
  controller: RichEditorController = new RichEditorController(); // 富文本控制器
  @Link selectMenu: string;
  @Link selectText: Array<RichEditorTextSpanResult | RichEditorImageSpanResult>;
  menuItemsContent: Array<TextMenuItem> = []; // 传入菜单数组
  private onCreatMenu?: CreateMenuCallback;
  private onMenuItemClick?: MenuItemClickCallback;

  // 初始化文本选择按钮
  initMenuOptions() {
    this.onCreatMenu = (textMenuItems: Array<TextMenuItem>) => {
      if (this.menuItemsContent) {
        // 循环遍历新增选项数组，传入RichEditor组件中
        this.menuItemsContent.forEach((value) => {
          textMenuItems.push(value);
        })
      }
      return textMenuItems;
    }
    this.onMenuItemClick = (textMenuItems: TextMenuItem, textRange: TextRange) => {
      // 传递当前选中的文本信息
      this.selectText = this.controller.getSpans({ start: textRange.start, end: textRange.end });
      // 传递当前选中的选项
      this.selectMenu = textMenuItems.content.toString();
      return true;
    }
    return false;
  }

  aboutToAppear(): void {
    this.initMenuOptions();
  }

  build() {
    RichEditor({ controller: this.controller })
      // TODO: 知识点：富文本组件使用editMenuOptions方法配置选中菜单
      // onCreateMenu对象实现按钮新增
      // onMenuItemClick对象配置各按钮对应的方法
      .editMenuOptions({
        onCreateMenu: this.onCreatMenu, onMenuItemClick: this.onMenuItemClick
      })// 在富文本组件渲染完成后修改文字大小等基础属性
      .onReady(() => {
        this.controller.setTypingStyle({
          fontWeight: 'medium',
          fontSize: $r('app.integer.select_text_menu_editor_fontsize')
        });
        this.controller.setCaretOffset(0);
      })
      .caretColor(Color.Black)
      .padding({
        left: $r('app.integer.select_text_menu_editor_margin_left'),
        right: $r('app.integer.select_text_menu_editor_margin_right'),
        top: $r('app.integer.select_text_menu_editor_margin_top')
      })
      .backgroundColor($r('app.color.select_text_menu_editor_background_color'))
      .width($r('app.string.select_text_menu_editor_width'))
      .height($r('app.string.select_text_menu_editor_height'))
  }
}
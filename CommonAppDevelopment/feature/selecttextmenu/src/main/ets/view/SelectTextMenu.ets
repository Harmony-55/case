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

import { RichEditorComponent } from '../component/RichEditorComponent';
import { promptAction } from '@kit.ArkUI';

@Component
export struct SelectTextMenuComponent {
  @Watch('selectMenuChange') @State selectMenu: string = ''; // 当前选中的按钮选项
  @State selectText: Array<RichEditorTextSpanResult | RichEditorImageSpanResult> = []; // 当前选中的文本内容
  // 将按钮对象TextMenuItem传入子组件
  menuItemsContent: Array<TextMenuItem> = [
    {
      content: $r('app.string.select_text_menu_search_menu'),
      id: TextMenuItemId.of('search'),
      icon: $r("app.media.select_menu_search")
    },
    {
      content: $r('app.string.select_text_menu_translate_menu'),
      id: TextMenuItemId.of('translate'),
      icon: $r("app.media.select_menu_translate")
    },
    {
      content: $r('app.string.select_text_menu_share_menu'),
      id: TextMenuItemId.of('share'),
      icon: $r("app.media.select_menu_share")
    },
  ];

  // 监听到选中按钮发生改变时触发相应方法
  selectMenuChange() {
    promptAction.showToast({
      message: $r('app.string.select_text_menu_tips')
    });
  }

  build() {
    Column() {
      RichEditorComponent({
        menuItemsContent: this.menuItemsContent,
        selectMenu: this.selectMenu,
        selectText: this.selectText
      })
    }
    .width($r('app.string.select_text_menu_body_width'))
    .height($r('app.string.select_text_menu_body_width'))
  }
}
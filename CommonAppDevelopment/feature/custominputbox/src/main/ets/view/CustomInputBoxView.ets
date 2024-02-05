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
 * 本例实现了对输入框样式的自定义。
 * 许多应用都有自定义输入框样式的需求，如某些支持语音输入的应用，通常希望输入框后面能够有语音图标，
 * 这里通过在TextInput组件前后添加Image组件实现了对输入框样式的自定义
 * 同时对TextInput与其父组件设置相同的背景色以使得整体更加协调
 */

@Component
struct CustomInputBox {
  controller: TextInputController = new TextInputController();

  // TODO 知识点：TextInput组件并不直接支持除PasswordIcon之外的图标，因此前后的图标样式需要通过Image组件实现
  build() {
    Flex({ direction: FlexDirection.Row, alignItems: ItemAlign.Center }) {
      Image($r("app.media.edit"))
        .width($r("app.integer.input_box_image_size"))
        .height($r("app.integer.input_box_image_size"))
      TextInput({
        placeholder: $r("app.string.input_box_placeholder"),
        controller: this.controller
      })// TODO 知识点 ：TextInput组件自带背景色，因此需要手动设置，以便与前后图标的背景色保持一致
        .backgroundColor($r("sys.color.ohos_id_color_sub_background"))
        .width($r("app.string.input_box_width"))
        .height($r("app.integer.input_box_height"))
        .placeholderFont({ size: $r("app.integer.input_box_placeholder_font_size") })
        .fontSize($r("app.integer.input_box_font_size"))
      Image($r("app.media.voice"))
        .width($r("app.integer.input_box_image_size"))
        .height($r("app.integer.input_box_image_size"))
    }
    .padding($r("app.integer.input_box_padding"))
    .borderRadius($r("app.integer.input_box_border_radius"))
    // TODO 知识点：手动设置背景色，与输入框背景色一致
    .backgroundColor($r("sys.color.ohos_id_color_sub_background"))
    .width($r("app.string.full_size"))
    .height($r("app.integer.input_box_height"))
  }
}

@Preview
@Component
export struct CustomInputBoxView {
  build() {
    Column() {
      CustomInputBox()
    }
    .padding($r("app.integer.page_padding"))
    .height($r("app.string.full_size"))
    .width($r("app.string.full_size"))
  }
}

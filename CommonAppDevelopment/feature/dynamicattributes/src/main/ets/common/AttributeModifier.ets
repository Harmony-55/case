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
export class MyButtonModifier implements AttributeModifier<ButtonAttribute> {
  applyNormalAttribute(instance: ButtonAttribute): void {
    instance.height(30);
    instance.width(90);
    instance.linearGradient({
      angle: 90,
      colors: [['#EE7600', 0.5], ['#FF4500', 1.0]]
    })
  }
}

export class MyTextModifier implements AttributeModifier<TextAttribute> {
  textType: number = 1;

  constructor(textType: number) {
    this.textType = textType;
  }

  applyNormalAttribute(instance: TextAttribute): void {
    if (this.textType == 1) {
      instance.fontSize(15);
      instance.fontColor('#FF4500');
      instance.fontWeight(FontWeight.Bolder);
    } else if (this.textType == 2) {
      instance.fontSize(17);
      instance.fontWeight(FontWeight.Bold);
      instance.fontColor($r('sys.color.ohos_id_counter_title_font_color'));
    } else if (this.textType == 3) {
      instance.fontColor(Color.Gray);
      instance.fontSize(15);
      instance.fontWeight(FontWeight.Normal);
    } else if (this.textType == 4) {
      instance.fontSize(12);
      instance.fontColor('#FF4500');
      instance.border({ width: 1, color: '#FF4500', radius: 0, style: BorderStyle.Solid });
      instance.margin({ right: 5 });
    }
  }
}



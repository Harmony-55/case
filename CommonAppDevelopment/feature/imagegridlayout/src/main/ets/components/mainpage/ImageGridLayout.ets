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
import { MultiGrid } from './MultiGrid';

// 图片属性的modifier类，便于用户扩展image相关的属性
class ImageModifier implements AttributeModifier<ImageAttribute> {
  private imageFit: ImageFit = ImageFit.Fill;
  private imageRenderMode: ImageRenderMode = ImageRenderMode.Original;

  constructor() {
  }

  applyNormalAttribute(instance: ImageAttribute): void {
    instance.objectFit(this.imageFit)
    instance.renderMode(this.imageRenderMode)
  }

  objectFit(fit: ImageFit): ImageModifier {
    this.imageFit = fit;
    return this;
  }

  renderMode(mode: ImageRenderMode): ImageModifier {
    this.imageRenderMode = mode;
    return this;
  }
}

/**
 * 功能描述: 本示例介绍使用Flex组件实现图片在不同个数情况下的布局效果(默认布局和自定义布局)。
 *
 * 推荐场景: 社交类应用
 *
 * 核心组件:
 * 1. Flex
 *
 * 实现步骤:
 * 1. 在自定义组件创建的回调里根据传入的col值决定布局方式，若参数col<=0为默认布局，若参数col>0为自定义布局（图片布局的列数=col），此部分逻辑会根据传入参数的不同走不同的逻辑。
 * 2. 布局主要是利用Flex的自适应能力及控制参数的变化来达到想要的布局效果。
 * 3. 为image组件指定特定的参数可实现AttributeModifier<ImageAttribute>的继承类，声明想要的属性并实现对应的方法。
 */
@Component
export struct ImageGridLayoutComponent {
  // 不同图片数量的图片集合
  private imageArray1: Resource[] = [$r("app.media.b")];
  private imageArray3: Resource[] = [$r("app.media.a"), $r("app.media.b"), $r("app.media.c")];
  private imageArray4: Resource[] = [$r("app.media.a"), $r("app.media.b"), $r("app.media.c"), $r("app.media.d")];
  private imageArray8: Resource[] = [$r("app.media.a"), $r("app.media.b"), $r("app.media.c"), $r("app.media.d"), $r("app.media.e"), $r("app.media.f"), $r("app.media.g"), $r("app.media.h")];
  private imageArray9: Resource[] = [$r("app.media.a"), $r("app.media.b"), $r("app.media.c"), $r("app.media.d"), $r("app.media.e"), $r("app.media.f"), $r("app.media.g"), $r("app.media.h"), $r("app.media.i")];
  private imageSet: Resource[][] = [this.imageArray1, this.imageArray3, this.imageArray4, this.imageArray8, this.imageArray9];
  private textArray: string[] = ['一张图片场景:', '三张图片场景:', '四张图片场景:', '八张图片场景:', '九张图片场景:'];
  // TODO：知识点：自定义组件中实现属性扩展
  private imageModifier: ImageModifier = new ImageModifier().objectFit(ImageFit.Fill)
    .renderMode(ImageRenderMode.Original)

  build() {
    Scroll() {
      Column() {
        // TODO：性能知识点：List、Grid、Swiper、以及WaterFlow组件，在超过2屏滚动的场景中，建议使用LazyForeach+组件复用提升滚动性能
        ForEach(this.imageSet, (item: Resource[], index: number) => {
          Text(this.textArray[index])
            .margin({ top: $r('app.float.imagegridlayout_text_margin'), bottom: $r('app.float.imagegridlayout_text_margin') })
          MultiGrid({ imageSource: item, modifier: this.imageModifier })
          Divider().margin({ top: $r('app.float.imagegridlayout_divider_margin') })
        })
      }.alignItems(HorizontalAlign.Start)
    }
    .padding($r('app.float.imagegridlayout_padding_20'))
    .width($r('app.string.imagegridlayout_width_100'))
    .height($r('app.string.imagegridlayout_height_100'))
  }
}
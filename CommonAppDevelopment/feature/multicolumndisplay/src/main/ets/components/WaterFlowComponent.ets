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
import { ProductInfo } from '../data/ProductDataFormat';
import { WaterFlowDataSource } from './WaterFlowDataSource';

/**
 * 功能描述：
 * 1. 瀑布流中，多段不同列数混合布局的数据可以正常显示
 *
 * 实现原理：
 * 1. 使用瀑布流组件，通过配置WaterFlowSections来配置列数，item数量，列间距，item高度等信息
 *
 * @param { ProductInfo[] } waterFlowData - 瀑布流数据
 * @param { WaterFlowSections } sections - 瀑布流分组配置信息
 */
@Component
export struct WaterFlowComponent {
  // -------------------对外暴露变量-----------------------
  // 瀑布流数据
  @Prop waterFlowData: ProductInfo[];
  // 瀑布流分组配置信息
  @State sections: WaterFlowSections = new WaterFlowSections();
  // --------------------私有属性----------------------------
  // 瀑布流数据
  @State listData: ProductInfo[] = this.waterFlowData;
  @State dataSource: WaterFlowDataSource = new WaterFlowDataSource(this.waterFlowData);
  // 瀑布流滚动控制器
  private scroller: Scroller = new Scroller();

  build() {
    WaterFlow({ scroller: this.scroller, sections: this.sections }) {
      LazyForEach(this.dataSource, (item: ProductInfo) => {
        FlowItem() {
          ReusableFlowItem({ listData: item })
        }
        .width($r('app.string.water_flow_item_width'))
      }, (item: ProductInfo) => JSON.stringify(item))
    }
    .cachedCount(5)
    .width($r('app.string.water_flow_section_width'))
    .height($r('app.string.water_flow_section_height'))
    .padding({
      left: $r('app.string.water_flow_section_padding'),
      right: $r('app.string.water_flow_section_padding')
    })
  }
}

/**
 * 瀑布流容器里的每一个元素
 * TODO:知识点：@Reusable标识自定义组件具备可复用的能力，它可以被添加到任意的自定义组件上。
 */
@Reusable
@Component
struct ReusableFlowItem {
  @State listData: ProductInfo =
    new ProductInfo(1, '', '', '');

  // 从复用缓存中加入到组件树之前调用，可在此处更新组件的状态变量以展示正确的内容
  aboutToReuse(params: Record<string, ProductInfo>) {
    this.listData = params.listData as ProductInfo;
  }

  @Builder
  listItem() {
    Column() {
      Image(this.listData.imageSrc)
        .objectFit(ImageFit.Contain)
        .width($r('app.string.water_flow_item_image_width'))

      Text(this.listData.name)
        .height($r('app.string.water_flow_item_text_height'))
        .fontSize($r('app.string.water_flow_item_text_font_size'))
        .fontColor($r('app.color.water_flow_section_item_name_font_color'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.None })
        .margin({
          top: $r('app.string.water_flow_item_text_margin_size'),
          bottom: $r('app.string.water_flow_item_text_margin_size')
        })

      Text(this.listData.description)
        .height($r('app.string.water_flow_item_describe_text_height'))
        .fontSize($r('app.string.water_flow_item_describe_text_font_size'))
        .fontColor($r('app.color.water_flow_section_item_description_font_color'))
        .lineHeight($r('app.string.water_flow_item_describe_text_line_height'))
    }
    .id(this.listData.id.toString())
    .alignItems(HorizontalAlign.Start)
    .margin({
      left: $r('app.string.water_flow_section_item_margin_left'),
      right: $r('app.string.water_flow_section_item_margin_right'),
      bottom: $r('app.string.water_flow_section_item_margin_bottom')
    })
  }

  build() {
    Column() {
      // 每九个为一组数据，每组数据第一个是图片，id除9的余数等于1，说明需要展示的是图片
      if (this.listData.id % 9 === 1) {
        Image(this.listData.imageSrc)
          .id(this.listData.id.toString())
          .borderRadius($r('app.string.water_flow_item_image_border_radius_size'))
      } else {
        this.listItem()
      }
    }
    .width($r('app.string.water_flow_item_container_width'))
    .borderRadius($r('app.string.water_flow_item_container_radius_size'))
    .shadow(ShadowStyle.OUTER_DEFAULT_SM)
  }
}
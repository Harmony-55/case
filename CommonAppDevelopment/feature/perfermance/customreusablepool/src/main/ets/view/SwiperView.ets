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

// 瀑布流中的轮播图
@Builder
export function SwiperBuilder(data: ESObject) {
  Swiper() {
    ForEach(data.images, (res: Resource) => {
      Image(res)
        .width($r('app.string.customreusablepool_percent_100'))
        .height($r('app.string.customreusablepool_percent_100'))
    })
  }
  .loop(false)
  .width($r('app.string.customreusablepool_percent_100'))
  .height($r('app.integer.customreusablepool_flow_swiper_height'))
  .nestedScroll(SwiperNestedScrollMode.SELF_FIRST)
}
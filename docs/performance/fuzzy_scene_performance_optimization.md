# 模糊场景性能优化

## 概述

模糊效果是一种常见的图像处理技术，它通过减弱图像细节，去除干扰，使焦点更加鲜明。如图1所示，模糊效果不仅能增强界面空间感，还能清晰区分元素层级，是图像处理领域中一项常用且重要的技术手段。但当这一效果融入动态变化，便催生了模糊动效。模糊动效被广泛应用于页面之间的转场、图像元素的缩放等需要突出内容或改变用户关注点的场景中。由于模糊算法需要对组件本身或其内容进行精细的像素级处理，当组件需要实时刷新时，这要求在极短的单个视频帧周期内完成模糊化处理。若组件同时还承担着繁重的动画渲染任务，则会进一步加剧计算资源的消耗，容易导致模糊效果处理时间不足，无法按时完成模糊动效，最终引发卡顿、丢帧等不良现象。因此，随着应用的广泛普及，模糊动效的性能优化愈发显得至关重要。鉴于系统为开发者提供的静态模糊和动态模糊两种动效能力，本文将以这两种模糊为例，帮助开发者更好地理解和优化模糊性能，从而有效减少应用中的卡顿和丢帧问题，提升用户体验。

图1 模糊效果图

![fuzzy_scene_performance_optimization_effect](./figures/fuzzy_scene_performance_optimization_effect.png)

## 使用场景

**静态模糊**：如果需要为静态图像提供模糊化效果，建议采用静态模糊。在@ohos.effectKit的Filter图像效果类中提供[blur](https://gitee.com/openharmony/docs/blob/master/zh-cn/application-dev/reference/apis-arkgraphics2d/js-apis-effectKit.md#blur)接口，可用于定义模糊半径，数值越大模糊效果越明显。

**动态模糊**：如果需要为组件提供动态模糊动效，且组件内容需要实时刷新和更改，则建议采用动态模糊。系统针对组件内容、背景的动态模糊提供了两种原子化服务：[backgroundBlurStyle](https://gitee.com/openharmony/docs/blob/master/zh-cn/application-dev/reference/apis-arkui/arkui-ts/ts-universal-attributes-background.md#backgroundblurstyle9)和[foregroundBlurStyle](https://gitee.com/openharmony/docs/blob/master/zh-cn/application-dev/reference/apis-arkui/arkui-ts/ts-universal-attributes-foreground-blur-style.md#foregroundblurstyle)。这两个方法不能指定模糊半径、提亮、饱和度、蒙版颜色等具体参数，只能调用底层将这些参数封装好的[模糊样式](https://gitee.com/openharmony/docs/blob/master/zh-cn/application-dev/reference/apis-arkui/arkui-ts/ts-appendix-enums.md#blurstyle9)来实现不同风格的模糊效果。同时系统也为开发者提供了能够自定义参数的[backgroundEffect](https://gitee.com/openharmony/docs/blob/master/zh-cn/application-dev/reference/apis-arkui/arkui-ts/ts-universal-attributes-background.md#backgroundeffect11)，可以对组件背景实现自定义模糊动效。如果只需要对组件进行简单的模糊处理，系统还提供了与静态模糊类似的简单方法[blur](https://gitee.com/openharmony/docs/blob/master/zh-cn/application-dev/reference/apis-arkui/arkui-ts/ts-universal-attributes-image-effect.md#blur)和[backdropBlur](https://gitee.com/openharmony/docs/blob/master/zh-cn/application-dev/reference/apis-arkui/arkui-ts/ts-universal-attributes-image-effect.md#backdropblur)，只需要定义模糊半径即可。

## 场景示例

下面以常见的转场和图片模糊的应用场景（全屏模态转场拉起一个图片设置模糊的模态页面)为例，通过进行静态模糊和动态模糊的对比，来分析正反例场景的性能差异。需要说明，由于静态模糊和动态模糊底层采用的算法不同，动态模糊blur和静态模糊blur设置的模糊半径数值并不等效。为了从效果一致性的维度来更准确的比较正反例性能差异，这里将正反例使用的模糊半径的数值尽可能的调整到类似的模糊效果来进行对比。动态模糊blur设置20，静态模糊blur设置1的图片模糊效果较为接近，作为本例中效果一致性较为近似的等效条件。

**反例：**

反例中使用动态模糊对图片进行模糊处理。通过直接对Image组件设置blur，为Image添加模糊效果。

```ts
@Entry
@Component
struct Index {
  @State isShowMotionBlur: boolean = false; // 是否显示全屏模态页面

  // 图片设置动态模糊的模态页面
  @Builder
  motionBlurBuilder() {
    Stack() {
      Image($r('app.media.startIcon'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Fill)
        .blur(20) // 添加动态模糊效果
      Button('close')
        .fontSize(20)
        .onClick(() => {
          this.isShowMotionBlur = false;
        })
    }
    .width('100%')
    .height('100%')
  }

  build() {
    Column({ space: 10 }) {
      Button('动态模糊')
        .onClick(() => {
          this.isShowMotionBlur = true;
        })
        .bindContentCover(this.isShowMotionBlur, this.motionBlurBuilder(), {
          modalTransition: ModalTransition.DEFAULT // 全屏模态转场类型。DEFAULT表示上下切换动画
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}
```

图2 反例效果图

![fuzzy_scene_performance_optimization_countere](./figures/fuzzy_scene_performance_optimization_countere.gif)

**正例：**

正例中使用静态模糊对图片进行模糊处理。主要步骤如下：

第一步，通过createPixelMap创建图片的PixelMap。

第二步，通过createEffect创建Filter实例。

第三步，通过Filter图像效果类中的blur，为Image添加模糊效果。

```ts
import image from "@ohos.multimedia.image"; // 导入图片处理模块
import effectKit from '@ohos.effectKit'; // 导入图像效果模块

@Entry
@Component
struct Index {
  @State isShowStaticBlur: boolean = false; // 是否显示全屏模态页面
  @State pixelMap: image.PixelMap | undefined = undefined; // PixelMap实例
  @State imgSource: image.ImageSource | undefined = undefined; // ImageSource实例

  // 静态模糊
  async staticBlur() {
    let context = getContext(this); // 获得当前Ability的Context
    let resourceMgr = context.resourceManager; // 获取resourceManager对象
    const fileData = await resourceMgr.getRawFileContent('startIcon.png'); // 获取rawfile目录下的图片
    let buffer: ArrayBuffer = fileData.buffer.slice(0); // 创建ArrayBuffer实例
    this.imgSource = image.createImageSource(buffer); // 创建图片源实例
    // 创建像素的属性
    let opts: image.InitializationOptions = {
      editable: true, // 是否可编辑
      pixelFormat: 3, // 像素格式。3表示RGBA_8888
      size: { // 创建图片大小
        height: 4,
        width: 6
      }
    };
    // 创建PixelMap
    await this.imgSource.createPixelMap(opts).then((pixelMap: image.PixelMap) => {
      const blurRadius = 1; // 模糊半径
      let headFilter = effectKit.createEffect(pixelMap); // 创建Filter实例
      if (headFilter !== null) {
        headFilter.blur(blurRadius); // 设置静态模糊。将模糊效果添加到效果链表中
        // 获取已添加链表效果的源图像的image.PixelMap
        headFilter.getEffectPixelMap().then((pixelMap: image.PixelMap) => {
          this.pixelMap = pixelMap;
        });
      }
    })
  }

  // 图片设置静态模糊的模态页面
  @Builder
  staticBlurBuilder() {
    Stack() {
      Image(this.pixelMap)
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Fill)
      Button('close')
        .fontSize(20)
        .onClick(() => {
          this.isShowStaticBlur = false;
        })
    }
    .width('100%')
    .height('100%')
  }

  build() {
    Column({ space: 10 }) {
      Button('静态模糊')
        .onClick(() => {
          this.isShowStaticBlur = true;
          // 设置静态模糊
          this.staticBlur();
        })
        .bindContentCover(this.isShowStaticBlur, this.staticBlurBuilder(), {
          modalTransition: ModalTransition.DEFAULT // 全屏模态转场类型。DEFAULT表示上下切换动画
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}
```

图3 正例效果图

![fuzzy_scene_performance_optimization_positive](./figures/fuzzy_scene_performance_optimization_positive.gif)

## 效果对比

下面是使用SmartPerf工具抓取点击按钮触发转场过程的trace来分析静态模糊和动态模糊场景下的性能差异。

图4 动态模糊转场平均渲染耗时

![fuzzy_scene_performance_optimization_motion_blur_trace](./figures/fuzzy_scene_performance_optimization_motion_blur_trace.png)

如图4所示，通过RenderFrame（执行GPU绘制）标签可以看出，动态模糊转场平均渲染耗时为5.68ms。

图5 静态模糊转场平均渲染耗时

![fuzzy_scene_performance_optimization_static_blur_trace](./figures/fuzzy_scene_performance_optimization_static_blur_trace.png)

如图5所示，通过RenderFrame标签可以看出，静态模糊转场平均渲染耗时为3.54ms。和动态模糊转场相比平均渲染耗时减少了约37%（性能耗时数据因应用场景、设备型号版本而异，以实测为准）。

由此可见，在模糊效果类似的条件下，静态模糊的性能要优于动态模糊。这源于底层实现机制的差异：静态模糊只需完成一次性的模糊处理，有效减轻了实时渲染的负担；而动态模糊则需要对每一帧进行连续的模糊计算，尽管在理想情况下能够营造出更为平滑和连贯的视觉过渡效果，但同时也显著增加了渲染的复杂度和资源消耗，若页面过于复杂，反而可能导致卡顿或丢帧现象的发生。

## 开发建议

- 对于组件背景和内容不需要实时刷新的场景，建议采用静态模糊，以加速页面渲染，减少卡顿与丢帧，优化用户体验。

- 对于组件背景和内容需要实时刷新，必须采用动态模糊的场景，可以通过图像下采样等方式优化性能，如将图像从1080P降至480P后再进行模糊处理，能有效缓解性能压力，提升应用流畅度与用户体验。

- 对于使用动态模糊的场景，当同时启用两个或更多动态模糊时，会显著增加页面渲染负担。建议开发者审慎评估每处动态模糊的必要性，并尽量避免在同一时刻使用多个动态模糊，以优化页面性能和用户体验。
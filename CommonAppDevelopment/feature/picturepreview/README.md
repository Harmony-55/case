# 图片缩放效果实现

### 介绍

本文借鉴于已有的模块[图片缩放效果实现](../imageviewer/README.md)思路，对于 边界处理、旋转、多图预览 做了对应处理，完善了多个图片预览功能。
图片预览在应用开发中是一种常见场景，在诸如QQ、微信、微博等应用中均被广泛使用。

**使用说明：**

1. 双指捏合对图片进行缩放
2. 双击图片进行图片的大小切换，在放大状态下，双击可恢复默认状态
3. 图片在放大模式下，滑动图片查看图片的对应位置
4. 点击切换图片底图颜色
5. 双指旋转对图片进行旋转

### 效果图预览

![demo](../../product/entry/src/main/resources/base/media/picturepreview_example.gif)

### 实现思路

1. 使用matrix实现图片的缩放。详情见[PicturePreviewImage.ets](./src/main/ets/component/PicturePreviewImage.ets)。
    ```typescript
    @State matrix: matrix4.Matrix4Transit = matrix4.identity().copy();
    Image(this.imageUrl)
        .transform(this.matrix)
    ```
2. 使用offset属性对图片进行偏移。详情见[PicturePreviewImage.ets](./src/main/ets/component/PicturePreviewImage.ets)。
    ```typescript
    @State imageOffsetInfo: OffsetModel = new OffsetModel(0, 0);
    Image(this.imageUrl)
        .offset({
            x: this.imageOffsetInfo.currentX,
            y: this.imageOffsetInfo.currentY
        })
    ```
3. Image的objectFit属性设置为Cover，锁定图片宽高比，并使其能够超出父组件边界显示。详情见[PicturePreviewImage.ets](./src/main/ets/component/PicturePreviewImage.ets)。
   ```typescript
   Image(this.imageUrl)
       .objectFit(ImageFit.Cover)
   ```
4. 提前计算图片信息，并通过Image的宽或高配合aspectRatio设置默认尺寸。详情见[PicturePreviewImage.ets](./src/main/ets/component/PicturePreviewImage.ets)。
   ```typescript
   Image(this.imageUrl)
      .width(this.fitWH === "width" ? $r("app.string.image_default_width") : undefined)
      .height(this.fitWH === "height" ? $r("app.string.image_default_height") : undefined)
      .aspectRatio(this.imageWHRatio)
      .onComplete((event) => {
          if (event) {
            let imageW = event.width;
            let imageH = event.height;
            let windowSize = windowSizeManager.get();
            // 图片宽高比
            this.imageWHRatio = imageW / imageH;
            // 图片默认大小
            this.imageDefaultSize = this.calcImageDefaultSize(this.imageWHRatio, windowSize);
            // 图片宽度 等于 视口宽度 则图片使用宽度适配 否则 使用 高度适配
            if (this.imageDefaultSize.width === windowSize.width) {
              this.imageWH = ImageWH.width;
            } else {
              this.imageWH = ImageWH.height;
            }
            /**
             * 1.5 的基本倍数上添加 撑满全屏需要多少倍数
             * 1.5 是初始化时候给的值
             *      在1.5上面加是为了让图片可以放的更大
             */
            this.imageScaleInfo.maxScaleValue += this.imageWH === ImageWH.width ?
              (windowSize.height / this.imageDefaultSize.height) :
              (windowSize.width / this.imageDefaultSize.width);
          }
     })
   ```
5. 通过滑动手势来处理图片位置和边界判定。详情见[PicturePreviewImage.ets](./src/main/ets/component/PicturePreviewImage.ets)。
   ```typescript
   Image(this.imageUrl)
      .gesture(
      GestureGroup(
        GestureMode.Exclusive,
        // TODO：知识点：滑动图片
        PanGesture({ fingers: 1 })// TODO：需求：默认大小下左右滑动应当是切换图片
          .onActionUpdate((event: GestureEvent) => {
            if (this.imageWH != ImageWH.default) {
              this.setCrossAxis(event)
              this.setPrincipalAxis(event);
            }
          })
          .onActionEnd((event: GestureEvent) => {
            this.imageOffsetInfo.stash();
            this.evaluateBound();
          })

      )
    )
   ```
6. 通过旋转手势来处理图片旋转方向。详情见[PicturePreviewImage.ets](./src/main/ets/component/PicturePreviewImage.ets)。
   ```typescript
   Image(this.imageUrl)
      .gesture(
      GestureGroup(
        GestureMode.Exclusive,
        // TODO：知识点：双指旋转图片
        RotationGesture({ angle: this.imageRotateInfo.startAngle })
          .onActionUpdate((event: GestureEvent) => {
            let angle = this.imageRotateInfo.lastRotate + event.angle
            if (event.angle > 0) {
              angle -= this.imageRotateInfo.startAngle;
            } else {
              angle += this.imageRotateInfo.startAngle;
            }
            this.matrix = matrix4.identity()
              .scale({
                x: this.imageScaleInfo.scaleValue,
                y: this.imageScaleInfo.scaleValue
              })
              .rotate({
                x: 0,
                y: 0,
                z: 1,
                angle: angle,
              }).copy();
            this.imageRotateInfo.currentRotate = angle;
          })
          .onActionEnd((event: GestureEvent) => {
            let rotate = simplestRotationQuarter(this.imageRotateInfo.currentRotate);
            runWithAnimation(() => {
              this.imageRotateInfo.currentRotate = rotate;
              this.matrix = matrix4.identity()
                .rotate({
                  x: 0,
                  y: 0,
                  z: 1,
                  angle: this.imageRotateInfo.currentRotate,
                }).copy();
              this.imageRotateInfo.stash();
              this.imageScaleInfo.reset();
              this.imageOffsetInfo.reset();
            })
          })

      )
    )
   ```

#### 高性能知识点

1. [数据懒加载](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V4/arkts-rendering-control-lazyforeach-0000001820879609-V4)
1. [组件复用](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-create-custom-components-0000001820999549#ZH-CN_TOPIC_0000001820999549__自定义组件的基本结构)

### 模块依赖

[动态路由模块](../routermodule/src/main/ets/router)

### 工程结构&模块类型

```
imageviewer                                     // har类型
|---constants                                   // 常量
|---model                                       // 模型层-自定义数据模型
|---utils                                       // 工具类
|---view                                        // 视图层-图片预览方案涉及的主要组件
|---|---ImageViewerView.ets                     // 视图层-入口
|---|---ImageItemView.ets                       // 视图层-单张图片的显示组件
```

### 其他

1. TODO：增强需求：限制位移边界
1. TODO：增强需求：多图切换

### 参考资料

1. [image](https://developer.harmonyos.com/cn/docs/documentation/doc-references-V2/ts-basic-components-image-0000001580026342-V2?catalogVersion=V2)
1. [gesture](https://developer.harmonyos.com/cn/docs/documentation/doc-references-V2/3_3_u624b_u52bf_u5904_u7406-0000001580185734-V2v)
1. [swiper](https://developer.harmonyos.com/cn/docs/documentation/doc-references-V2/ts-container-swiper-0000001630306301-V2)
1. [window](https://developer.harmonyos.com/cn/docs/documentation/doc-references-V2/js-apis-window-0000001630146157-V2)
1. [matrix4](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-matrix4-0000001820880769)
# XComponent手势案例

### 介绍
本示例主要介绍XComponent中的图片如何根据手势进行移动或缩放。其中图片使用Native Drawing进行绘制，手势变化通过注册DispatchTouchEvent触摸事件进行处理。

### 效果演示

![address_exchange](../../product/entry/src/main/resources/base/media/xcomponent_gesture.gif)

### 实现思路
1. XComponent组件绑定native的lib库。源码参考[XcomponentGesture.ets](./src/main/ets/pages/XcomponentGesture.ets)

   ```typescript
      XComponent({
        id: 'xcomponentGestureId',
        type: XComponentType.SURFACE,
        libraryname: 'xcomponentgesture'
      })
   ```

2. 注册DispatchTouchEvent触摸事件。源码参考[draw_bitmap.cpp的RegisterCallback方法](./src/main/cpp/draw_bitmap.cpp)

   ```c++
    // Callback must be initialized
    // TODO: 知识点，注册XComponent的手指触摸回调
    renderCallback_.DispatchTouchEvent = DispatchTouchEventCB;
    OH_NativeXComponent_RegisterCallback(nativeXComponent, &renderCallback_);
   ```

3. 使用Native Drawing进行绘制图片。源码参考[draw_bitmap.cpp的OnSurfaceCreatedCB方法](./src/main/cpp/draw_bitmap.cpp)

   ```c++
    // 初始化绘制区域及位置、大小
    render->InitDrawArea(width, height);
    render->SetStartPos(width / 2, height / 4);  // 设置绘图位置
    render->SetLen(height / 4);  // 设置绘图大小
    // 开始绘图
    render->DrawStar(0, 0);
   ```

3. 根据触摸的手指数以及各个手指的位置变化进行移动和捏合判断，根据新的位置及大小重新绘图。源码参考[draw_bitmap.cpp的DispatchTouchEvent方法](./src/main/cpp/draw_bitmap.cpp)

   ```c++   
   // 单指移动
   if (touchEvent_.numPoints == PAN_GESTURE) {
        DRAWING_LOGI(
          "Touchevent Info pan_gesture : x = %{public}f, y = %{public}f, screenx = %{public}f, screeny = "
          "%{public}f, type =%{public}d",
          touchEvent_.x, touchEvent_.y, touchEvent_.screenX, touchEvent_.screenY, touchEvent_.type);
        if (touchEvent_.type == OH_NATIVEXCOMPONENT_DOWN) {
          // 手指按下时，记录按下的坐标位置，设置手势为移动
          off_x[0] = touchEvent_.x;
          off_y[0] = touchEvent_.y;
          gestureType = PAN_GESTURE;
        } else if (touchEvent_.type == OH_NATIVEXCOMPONENT_MOVE) {
          if (gestureType != PAN_GESTURE) {
            DRAWING_LOGW("current gesture is not pan, return!");
            return;
          }
          int32_t ret;
          char idStr[OH_XCOMPONENT_ID_LEN_MAX + 1] = {};
          uint64_t idSize = OH_XCOMPONENT_ID_LEN_MAX + 1;
          ret = OH_NativeXComponent_GetXComponentId(component, idStr, &idSize);
          if (ret != OH_NATIVEXCOMPONENT_RESULT_SUCCESS) {
            return;
          }
          std::string id(idStr);
          DrawBitMap *render = DrawBitMap().GetInstance(id);
          if (render == nullptr) {
            DRAWING_LOGE("pan, render is null, return!");
            return;
          }
          // 手指移动时，将当前手指位置传入进行绘图
          bool bRet = render->DrawStar(touchEvent_.x, touchEvent_.y);
          if (bRet) {
            DRAWING_LOGI(
            "draw move success,: len_ =[%{public}lf], startX_ = %{public}lf, startY_ = %{public}lf",
            render->GetLen(), startX_, startY_);
          }
        }
    } else if (touchEvent_.numPoints == PIN_GESTURE) { // 双指捏合
        DRAWING_LOGI(
          "Touchevent Info pin_gesture : x = %{public}f, y = %{public}f, screenx = %{public}f, screeny = "
          "%{public}f, type =%{public}d, force = %{public}f",
          touchEvent_.x, touchEvent_.y, touchEvent_.screenX, touchEvent_.screenY, touchEvent_.type, touchEvent_.force);
        DRAWING_LOGI(
          "Touchevent Info pin_gesture : 0x = %{public}f, 0y = %{public}f, 1x = %{public}f, 1y = %{public}f",
          touchEvent_.touchPoints[0].x, touchEvent_.touchPoints[0].y, touchEvent_.touchPoints[1].x,
          touchEvent_.touchPoints[1].y);
        if (touchEvent_.type == OH_NATIVEXCOMPONENT_DOWN) {
          // 手指按下时，记录按下的坐标位置，设置手势为捏合
          off_x[0] = touchEvent_.touchPoints[0].x;
          off_y[0] = touchEvent_.touchPoints[0].y;
          off_x[1] = touchEvent_.touchPoints[1].x;
          off_y[1] = touchEvent_.touchPoints[1].y;
          gestureType = PIN_GESTURE;
        } else if (touchEvent_.type == OH_NATIVEXCOMPONENT_MOVE) {
          if (gestureType != PIN_GESTURE) {
            DRAWING_LOGW("current gesture is not pin, return!");
            return;
          }
          // 计算上一次两指之间坐标距离
          double last_distance_x = std::abs(off_x[1] - off_x[0]);
          double last_distance_y = std::abs(off_y[1] - off_y[0]);
          if (last_distance_x == 0 || last_distance_y == 0) {
            DRAWING_LOGW("last_distance is 0, return!");
            return;
          }
          DRAWING_LOGI("DispatchTouchEvent : last_distance_x = %{public}lf, last_distance_y = %{public}lf",
                 last_distance_x, last_distance_y);
          // 计算当前两指之间的坐标距离
          double current_distance_x = std::abs(touchEvent_.touchPoints[1].x - touchEvent_.touchPoints[0].x);
          double current_distance_y = std::abs(touchEvent_.touchPoints[1].y - touchEvent_.touchPoints[0].y);
          if (current_distance_x == 0 || current_distance_y == 0) {
            DRAWING_LOGW("current_distance is 0, return!");
            return;
          }
          DRAWING_LOGI("DispatchTouchEvent : current_distance_x = %{public}lf, current_distance_y = %{public}lf",
                 current_distance_x, current_distance_y);
          if (std::abs(current_distance_x - last_distance_x) < min_distance && std::abs(current_distance_y - last_distance_y) < min_distance) {
            DRAWING_LOGW("the distance is too short, return!");
            return;
          }
          // 计算横纵坐标距离前后比
          double ratio_x = current_distance_x / last_distance_x;
          double ratio_y = current_distance_y / last_distance_y;
          double ratio = 1;
          if (ratio_x > 1 && ratio_y > 1) {
            ratio = (ratio_x > ratio_y ? ratio_x : ratio_y);
          } else if (ratio_x < 1 && ratio_y < 1) {
            ratio = (ratio_x > ratio_y ? ratio_y : ratio_x);
          } else {
            ratio = (ratio_x + ratio_y) / 2;
          }
          DRAWING_LOGI("DispatchTouchEvent : ratio_x = %{public}lf, ratio_y = %{public}lf, ratio = %{public}lf",
                 ratio_x, ratio_y, ratio);
          int32_t ret;
          char idStr[OH_XCOMPONENT_ID_LEN_MAX + 1] = {};
          uint64_t idSize = OH_XCOMPONENT_ID_LEN_MAX + 1;
          ret = OH_NativeXComponent_GetXComponentId(component, idStr, &idSize);
          if (ret != OH_NATIVEXCOMPONENT_RESULT_SUCCESS) {
            return;
          }
          std::string id(idStr);
          DrawBitMap *render = DrawBitMap().GetInstance(id);
          if (render == nullptr) {
            DRAWING_LOGE("pin, render is null, return!");
            return;
          }
          // 手指移动时，根据双指前后距离比率进行绘制
          bool bRet = render->DrawStar(ratio);
          if (bRet == true) {
            DRAWING_LOGE("draw by ratio success, ratio = %{public}lf", ratio);
          }
          off_x[0] = touchEvent_.touchPoints[0].x;
          off_y[0] = touchEvent_.touchPoints[0].y;
          off_x[1] = touchEvent_.touchPoints[1].x;
          off_y[1] = touchEvent_.touchPoints[1].y; 
        }
    }
   ```

### 高性能知识点

**不涉及**

### 工程结构&模块类型

   ```
   xcomponentgesture                    // har类型
    ├──src/main
    │  ├──cpp                           // C++代码区
    │  │  ├──CMakeLists.txt             // CMake配置文件
    │  │  ├──napi_init.cpp              // Napi模块注册
    │  │  ├──common
    │  │  │  └──log_common.h            // 日志封装
    │  │  ├──plugin                     // 生命周期管理模块
    │  │  │  ├──plugin_manager.cpp
    │  │  │  └──plugin_manager.h
    │  │  ├──render                     // 绘图、渲染模块
    │  │  │  ├──draw_bitmap.cpp
    │  │  │  └──draw_bitmap.h
    │  ├──ets                           // ets代码区
    │  │  └──pages                      // 页面文件
    │  │     └──XcomponentGesture.ets   // 主界面
    |  ├──resources         			// 资源文件目录
                          
   ```

### 模块依赖

本实例依赖[动态路由模块](../../feature/routermodule)实现页面的动态加载。   
本实例依赖[har包-common库中日志打印模块](../../common/utils/src/main/ets/log/Logger.ets)进行日志打印。


### 参考资料

[Native XComponent](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/napi-xcomponent-guidelines-0000001775857186)

[NativeWindow开发指导](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/native-window-guidelines-0000001493584172-V2)  

[Drawing开发指导](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/drawing-guidelines-0000001544464057-V2)  
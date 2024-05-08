/*
 * Copyright (c) 2024 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 * http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

#include <aarch64-linux-ohos/bits/alltypes.h>
#include <bits/alltypes.h>
#include <GLES3/gl31.h>
#include <linux/bpf.h>
#include <unistd.h>
#include <native_drawing/drawing_font_collection.h>
#include <native_drawing/drawing_text_typography.h>
#include "../common/log_common.h"
#include "draw_bitmap.h"

// Surface创建时开始绘图
static void OnSurfaceCreatedCB(OH_NativeXComponent *component, void *window) {
    DRAWING_LOGI("OnSurfaceCreatedCB");
    if ((component == nullptr) || (window == nullptr)) {
        DRAWING_LOGE("OnSurfaceCreatedCB: component or window is null");
        return;
    }
    char idStr[OH_XCOMPONENT_ID_LEN_MAX + 1] = {'\0'};
    uint64_t idSize = OH_XCOMPONENT_ID_LEN_MAX + 1;
    if (OH_NativeXComponent_GetXComponentId(component, idStr, &idSize) != OH_NATIVEXCOMPONENT_RESULT_SUCCESS) {
        DRAWING_LOGE("OnSurfaceCreatedCB: Unable to get XComponent id");
        return;
    }
    std::string id(idStr);
    auto render = DrawBitMap::GetInstance(id);
    OHNativeWindow *nativeWindow = static_cast<OHNativeWindow *>(window);
    if (render == nullptr) {
        DRAWING_LOGE("OnSurfaceCreatedCB: render is nullptr");
        return;
    }
    // 设置 OHNativeWindow 实例
    render->SetNativeWindow(nativeWindow);

    uint64_t width;
    uint64_t height;
    int32_t xSize = OH_NativeXComponent_GetXComponentSize(component, window, &width, &height);
    if ((xSize == OH_NATIVEXCOMPONENT_RESULT_SUCCESS) && (render != nullptr)) {
        // 初始化绘制区域及位置、大小
        render->InitDrawArea(width, height);
        render->SetStartPos(width / 2, height / 4); // 设置绘图位置
        render->SetLen(height / 4);                 // 设置绘图大小
        // 开始绘图
        render->DrawStar(0, 0);
        DRAWING_LOGI(
            "OnSurfaceCreatedCB, DrawPath executed, height = %{public}llu, width = %{public}llu, startX = %{public}lf,"
            "startY = %{public}lf",
            height, width, render->startX_, render->startY_);
    }
}

// 监听 surfaceID 变化
static void OnSurfaceChangedCB(OH_NativeXComponent *component, void *window) {
    DRAWING_LOGI("OnSurfaceChangedCB");
    int32_t ret;
    char idStr[OH_XCOMPONENT_ID_LEN_MAX + 1] = {};
    uint64_t idSize = OH_XCOMPONENT_ID_LEN_MAX + 1;
    ret = OH_NativeXComponent_GetXComponentId(component, idStr, &idSize);
    if (ret != OH_NATIVEXCOMPONENT_RESULT_SUCCESS) {
        return;
    }
    std::string id(idStr);
    DrawBitMap *render = DrawBitMap().GetInstance(id);
    if (render != nullptr) {
        uint64_t width;
        uint64_t height;
        int32_t xSize = OH_NativeXComponent_GetXComponentSize(component, window, &width, &height);
        OHNativeWindow *nativeWindow = static_cast<OHNativeWindow *>(window);
        render->SetNativeWindow(nativeWindow);
        render->InitDrawArea(width, height);
    } else {
        DRAWING_LOGE("OnSurfaceChangedCB, render is nullptr");
    }
}

// 监听 surfaceID 销毁
static void OnSurfaceDestroyedCB(OH_NativeXComponent *component, void *window) {
    DRAWING_LOGI("OnSurfaceDestroyedCB");
    if ((component == nullptr) || (window == nullptr)) {
        DRAWING_LOGE("OnSurfaceDestroyedCB: component or window is null");
        return;
    }
    char idStr[OH_XCOMPONENT_ID_LEN_MAX + 1] = {'\0'};
    uint64_t idSize = OH_XCOMPONENT_ID_LEN_MAX + 1;
    if (OH_NativeXComponent_GetXComponentId(component, idStr, &idSize) != OH_NATIVEXCOMPONENT_RESULT_SUCCESS) {
        DRAWING_LOGE("OnSurfaceDestroyedCB: Unable to get XComponent id");
        return;
    }
}

// 监听触摸变化
static void DispatchTouchEventCB(OH_NativeXComponent *component, void *window) {
    DRAWING_LOGI("DispatchTouchEventCB");
    int32_t ret;
    char idStr[OH_XCOMPONENT_ID_LEN_MAX + 1] = {};
    uint64_t idSize = OH_XCOMPONENT_ID_LEN_MAX + 1;
    ret = OH_NativeXComponent_GetXComponentId(component, idStr, &idSize);
    if (ret != OH_NATIVEXCOMPONENT_RESULT_SUCCESS) {
        return;
    }

    std::string id(idStr);
    DrawBitMap *render = DrawBitMap().GetInstance(id);
    if (render != nullptr) {
        render->DispatchTouchEvent(component, window);
    } else {
        DRAWING_LOGE("render is nullptr");
    }
}

static std::unordered_map<std::string, DrawBitMap *> g_instance;

// 初始化绘制区域及并定义图片大小区间
void DrawBitMap::InitDrawArea(uint64_t width, uint64_t height) {
    width_ = width;
    height_ = height;
    max_len = height / 2;
    min_len = height / 16;
}

// 设置绘图位置
void DrawBitMap::SetStartPos(double startX, double startY) {
    startX_ = startX;
    startY_ = startY;
}

void DrawBitMap::SetLen(double len) { len_ = len; }

double DrawBitMap::GetLen() { return len_; }

void DrawBitMap::SetNativeWindow(OHNativeWindow *nativeWindow) { nativeWindow_ = nativeWindow; }

// 准备绘制，获取内存地址
void DrawBitMap::Prepare() {
    if (nativeWindow_ == nullptr) {
        DRAWING_LOGE("nativeWindow_ is nullptr");
        return;
    }
    // 这里的nativeWindow是从上一步骤中的回调函数中获得的
    // 通过 OH_NativeWindow_NativeWindowRequestBuffer 获取 OHNativeWindowBuffer 实例
    int ret = OH_NativeWindow_NativeWindowRequestBuffer(nativeWindow_, &buffer_, &fenceFd_);
    DRAWING_LOGI("request buffer ret = %{public}d", ret);
    // 通过 OH_NativeWindow_GetBufferHandleFromNative 获取 buffer 的 handle
    bufferHandle_ = OH_NativeWindow_GetBufferHandleFromNative(buffer_);
    // 使用系统mmap接口拿到bufferHandle的内存虚拟地址
    mappedAddr_ = static_cast<uint32_t *>(
        mmap(bufferHandle_->virAddr, bufferHandle_->size, PROT_READ | PROT_WRITE, MAP_SHARED, bufferHandle_->fd, 0));
    if (mappedAddr_ == MAP_FAILED) {
        DRAWING_LOGE("mmap failed");
    }
}

// 创建图片
void DrawBitMap::Create() {
    uint32_t width = static_cast<uint32_t>(bufferHandle_->stride / 4);
    // 创建一个bitmap对象
    cBitmap_ = OH_Drawing_BitmapCreate();
    // 定义bitmap的像素格式
    OH_Drawing_BitmapFormat cFormat{COLOR_FORMAT_RGBA_8888, ALPHA_FORMAT_OPAQUE};
    // 构造对应格式的bitmap
    OH_Drawing_BitmapBuild(cBitmap_, width, height_, &cFormat);

    // 创建一个canvas对象
    cCanvas_ = OH_Drawing_CanvasCreate();
    // 将画布与bitmap绑定，画布画的内容会输出到绑定的bitmap内存中
    OH_Drawing_CanvasBind(cCanvas_, cBitmap_);
    // 使用白色清除画布内容
    OH_Drawing_CanvasClear(cCanvas_, OH_Drawing_ColorSetArgb(0xFF, 0xFF, 0xFF, 0xFF));
}

// 构造Path形状
void DrawBitMap::ConstructPath() {
    DRAWING_LOGI("start draw : len_ = %{public}lf, startX_ = %{public}lf, startY_ = %{public}lf", len_, startX_,
                 startY_);
    float dX = startX_ - len_ * std::sin(18.0f);
    float dY = startY_ + len_ * std::cos(18.0f);
    float cX = startX_ + len_ * std::sin(18.0f);
    float cY = dY;
    float bX = startX_ + (len_ / 2.0);
    float bY = startY_ + std::sqrt((cX - dX) * (cX - dX) + (len_ / 2.0) * (len_ / 2.0));
    float eX = startX_ - (len_ / 2.0);
    float eY = bY;
    // 创建一个path对象，然后使用接口连接成一个五角星形状
    cPath_ = OH_Drawing_PathCreate();
    // 指定path的起始位置
    OH_Drawing_PathMoveTo(cPath_, startX_, startY_);
    // 用直线连接到目标点
    OH_Drawing_PathLineTo(cPath_, bX, bY);
    OH_Drawing_PathLineTo(cPath_, cX, cY);
    OH_Drawing_PathLineTo(cPath_, dX, dY);
    OH_Drawing_PathLineTo(cPath_, eX, eY);
    // 闭合形状，path绘制完毕
    OH_Drawing_PathClose(cPath_);
}

// 设置画笔和画刷样式
void DrawBitMap::SetPenAndBrush() {
    constexpr float penWidth = 10.0f; // pen width 10
    // 创建一个画笔Pen对象，Pen对象用于形状的边框线绘制
    cPen_ = OH_Drawing_PenCreate();
    OH_Drawing_PenSetAntiAlias(cPen_, true);
    OH_Drawing_PenSetColor(cPen_, OH_Drawing_ColorSetArgb(0xFF, 0xFF, 0x00, 0x00));
    OH_Drawing_PenSetWidth(cPen_, penWidth);
    OH_Drawing_PenSetJoin(cPen_, LINE_ROUND_JOIN);
    // 将Pen画笔设置到canvas中
    OH_Drawing_CanvasAttachPen(cCanvas_, cPen_);

    // 创建一个画刷Brush对象，Brush对象用于形状的填充
    cBrush_ = OH_Drawing_BrushCreate();
    OH_Drawing_BrushSetColor(cBrush_, OH_Drawing_ColorSetArgb(0xFF, 0x00, 0xFF, 0x00));

    // 将Brush画刷设置到canvas中
    OH_Drawing_CanvasAttachBrush(cCanvas_, cBrush_);
}

// 绘制Path形状
void DrawBitMap::DrawPath() {
    // 在画布上画path的形状，五角星的边框样式为pen设置，颜色填充为Brush设置
    OH_Drawing_CanvasDrawPath(cCanvas_, cPath_);
}


// 显示图片
void DrawBitMap::DisPlay() {
    // 画完后获取像素地址，地址指向的内存包含画布画的像素数据
    void *bitmapAddr = OH_Drawing_BitmapGetPixels(cBitmap_);
    uint32_t *value = static_cast<uint32_t *>(bitmapAddr);

    uint32_t *pixel = static_cast<uint32_t *>(mappedAddr_); // 使用mmap获取到的地址来访问内存
    if (pixel == nullptr) {
        DRAWING_LOGE("pixel is null");
        return;
    }
    if (value == nullptr) {
        DRAWING_LOGE("value is null");
        return;
    }
    uint32_t width = static_cast<uint32_t>(bufferHandle_->stride / 4);
    for (uint32_t x = 0; x < width; x++) {
        for (uint32_t y = 0; y < height_; y++) {
            *pixel++ = *value++;
        }
    }
    // 设置刷新区域，如果Region中的Rect为nullptr,或者rectNumber为0，则认为OHNativeWindowBuffer全部有内容更改。
    Region region{nullptr, 0};
    // 通过OH_NativeWindow_NativeWindowFlushBuffer 提交给消费者使用，例如：显示在屏幕上。
    OH_NativeWindow_NativeWindowFlushBuffer(nativeWindow_, buffer_, fenceFd_, region);
    // 内存使用完记得去掉内存映射
    int result = munmap(mappedAddr_, bufferHandle_->size);
    if (result == -1) {
        DRAWING_LOGE("munmap failed!");
    }
}

// 销毁创建的对象
void DrawBitMap::Destroy() {
    if (cBrush_ != nullptr) {
        OH_Drawing_BrushDestroy(cBrush_);
        cBrush_ = nullptr;
    }
    if (cPen_ != nullptr) {
        OH_Drawing_PenDestroy(cPen_);
        cPen_ = nullptr;
    }
    if (cPath_ != nullptr) {
        OH_Drawing_PathDestroy(cPath_);
        cPath_ = nullptr;
    }
    // 销毁canvas对象
    if (cCanvas_ != nullptr) {
        OH_Drawing_CanvasDestroy(cCanvas_);
        cCanvas_ = nullptr;
    }
    // 销毁bitmap对象
    if (cBitmap_ != nullptr) {
        OH_Drawing_BitmapDestroy(cBitmap_);
        cBitmap_ = nullptr;
    }
}

/**
 * 根据手势移动位置进行绘图
 * @param panX 当前手指X轴位置
 * @param panY 当前手指Y轴位置
 * @return
 */
bool DrawBitMap::DrawStar(double panX, double panY) {
    // 手指移动，重新计算绘图开始位置
    startX_ += panX;
    startX_ -= off_x[0];
    startY_ += panY;
    startY_ -= off_y[0];
    // 增加判断，避免绘制到屏幕外面
    if (startX_ < len_ / 2) {
        startX_ = len_ / 2;
    } else if (startX_ > (width_ - len_ / 2)) {
        startX_ = width_ - len_ / 2;
    }
    if (startY_ < 0) {
        startY_ = 0;
    } else if (startY_ > height_ - len_ - len_ * std::cos(18.0f)) {
        startY_ = height_ - len_ - len_ * std::cos(18.0f);
    }
    // 开始绘图
    Prepare();
    Create();
    ConstructPath();
    SetPenAndBrush();
    DrawPath();
    DisPlay();
    Destroy();
    // 绘图完毕，更新手指按下位置
    off_x[0] = panX;
    off_y[0] = panY;
    return true;
}

/**
 * 根据缩放比率进行绘图
 * @param ratio 缩放比率
 * @return
 */
bool DrawBitMap::DrawStar(double ratio) {
    double tmpLen = len_ * ratio;
    if (tmpLen > max_len || tmpLen < min_len) {
        DRAWING_LOGW("the ratio is not in range, ratio = %{public}lf", ratio);
        return false;
    }
    len_ = tmpLen;
    // 开始绘图
    Prepare();
    Create();
    ConstructPath();
    SetPenAndBrush();
    DrawPath();
    DisPlay();
    Destroy();
    return true;
}

/**
 * 监听手势变化
 */
void DrawBitMap::DispatchTouchEvent(OH_NativeXComponent *component, void *window) {

    int32_t ret = OH_NativeXComponent_GetTouchEvent(component, window, &touchEvent_);
    // 手指抬起时，重新初始化手势
    if (touchEvent_.type == OH_NATIVEXCOMPONENT_UP || touchEvent_.type == OH_NATIVEXCOMPONENT_CANCEL) {
        gestureType = UNKNOWN_GESTURE;
        DRAWING_LOGI("Touchevent type : %{public}d, return!", touchEvent_.type);
        usleep(1000000);
        return;
    }
    // TODO: 知识点：根据touchEvent_.numPoints的数值为来判断时捏合还是移动。单指移动，双指捏合
    if (ret == OH_NATIVEXCOMPONENT_RESULT_SUCCESS) {
        // 单指移动
        if (touchEvent_.numPoints == PAN_GESTURE) {
            DRAWING_LOGI(
                "Touchevent Info pan_gesture : x = %{public}f, y = %{public}f, screenx = %{public}f, screeny = "
                "%{public}f, type = %{public}d, force = %{public}f",
                touchEvent_.x, touchEvent_.y, touchEvent_.screenX, touchEvent_.screenY, touchEvent_.type,
                touchEvent_.force);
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
                touchEvent_.x, touchEvent_.y, touchEvent_.screenX, touchEvent_.screenY, touchEvent_.type,
                touchEvent_.force);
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
                if (std::abs(current_distance_x - last_distance_x) < min_distance &&
                    std::abs(current_distance_y - last_distance_y) < min_distance) {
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
    } else {
        DRAWING_LOGE("Touch fail");
    }
}

DrawBitMap::~DrawBitMap() {
    DRAWING_LOGI("begin DrawBitMap::~DrawBitMap()");
    Destroy();
    buffer_ = nullptr;
    bufferHandle_ = nullptr;
    nativeWindow_ = nullptr;
    mappedAddr_ = nullptr;
}

void DrawBitMap::Release(std::string &id) {
    DrawBitMap *render = DrawBitMap::GetInstance(id);
    if (render != nullptr) {
        DRAWING_LOGE("Release: DrawBitMap");
        delete render;
        render = nullptr;
        g_instance.erase(g_instance.find(id));
    }
}

void DrawBitMap::Export(napi_env env, napi_value exports) {
    if ((env == nullptr) || (exports == nullptr)) {
        DRAWING_LOGE("Export: env or exports is null");
        return;
    }
}

void DrawBitMap::RegisterCallback(OH_NativeXComponent *nativeXComponent) {
    DRAWING_LOGI("register callback");
    // Callback must be initialized
    renderCallback_.OnSurfaceCreated = OnSurfaceCreatedCB;
    renderCallback_.OnSurfaceChanged = OnSurfaceChangedCB;
    renderCallback_.OnSurfaceDestroyed = OnSurfaceDestroyedCB;
    // TODO: 知识点，注册XComponent的手指触摸回调
    renderCallback_.DispatchTouchEvent = DispatchTouchEventCB;
    OH_NativeXComponent_RegisterCallback(nativeXComponent, &renderCallback_);
}

DrawBitMap *DrawBitMap::GetInstance(std::string &id) {
    if (g_instance.find(id) == g_instance.end()) {
        DrawBitMap *render = new DrawBitMap(id);
        g_instance[id] = render;
        return render;
    } else {
        return g_instance[id];
    }
}

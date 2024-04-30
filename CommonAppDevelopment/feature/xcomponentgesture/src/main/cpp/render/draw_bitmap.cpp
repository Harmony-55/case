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
#include <native_drawing/drawing_font_collection.h>
#include <native_drawing/drawing_text_typography.h>
#include <unistd.h>
#include "../common/log_common.h"
#include "draw_bitmap.h"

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
    render->SetNativeWindow(nativeWindow);

    uint64_t width;
    uint64_t height;
    int32_t xSize = OH_NativeXComponent_GetXComponentSize(component, window, &width, &height);
    if ((xSize == OH_NATIVEXCOMPONENT_RESULT_SUCCESS) && (render != nullptr)) {
        render->InitDrawArea(width, height);
    }
    // TODO: lhm 初始化绘制
    if (render != nullptr) {
        DRAWING_LOGE("lhm OnSurfaceCreatedCB begin， %{public}llu %{public}llu", height, width);
        render->SetStartPos(width / 2, height / 4);
        // render->SetStartPos(width / 2, 0);
        render->SetLen(height / 4);
        render->Prepare();
        render->Create();
        render->ConstructPath();
        render->SetPenAndBrush();
        render->DrawPath();
        render->DisPlay();
        render->Destroy();
        DRAWING_LOGI("DrawPath executed");
    } else {
        DRAWING_LOGE("render is nullptr");
    }
}

static void OnSurfaceDestroyedCB(OH_NativeXComponent *component, void *window) {
    DRAWING_LOGI("OnSurfaceDestroyedCB");
   // return;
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
    std::string id(idStr);
    DrawBitMap::Release(id);
}

static void DispatchTouchEventCB(OH_NativeXComponent *component, void *window) {
     return;
    DRAWING_LOGI("lhm DispatchTouchEventCB");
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

void DrawBitMap::InitDrawArea(uint64_t width, uint64_t height) {
    width_ = width;
    height_ = height;
    max_len = height / 2;
    min_len = height / 16;
}

void DrawBitMap::SetStartPos(double startX, double startY) {
    startX_ = startX;
    startY_ = startY;
}

void DrawBitMap::SetLen(double len) { len_ = len; }

double DrawBitMap::GetLen() { return len_; }

uint64_t DrawBitMap::GetHeight() { return height_; }

uint64_t DrawBitMap::GetWidth() { return width_; }

void DrawBitMap::SetNativeWindow(OHNativeWindow *nativeWindow) { nativeWindow_ = nativeWindow; }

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

void DrawBitMap::DrawStar() {
    int32_t code = SET_BUFFER_GEOMETRY;
    int32_t ret = OH_NativeWindow_NativeWindowHandleOpt(nativeWindow_, code, width_, height_);
    code = SET_STRIDE;
    int32_t stride = 0x8;
    ret = OH_NativeWindow_NativeWindowHandleOpt(nativeWindow_, code, stride);
}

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

void DrawBitMap::ConstructPath() {
    DRAWING_LOGE("lhm start draw : len_ = %{public}lf, startX_ = %{public}lf, startY_ = %{public}lf", len_, startX_,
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

void DrawBitMap::DrawPath() {
    // 在画布上画path的形状，五角星的边框样式为pen设置，颜色填充为Brush设置
    OH_Drawing_CanvasDrawPath(cCanvas_, cPath_);
}

void DrawBitMap::DrawText() {
    // 选择从左到右/左对齐等排版属性
    OH_Drawing_TypographyStyle *typoStyle = OH_Drawing_CreateTypographyStyle();
    OH_Drawing_SetTypographyTextDirection(typoStyle, TEXT_DIRECTION_LTR);
    OH_Drawing_SetTypographyTextAlign(typoStyle, TEXT_ALIGN_JUSTIFY);

    // TEXT_ALIGN_JUSTIFY
    // 设置文字颜色，例如黑色
    OH_Drawing_TextStyle *txtStyle = OH_Drawing_CreateTextStyle();
    OH_Drawing_SetTextStyleColor(txtStyle, OH_Drawing_ColorSetArgb(0xFF, 0x00, 0x00, 0x00));
    // 设置文字大小、字重等属性
    double fontSize = width_ / 15;
    OH_Drawing_SetTextStyleFontSize(txtStyle, fontSize);
    OH_Drawing_SetTextStyleFontWeight(txtStyle, FONT_WEIGHT_400);
    OH_Drawing_SetTextStyleBaseLine(txtStyle, TEXT_BASELINE_ALPHABETIC);
    OH_Drawing_SetTextStyleFontHeight(txtStyle, 1);
    // 设置字体类型等
    const char *fontFamilies[] = {"Roboto"};
    OH_Drawing_SetTextStyleFontFamilies(txtStyle, 1, fontFamilies);
    OH_Drawing_SetTextStyleFontStyle(txtStyle, FONT_STYLE_NORMAL);
    OH_Drawing_SetTextStyleLocale(txtStyle, "en");
    OH_Drawing_TypographyCreate *handler =
        OH_Drawing_CreateTypographyHandler(typoStyle, OH_Drawing_CreateFontCollection());
    OH_Drawing_TypographyHandlerPushTextStyle(handler, txtStyle);
    // 设置文字内容
    const char *text = "Hello World Drawing\n";
    OH_Drawing_TypographyHandlerAddText(handler, text);
    OH_Drawing_TypographyHandlerPopTextStyle(handler);
    OH_Drawing_Typography *typography = OH_Drawing_CreateTypography(handler);
    // 设置页面最大宽度
    double maxWidth = width_;
    OH_Drawing_TypographyLayout(typography, maxWidth);
    // 设置文本在画布上绘制的起始位置
    double position[2] = {width_ / 5.0, height_ / 2.0};
    // 将文本绘制到画布上
    OH_Drawing_TypographyPaint(typography, cCanvas_, position[0], position[1]);
}

void DrawBitMap::DispatchTouchEvent(OH_NativeXComponent *component, void *window) {
    return;
    int32_t ret = OH_NativeXComponent_GetTouchEvent(component, window, &touchEvent_);
    if (touchEvent_.type == OH_NATIVEXCOMPONENT_UP || touchEvent_.type == OH_NATIVEXCOMPONENT_CANCEL) {
        DRAWING_LOGE("lhm Touchevent type : %{public}d, return!", touchEvent_.type);
        usleep(1000000);
        return;
    }
    // return;
    if (ret == OH_NATIVEXCOMPONENT_RESULT_SUCCESS) {
        // TODO: 知识点：根据手指按下跟移动，重新计算绘图开始位置
        if (touchEvent_.numPoints == 1) {
            DRAWING_LOGE("lhm Touchevent Info 1 : x = %{public}f, y = %{public}f screenx = %{public}f, screeny = "
                         "%{public}f, type =%{public}d ",
                         touchEvent_.x, touchEvent_.y, touchEvent_.screenX, touchEvent_.screenY, touchEvent_.type);
            if (touchEvent_.type == OH_NATIVEXCOMPONENT_DOWN) {
                // 手指按下时，记录按下的坐标位置
                off_x[0] = touchEvent_.x;
                off_y[0] = touchEvent_.y;
                // usleep(300000);
                gestureType = PAN_GESTURE;
            } else if (touchEvent_.type == OH_NATIVEXCOMPONENT_MOVE) {
                if (gestureType != PAN_GESTURE) {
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
                // 手指移动，重新计算绘图开始位置
                startX_ += touchEvent_.x;
                startX_ -= off_x[0];
                startY_ += touchEvent_.y;
                startY_ -= off_y[0];

                if (startX_ < render->GetLen() / 2) {
                    startX_ = render->GetLen() / 2;
                } else if (startX_ > (render->GetWidth() - render->GetLen() / 2)) {
                    startX_ = render->GetWidth() - render->GetLen() / 2;
                }
                if (startY_ < 0) {
                    startY_ = 0;
                } else if (startY_ > render->GetHeight() - render->GetLen() - render->GetLen() * std::cos(18.0f)) {
                    startY_ = render->GetHeight() - render->GetLen() - render->GetLen() * std::cos(18.0f);
                }
                DRAWING_LOGE(
                    "lhm Touchevent draw 1 : len_ =[%{public}lf], startX_ = %{public}lf, startY_ = %{public}lf", len_,
                    startX_, startY_);
                if (render != nullptr) {
                    render->startX_ = startX_;
                    render->startY_ = startY_;
                    render->Prepare();
                    render->Create();
                    render->ConstructPath();
                    render->SetPenAndBrush();
                    render->DrawPath();
                    render->DisPlay();
                    render->Destroy();
                    DRAWING_LOGI("DrawText executed");
                } else {
                    DRAWING_LOGE("render is nullptr");
                }
                // 绘图完毕，更新手指按下位置
                off_x[0] = touchEvent_.x;
                off_y[0] = touchEvent_.y;
            }
        } else if (touchEvent_.numPoints == 2) { // 双指捏合
            DRAWING_LOGE("lhm Touchevent Info 2 : x = %{public}f, y = %{public}f screenx = %{public}f, screeny = "
                         "%{public}f, type =%{public}d ",
                         touchEvent_.x, touchEvent_.y, touchEvent_.screenX, touchEvent_.screenY, touchEvent_.type);
            DRAWING_LOGE("lhm Touchevent Info 2 : 0x = %{public}f, 0y = %{public}f  1x = %{public}f, 1y = %{public}f ",
                         touchEvent_.touchPoints[0].x, touchEvent_.touchPoints[0].y, touchEvent_.touchPoints[1].x,
                         touchEvent_.touchPoints[1].y);
            if (touchEvent_.type == OH_NATIVEXCOMPONENT_DOWN) {
                // 手指按下时，记录按下的坐标位置
                off_x[0] = touchEvent_.touchPoints[0].x;
                off_y[0] = touchEvent_.touchPoints[0].y;
                off_x[1] = touchEvent_.touchPoints[1].x;
                off_y[1] = touchEvent_.touchPoints[1].y;
                gestureType = PIN_GESTURE;
                usleep(300000);
            } else if (touchEvent_.type == OH_NATIVEXCOMPONENT_MOVE) {

                if (gestureType != PIN_GESTURE) {
                    return;
                }
                // 手指移动，重新计算绘图开始位置
                double lenX = std::abs(off_x[1] - off_x[0]);
                double leny = std::abs(off_y[1] - off_y[0]);
                if (lenX == 0 || leny == 0) {
                    return;
                }

                DRAWING_LOGE("lhm DispatchTouchEvent2 : lenX = %{public}lf, leny = %{public}lf", lenX, leny);
                double lenNewX = std::abs(touchEvent_.touchPoints[1].x - touchEvent_.touchPoints[0].x);
                double lenNewy = std::abs(touchEvent_.touchPoints[1].y - touchEvent_.touchPoints[0].y);
                DRAWING_LOGE("lhm DispatchTouchEvent2 : lenNewX = %{public}lf, lenNewy = %{public}lf", lenNewX,
                             lenNewy);
                double xlen = lenNewX / lenX;
                double ylen = lenNewy / leny;
                double bilv = 1;
                if (xlen > 1 && ylen > 1) {
                    bilv = (xlen > ylen ? xlen : ylen);
                } else if (xlen < 1 && ylen < 1) {
                    bilv = (xlen > ylen ? (ylen > 0 ? ylen : xlen) : xlen);
                } else {
                    bilv = (xlen + ylen) / 2;
                }
                DRAWING_LOGE("lhm DispatchTouchEvent2 : xlen = %{public}lf, ylen = %{public}lf, bilv = %{public}lf",
                             xlen, ylen, bilv);
                //  重新保存
                off_x[0] = touchEvent_.touchPoints[0].x;
                off_y[0] = touchEvent_.touchPoints[0].y;
                off_x[1] = touchEvent_.touchPoints[1].x;
                off_y[1] = touchEvent_.touchPoints[1].y;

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
                    // render->startX_ = startX_;
                    // render->startY_ = startY_;
                    if (render->GetLen() * bilv > render->max_len || render->GetLen() * bilv < render->min_len) {
                        return;
                    }
                    DRAWING_LOGE("lhm draw 2 : len = %{public}lf", render->GetLen() * bilv);
                    render->SetLen(render->GetLen() * bilv);
                    render->Prepare();
                    render->Create();
                    render->ConstructPath();
                    render->SetPenAndBrush();
                    render->DrawPath();
                    render->DisPlay();
                    render->Destroy();
                    DRAWING_LOGI("DrawText executed");
                } else {
                    DRAWING_LOGE("render is nullptr");
                }
                // 绘图完毕，更新手指按下位置
                // usleep(100000);
            }
            //}
        }
    } else {
        DRAWING_LOGE("lhm Touch fail");
    }
}

DrawBitMap::~DrawBitMap() {
    DRAWING_LOGE("DrawBitMap::~DrawBitMap()");
    Destroy();
    buffer_ = nullptr;
    bufferHandle_ = nullptr;
    nativeWindow_ = nullptr;
    mappedAddr_ = nullptr;
}

void DrawBitMap::Destroy() {
    // 销毁创建的对象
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

void DrawBitMap::Release(std::string &id) {
    return;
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
    renderCallback_.OnSurfaceCreated = OnSurfaceCreatedCB;
    renderCallback_.OnSurfaceDestroyed = OnSurfaceDestroyedCB;
    // Callback must be initialized
    renderCallback_.DispatchTouchEvent = nullptr;
    renderCallback_.DispatchTouchEvent = DispatchTouchEventCB;
    renderCallback_.OnSurfaceChanged = nullptr;
    // TODO: 知识点，注册XComponent回调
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

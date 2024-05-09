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

#ifndef SAMPLE_BITMAP_H
#define SAMPLE_BITMAP_H
#include <cstdint>
#include <string>
#include <cstdint>
#include <map>
#include <bits/alltypes.h>
#include <sys/mman.h>
#include <arpa/nameser.h>
#include <ace/xcomponent/native_interface_xcomponent.h>
#include <arpa/nameser.h>
#include <native_window/external_window.h>
#include <native_drawing/drawing_bitmap.h>
#include <native_drawing/drawing_color.h>
#include <native_drawing/drawing_canvas.h>
#include <native_drawing/drawing_pen.h>
#include <native_drawing/drawing_brush.h>
#include <native_drawing/drawing_path.h>
#include "napi/native_api.h"

// 手势枚举
enum GestureType{
  UNKNOWN_GESTURE = 0,     
  PAN_GESTURE = 1,      // 拖动
  PIN_GESTURE = 2,      // 捏合
};

class DrawBitMap {
public:
    DrawBitMap() = default;
    ~DrawBitMap();
    explicit DrawBitMap(std::string id) : id_(id) {}
    static void Release(std::string &id);
    void SetStartPos(double startX, double startY);
    void InitDrawArea(uint64_t width, uint64_t height);
    void DrawPath();
    void SetLen(double len);
    double GetLen();
    void SetNativeWindow(OHNativeWindow *nativeWindow);
    void Prepare();
    void Create();
    void DisPlay();
    void ConstructPath();
    void SetPenAndBrush();
    void Export(napi_env env, napi_value exports);
    void RegisterCallback(OH_NativeXComponent *nativeXComponent);
    void Destroy();
    static DrawBitMap *GetInstance(std::string &id);
    void DispatchTouchEvent(OH_NativeXComponent *component, void *window);
    bool DrawStar(double panX,double panY);
    bool DrawStar(double ratio);
    std::string id_;
    
public:
    OH_NativeXComponent_Callback renderCallback_;
    uint64_t width_ = 0;  // 绘画区域宽度
    uint64_t height_ = 0; // 绘画区域高度
    int min_distance = 5; // 最小移动距离
    double len_;          // 画线长度,
    double max_len = 0;   // 最大长度
    double min_len = 0;   // 最小长度    
    GestureType gestureType = UNKNOWN_GESTURE;  // 手势类型 1、移动、2、捏合

    double startX_ = 0;  // 开始位置X坐标
    double startY_ = 0;  // 开始位置Y坐标
    double off_x[2] = {0, 0}; // 按下时的X坐标,最多处理两个手指手势
    double off_y[2] = {0, 0}; // 按下时的Y坐标,最多处理两个手指手势
    
    OH_Drawing_Bitmap *cBitmap_ = nullptr;
    OH_Drawing_Canvas *cCanvas_ = nullptr;
    OH_Drawing_Path *cPath_ = nullptr;
    OH_Drawing_Brush *cBrush_ = nullptr;
    OH_Drawing_Pen *cPen_ = nullptr;
    OHNativeWindow *nativeWindow_ = nullptr;
    uint32_t *mappedAddr_ = nullptr;
    BufferHandle *bufferHandle_ = nullptr;
    struct NativeWindowBuffer *buffer_ = nullptr;
    int fenceFd_ = 0;
    OH_NativeXComponent_TouchEvent touchEvent_;
};


#endif

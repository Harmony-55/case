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

#include <string>
#include <fstream>
#include "napi/native_api.h"
#include <hilog/log.h>
#include "libheif/heif.h"
#include <multimedia/image_framework/image_mdk_common.h>
#include <multimedia/image_framework/image_pixel_map_mdk.h>
#include <multimedia/image_framework/image_pixel_map_napi.h>
#include "curl.h"
#include "easy.h"

// 内存块结构体
struct MemoryStruct {
    char *memory;
    size_t size;

    MemoryStruct() {
        memory = (char *)malloc(1);
        size = 0;
    }

    ~MemoryStruct() {
        free(memory);
        memory = NULL;
    }
};

/**
 *
 * @param contents
 * @param size
 * @param nmemb
 * @param userp
 * @return
 */
static size_t HttpPostWriteBack(void *contents, size_t size, size_t nmemb, void *userp) {
    size_t realsize = size * nmemb; // 一次回调返回的数据量
    struct MemoryStruct *mem = (struct MemoryStruct *)userp;

    char *ptr = (char *)realloc(mem->memory, mem->size + realsize);
    if (ptr == NULL) {
        printf("not enough memory (realloc returned NULL)\n");
        return 0;
    }

    mem->memory = ptr;
    memcpy(&(mem->memory[mem->size]), contents, realsize);
    mem->size += realsize;
    return realsize;
}

// 定义颜色编码格式转换函数
void swapRBChannels(uint8_t *pixels, int pixelCount) {
    for (int i = 0; i < pixelCount; i++) {
        std::swap(pixels[i * 4], pixels[i * 4 + 2]);
    }
}

/**
 * 下载HEIF图像（.heic格式网络图片）
 * @param imageUrl HEIF图像下载链接
 * @return 下载的HEIF图像数据
 */
MemoryStruct DownloadFromInternet(std::string imageUrl) {
    CURL *curl = curl_easy_init();
    // 获取数据
    MemoryStruct chunk;
    if (!curl) {
        OH_LOG_ERROR(LOG_APP, "Failed to initial Image");
        chunk.size = -1;
        return chunk;
    }

    // 支持https
    curl_easy_setopt(curl, CURLOPT_SSL_VERIFYPEER, 0L);
    // 访问网址
    curl_easy_setopt(curl, CURLOPT_URL, imageUrl.c_str());

    curl_easy_setopt(curl, CURLOPT_WRITEFUNCTION, HttpPostWriteBack);

    curl_easy_setopt(curl, CURLOPT_WRITEDATA, &chunk);

    // 运行
    curl_easy_perform(curl);
    curl_easy_cleanup(curl); // 释放句柄

    return chunk;
}

/**
 * 通过libheif软解码HEIF网络图片
 * @param env
 * @param info
 * @return 解码后的HEIF图片数据
 */
static napi_value DecodeHeifImageFromInternet(napi_env env, napi_callback_info info) {
    napi_value pixel_map = nullptr;

    OH_LOG_INFO(LOG_APP, "Beginning DecodeInternetHeifImage！");

    // 解析参数JS -> C++
    size_t argc = 1;
    napi_value argv[1] = {nullptr};
    napi_get_cb_info(env, info, &argc, argv, nullptr, nullptr);

    size_t filenameSize;
    char filenameBuffer[512];
    napi_get_value_string_utf8(env, argv[0], filenameBuffer, sizeof(filenameBuffer), &filenameSize);
    std::string imageUrl(filenameBuffer, filenameSize);
    OH_LOG_INFO(LOG_APP, "url:  %{public}s", imageUrl.c_str());

    // 获取网络HEIF
    MemoryStruct chunk = DownloadFromInternet(imageUrl);

    OH_LOG_INFO(LOG_APP, "DownloadFromInternet sucess！%{public}d", chunk.size);

    if (chunk.size == -1) {
        OH_LOG_ERROR(LOG_APP, "Fail to download!");
        return nullptr;
    }

    // 创建 heif_context
    heif_context *ctx = heif_context_alloc();

    // 从内存中读取 HEIC 图像
    heif_error err = heif_context_read_from_memory_without_copy(ctx, chunk.memory, chunk.size, nullptr);

    if (err.code != heif_error_Ok) {
        OH_LOG_ERROR(LOG_APP, "读取 heif 图片错误:  %{public}s, %{public}s", err.message, imageUrl.c_str());
        heif_context_free(ctx);
        return nullptr;
    }

    // 获取主图像句柄
    heif_image_handle *handle;
    err = heif_context_get_primary_image_handle(ctx, &handle);

    if (err.code != heif_error_Ok) {
        OH_LOG_ERROR(LOG_APP, "获取主图像句柄错误: %{public}s", err.message);
        heif_image_handle_release(handle);
        heif_context_free(ctx);
        return nullptr;
    }

    // 从句柄中解码图像
    heif_image *heif_img;
    err = heif_decode_image(handle, &heif_img, heif_colorspace_RGB, heif_chroma_interleaved_RGBA, nullptr);

    if (err.code != heif_error_Ok) {
        OH_LOG_ERROR(LOG_APP, "从句柄中解码图像错误: %{public}s", err.message);
        heif_image_handle_release(handle);
        heif_context_free(ctx);
        return nullptr;
    }

    // 获取图像尺寸
    int width, height;
    width = heif_image_get_width(heif_img, heif_channel_interleaved);
    height = heif_image_get_height(heif_img, heif_channel_interleaved);

    // 获取图像数据
    int stride;
    uint8_t *data = heif_image_get_plane_readonly(heif_img, heif_channel_interleaved, &stride);
    if (data == nullptr) {
        OH_LOG_ERROR(LOG_APP, "读取到的图像数据为空");
        return nullptr;
    }

    const size_t bpp = 4;
    const size_t pixel_count = width * height;   // 像素总数
    const size_t row_bytes = width * bpp;        // 每一行的字节数，每个像素4个字节
    const size_t total_size = pixel_count * bpp; // 计算平面的总数据大小

    uint8_t *new_data = data;                 // 默认指向原数据
    bool needAlignment = stride != row_bytes; // 是否需要字节对齐
    if (needAlignment) {
        new_data = new uint8_t[total_size];
        // 字节对齐
        for (int row = 0; row < height; row++) {
            memcpy(new_data + row * row_bytes, data + row * stride, row_bytes);
        }
    }

    // TODO: 知识点：OH_PixelMap_CreatePixelMap目前颜色编码格式只支持BGRA，需要转换颜色格式（RGBA to BRGA）
    swapRBChannels(new_data, pixel_count);

    struct OhosPixelMapCreateOps createOps;
    createOps.width = width;
    createOps.height = height;
    createOps.pixelFormat = 4; // 目前颜色编码格式只支持BGRA
    createOps.alphaType = 0;
    // TODO: 知识点：调用NDK接口OH_PixelMap_CreatePixelMap创建PixelMap
    int32_t res = OH_PixelMap_CreatePixelMap(env, createOps, (void *)new_data, total_size, &pixel_map);
    if (res != IMAGE_RESULT_SUCCESS || pixel_map == nullptr) {
        OH_LOG_ERROR(LOG_APP, "创建pixelMap错误");
        return nullptr;
    }

    const char *keys[] = {"data", "width", "height"};
    napi_value values[3];
    values[0] = pixel_map;
    napi_create_int32(env, width, &values[1]);
    napi_create_int32(env, width, &values[2]);

    napi_value result;
    napi_create_object_with_named_properties(env, &result, 3, keys, values);

    // 清理资源
    if (needAlignment) {
        delete[] new_data;
    }
    heif_image_release(heif_img);
    heif_image_handle_release(handle);
    heif_context_free(ctx);

    return result;
}

EXTERN_C_START
static napi_value Init(napi_env env, napi_value exports) {
    napi_property_descriptor desc[] = {{"decodeHeifImageFromInternet", nullptr, DecodeHeifImageFromInternet, nullptr,
                                        nullptr, nullptr, napi_default, nullptr}};
    napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc);
    return exports;
}
EXTERN_C_END

static napi_module demoModule = {
    .nm_version = 1,
    .nm_flags = 0,
    .nm_filename = nullptr,
    .nm_register_func = Init,
    .nm_modname = "decodeheifimage",
    .nm_priv = ((void *)0),
    .reserved = {0},
};

extern "C" __attribute__((constructor)) void RegisterDecodeHEIFImageModule(void) { napi_module_register(&demoModule); }

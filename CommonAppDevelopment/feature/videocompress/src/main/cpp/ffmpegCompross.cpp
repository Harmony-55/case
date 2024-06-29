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

/** 实现步骤
 * 1.将编译好ffmpeg库、openssl库放到cpp/thirdparty目录下
 * 2.将ffmpeg、openssl头文件放到cpp/thirdparty/include目录下
 * 3.将CMakeLists文件中 set(BUILD_FFMPEGCOMPROSS_SO 0) 改为 set(BUILD_FFMPEGCOMPROSS_SO 1)
 * 4.实现视频压缩函数 VideoCompress
 * 5.编译videocompress模块，生成封装好的视频压缩库libffmpegcompress.so
 */

#include <fstream>
#include <iostream>
#include <sstream>
#include <dirent.h>
#include <errno.h>
#include <sys/stat.h>
#include <unistd.h>
#include "hilog/log.h"
#include "napi/native_api.h"

extern "C" {
#include "libavcodec/avcodec.h"
#include "libavformat/avformat.h"
#include "libavformat/avio.h"
#include "libavutil/file.h"
#include "libavutil/imgutils.h"
#include <libavutil/avutil.h>
#include <libavutil/mathematics.h>
#include <libavutil/mem.h>
#include "libavutil/opt.h"
#include "libavutil/timestamp.h"
#include "libswscale/swscale.h"
#include <libswresample/swresample.h>
}

const int GLOBAL_RESMGR = 0xFF00;
const char *TAG = "[video_compress]";

#define LOG_BUF_PREFIX_SIZE 512
#define LOG_BUF_SIZE 1024

static char libffmpeg_log_buf_prefix[LOG_BUF_PREFIX_SIZE];
static char libffmpeg_log_buf[LOG_BUF_SIZE];

typedef void (*ffmpeg_log_callback)(void *ptr, int level, const char *fmt, va_list vl);

// ffmpeg日志调试回调
static void libffmpeg_log_callback(void *ptr, int level, const char *fmt, va_list vl) {
    int cnt;
    memset(libffmpeg_log_buf_prefix, 0, LOG_BUF_PREFIX_SIZE);
    memset(libffmpeg_log_buf, 0, LOG_BUF_SIZE);
    cnt = snprintf(libffmpeg_log_buf_prefix, LOG_BUF_PREFIX_SIZE, "%s", fmt);
    cnt = vsnprintf(libffmpeg_log_buf, LOG_BUF_SIZE, libffmpeg_log_buf_prefix, vl);
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "libffmpeg: %{public}s", libffmpeg_log_buf);
    return;
}

// 初始化ffmpeg日志调试接口
static void InitFFmpegDebug(bool bDebugFFmpeg) {
    if (bDebugFFmpeg) {
        ffmpeg_log_callback pcb_log = libffmpeg_log_callback;
        av_log_set_level(AV_LOG_DEBUG);
        av_log_set_flags(AV_LOG_SKIP_REPEATED);
        av_log_set_callback(pcb_log);
    }
}

/**
 * 使用ffmpeg的接口对视频进行压缩
 * @param input_filename 输入文件路径
 * @param output_filename 输出文件路径
 * @param resolvingpower 分辨率百分比
 * @param bDebug 是否调试ffmpeg日志
 * @return 成功返回0，否则返回-1
 */
static int VideoCompress(const char *input_filename, const char *output_filename, int resolvingpower,
                         bool bDebugFFmpeg) {
    // 开启调试ffmpeg代码
    InitFFmpegDebug(bDebugFFmpeg);
    // 初始化FFmpeg库
    av_register_all();
    // 注册编解码器
    avcodec_register_all();
    // 初始化网络
    avformat_network_init();
    int ret = 0;
    // 打开输入文件
    AVFormatContext *input_format_context = NULL;
    if (avformat_open_input(&input_format_context, input_filename, NULL, NULL) != 0) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG,
                     "Error: Could not open input file: %{public}s, %{public}d, %{public}s", input_filename, errno,
                     strerror(errno));
        return -1;
    }
    // 检索输入文件的流信息
    if (avformat_find_stream_info(input_format_context, NULL) < 0) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "Error: Could not find stream information.");
        // 关闭输入
        avformat_close_input(&input_format_context);
        // 释放文件上下文
        if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
            avio_closep(&input_format_context->pb);
        }
        avformat_free_context(input_format_context);
        return -1;
    }
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "find %{public}d stream_info",
                 input_format_context->nb_streams);

    // 打开输出文件
    AVFormatContext *output_format_context = NULL;
    if (avformat_alloc_output_context2(&output_format_context, NULL, NULL, output_filename) != 0) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "Error: Could not create output context.");
        // 关闭输入
        avformat_close_input(&input_format_context);
        // 释放文件上下文
        if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
            avio_closep(&input_format_context->pb);
        }
        avformat_free_context(input_format_context);
        return -1;
    }
    // 打印输入文件信息
    av_dump_format(input_format_context, 0, input_filename, 0);

    // 找到视频流(一个视频文件会有一个视频流和一个音频流)
    int video_stream_index = -1;                    // 视频流
    int audio_stream_index = -1;                    // 音频流
    AVCodec *input_codec = nullptr;                 // 输入解码器
    AVCodecContext *input_codec_context = nullptr;  // 输入编码上下文
    AVCodecContext *output_codec_context = nullptr; // 输出编码上下文
    struct SwsContext *video_sws_context = nullptr; // 图像转换上下文，用于图像缩放、图像格式

    for (unsigned int i = 0; i < input_format_context->nb_streams; i++) {
        // 1、获取输入流
        AVStream *in_stream = input_format_context->streams[i];
        // 2、创建一个流通道
        AVStream *out_stream = avformat_new_stream(output_format_context, NULL);
        if (!out_stream) {
            OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "Failed to allocating output stream.");
            // 关闭输入输出
            avformat_close_input(&input_format_context);
            avformat_close_input(&output_format_context);
            // 释放文件上下文
            if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
                avio_closep(&input_format_context->pb);
            }
            if (output_format_context && !(output_format_context->oformat->flags & AVFMT_NOFILE)) {
                avio_closep(&output_format_context->pb);
            }
            avformat_free_context(input_format_context);
            avformat_free_context(output_format_context);
            return -1;
        }

        // 3、复制输入视频、音频流参数到输出视频、音频流
        AVCodecParameters *in_codecpar = in_stream->codecpar;
        int ret = avcodec_parameters_copy(out_stream->codecpar, in_codecpar);
        if (ret != 0) {
            OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG,
                         "Error: Could not copy codec parameters.codeid:%{public}d", in_stream->codecpar->codec_id);
            // 关闭输入输出
            avformat_close_input(&input_format_context);
            avformat_close_input(&output_format_context);
            // 释放文件上下文
            if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
                avio_closep(&input_format_context->pb);
            }
            if (output_format_context && !(output_format_context->oformat->flags & AVFMT_NOFILE)) {
                avio_closep(&output_format_context->pb);
            }
            avformat_free_context(input_format_context);
            avformat_free_context(output_format_context);
            return -1;
        }

        // 4、处理视频参数
        if (in_codecpar->codec_type == AVMEDIA_TYPE_VIDEO) {
            video_stream_index = i;
            OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG,
                         "video_stream_index:%{public}d, codec_id:%{public}d, den:%{public}d , num:%{public}d ", i,
                         input_format_context->streams[i]->codecpar->codec_id,
                         input_format_context->streams[i]->r_frame_rate.den,
                         input_format_context->streams[i]->r_frame_rate.num);
            input_codec = avcodec_find_decoder(in_codecpar->codec_id);
            if (input_codec == NULL) {
                OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "Error: Could not find input video codec.");
                // 关闭输入输出
                avformat_close_input(&input_format_context);
                avformat_close_input(&output_format_context);
                // 释放文件上下文
                if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&input_format_context->pb);
                }
                if (output_format_context && !(output_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&output_format_context->pb);
                }
                avformat_free_context(input_format_context);
                avformat_free_context(output_format_context);
                return -1;
            }
            // 初始化视频流解码器上下文
            input_codec_context = avcodec_alloc_context3(input_codec);
            if (!input_codec_context) {
                // 关闭输入输出
                avformat_close_input(&input_format_context);
                avformat_close_input(&output_format_context);
                // 释放文件上下文
                if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&input_format_context->pb);
                }
                if (output_format_context && !(output_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&output_format_context->pb);
                }
                avformat_free_context(input_format_context);
                avformat_free_context(output_format_context);
                return -1;
            }
            // 将视频流信息拷贝到新的AVCodecContext结构体
            if (avcodec_parameters_to_context(input_codec_context, in_codecpar) != 0) {
                OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG,
                             "Error: Could not initialize input video codec context.");
                // 关闭输入输出
                avformat_close_input(&input_format_context);
                avformat_close_input(&output_format_context);
                // 释放文件上下文
                if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&input_format_context->pb);
                }
                if (output_format_context && !(output_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&output_format_context->pb);
                }
                avformat_free_context(input_format_context);
                avformat_free_context(output_format_context);
                // 释放 input_codec_context
                avcodec_close(input_codec_context);
                avcodec_free_context(&input_codec_context);
                return -1;
            }
            // 打开解码器
            if (avcodec_open2(input_codec_context, input_codec, NULL) != 0) {
                OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "Error: Could not open input video codec.");
                // 关闭输入输出
                avformat_close_input(&input_format_context);
                avformat_close_input(&output_format_context);
                // 释放文件上下文
                if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&input_format_context->pb);
                }
                if (output_format_context && !(output_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&output_format_context->pb);
                }
                avformat_free_context(input_format_context);
                avformat_free_context(output_format_context);
                // 释放 input_codec_context
                avcodec_close(input_codec_context);
                avcodec_free_context(&input_codec_context);
                return -1;
            }

            // 获取视频帧率
            double video_frame_rate = av_q2d(in_stream->r_frame_rate);
            // 获取输出视频流编码器
            AVCodec *output_codec = avcodec_find_encoder(out_stream->codecpar->codec_id);
            if (output_codec == NULL) {
                OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "Error: Could not find output codec. %{public}d",
                             out_stream->codecpar->codec_id);
                // 关闭输入输出
                avformat_close_input(&input_format_context);
                avformat_close_input(&output_format_context);
                // 释放文件上下文
                if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&input_format_context->pb);
                }
                if (output_format_context && !(output_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&output_format_context->pb);
                }
                avformat_free_context(input_format_context);
                avformat_free_context(output_format_context);
                // 释放 input_codec_context
                avcodec_close(input_codec_context);
                avcodec_free_context(&input_codec_context);
                return -1;
            }
            // 初始化输出视频流编码器上下文
            output_codec_context = avcodec_alloc_context3(output_codec);
            if (!output_codec_context) {
                // 关闭输入输出
                avformat_close_input(&input_format_context);
                avformat_close_input(&output_format_context);
                // 释放文件上下文
                if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&input_format_context->pb);
                }
                if (output_format_context && !(output_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&output_format_context->pb);
                }
                avformat_free_context(input_format_context);
                avformat_free_context(output_format_context);
                // 释放 input_codec_context
                avcodec_close(input_codec_context);
                avcodec_free_context(&input_codec_context);
                return -1;
            }
            if (avcodec_parameters_to_context(output_codec_context, out_stream->codecpar) != 0) {
                OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG,
                             "Error: Could not initialize output codec context.");
                // 关闭输入输出
                avformat_close_input(&input_format_context);
                avformat_close_input(&output_format_context);
                // 释放文件上下文
                if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&input_format_context->pb);
                }
                if (output_format_context && !(output_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&output_format_context->pb);
                }
                avformat_free_context(input_format_context);
                avformat_free_context(output_format_context);
                // 释放 codec_context
                avcodec_close(input_codec_context);
                avcodec_free_context(&input_codec_context);
                avcodec_close(output_codec_context);
                avcodec_free_context(&output_codec_context);
                return -1;
            }
            // 设置视频输出流参数
            output_codec_context->bit_rate = input_codec_context->bit_rate;
            // TODO: 知识点： 将输入流视频参数赋给输出流视频参数，主要通过改变宽高(即分辨率)来进行压缩
            output_codec_context->width = input_codec_context->width * resolvingpower / 100;
            output_codec_context->height = input_codec_context->height * resolvingpower / 100;
            // time_base 时间基点，重要，否则视频压缩(重新编码)后，长度会不一致
            output_codec_context->time_base = av_make_q(1, ceil(video_frame_rate));
            output_codec_context->gop_size = input_codec_context->gop_size;
            output_codec_context->pix_fmt = input_codec_context->pix_fmt;
            output_codec_context->get_format = input_codec_context->get_format;
            output_codec_context->max_b_frames = input_codec_context->max_b_frames;
            // 修改preset
            if (output_codec_context->priv_data) {
                av_opt_set(output_codec_context->priv_data, "preset", "veryslow", 0);
            } else {
                OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "Priv_data not available");
                // 关闭输入输出
                avformat_close_input(&input_format_context);
                avformat_close_input(&output_format_context);
                // 释放文件上下文
                if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&input_format_context->pb);
                }
                if (output_format_context && !(output_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&output_format_context->pb);
                }
                avformat_free_context(input_format_context);
                avformat_free_context(output_format_context);
                // 释放 codec_context
                avcodec_close(input_codec_context);
                avcodec_free_context(&input_codec_context);
                avcodec_close(output_codec_context);
                avcodec_free_context(&output_codec_context);
                return -1;
            }
            if (output_codec->id == AV_CODEC_ID_H264) {
                av_opt_set(output_codec_context->priv_data, "preset", "slow", 0);
            }
            if (avcodec_open2(output_codec_context, output_codec, NULL) != 0) {
                OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "Error: Could not open output codec.. %{public}d",
                             out_stream->codecpar->codec_id);
                // 关闭输入输出
                avformat_close_input(&input_format_context);
                avformat_close_input(&output_format_context);
                // 释放文件上下文
                if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&input_format_context->pb);
                }
                if (output_format_context && !(output_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&output_format_context->pb);
                }
                avformat_free_context(input_format_context);
                avformat_free_context(output_format_context);
                // 释放 codec_context
                avcodec_close(input_codec_context);
                avcodec_free_context(&input_codec_context);
                avcodec_close(output_codec_context);
                avcodec_free_context(&output_codec_context);
                return -1;
            }

            // 分配视频转换器，重要
            video_sws_context =
                sws_getContext(input_codec_context->width, input_codec_context->height, input_codec_context->pix_fmt,
                               output_codec_context->width, output_codec_context->height, output_codec_context->pix_fmt,
                               SWS_BICUBIC, NULL, NULL, NULL);
            if (video_sws_context == NULL) {
                OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "Error: Could not initialize video converter.");
                // 关闭输入输出
                avformat_close_input(&input_format_context);
                avformat_close_input(&output_format_context);
                // 释放文件上下文
                if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&input_format_context->pb);
                }
                if (output_format_context && !(output_format_context->oformat->flags & AVFMT_NOFILE)) {
                    avio_closep(&output_format_context->pb);
                }
                avformat_free_context(input_format_context);
                avformat_free_context(output_format_context);
                // 释放 codec_context
                avcodec_close(input_codec_context);
                avcodec_free_context(&input_codec_context);
                avcodec_close(output_codec_context);
                avcodec_free_context(&output_codec_context);
                // 释放图像转换上下文
                sws_freeContext(video_sws_context);
                return -1;
            }
        } else if (in_codecpar->codec_type == AVMEDIA_TYPE_AUDIO) {
            audio_stream_index = i;
            OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "audio_stream_index:%{public}d, codec_id:%{public}d", i,
                         input_format_context->streams[i]->codecpar->codec_id);
        }
    }
    // 此处只判断是否有视频流
    if (video_stream_index == -1) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "Error: Could not find video stream.");
        // 关闭输入输出
        avformat_close_input(&input_format_context);
        avformat_close_input(&output_format_context);
        // 释放文件上下文
        if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
            avio_closep(&input_format_context->pb);
        }
        if (output_format_context && !(output_format_context->oformat->flags & AVFMT_NOFILE)) {
            avio_closep(&output_format_context->pb);
        }
        avformat_free_context(input_format_context);
        avformat_free_context(output_format_context);
        // 释放 codec_context
        avcodec_close(input_codec_context);
        avcodec_free_context(&input_codec_context);
        avcodec_close(output_codec_context);
        avcodec_free_context(&output_codec_context);
        // 释放图像转换上下文
        sws_freeContext(video_sws_context);
        return -1;
    }

    // 打开输出文件并写入头部信息
    if (avio_open(&output_format_context->pb, output_filename, AVIO_FLAG_WRITE) < 0) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG, "Could not open output file %{public}s", output_filename);
        // 关闭输入输出
        avformat_close_input(&input_format_context);
        avformat_close_input(&output_format_context);
        // 释放文件上下文
        if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
            avio_closep(&input_format_context->pb);
        }
        if (output_format_context && !(output_format_context->oformat->flags & AVFMT_NOFILE)) {
            avio_closep(&output_format_context->pb);
        }
        avformat_free_context(input_format_context);
        avformat_free_context(output_format_context);
        // 释放 codec_context
        avcodec_close(input_codec_context);
        avcodec_free_context(&input_codec_context);
        avcodec_close(output_codec_context);
        avcodec_free_context(&output_codec_context);
        return -1;
    }

    // 写输出文件头
    if ((ret = avformat_write_header(output_format_context, NULL)) != 0) {
        OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG,
                     "Error: Could not write output file header.ret:%{public}d, errno:%{public}d,err: %{public}s", ret,
                     errno, strerror(errno));
        // 关闭输入输出
        avformat_close_input(&input_format_context);
        avformat_close_input(&output_format_context);
        // 释放文件上下文
        if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
            avio_closep(&input_format_context->pb);
        }
        if (output_format_context && !(output_format_context->oformat->flags & AVFMT_NOFILE)) {
            avio_closep(&output_format_context->pb);
        }
        avformat_free_context(input_format_context);
        avformat_free_context(output_format_context);
        // 释放 codec_context
        avcodec_close(input_codec_context);
        avcodec_free_context(&input_codec_context);
        avcodec_close(output_codec_context);
        avcodec_free_context(&output_codec_context);
        return -1;
    }

    // 分配视频帧和缓冲区
    AVFrame *input_video_frame = av_frame_alloc();  // 输入帧缓存区
    AVFrame *output_video_frame = av_frame_alloc(); // 目标视频帧缓存区
    AVFrame *output_audio_frame = av_frame_alloc(); // 目标音频帧缓存区
    uint8_t *output_video_buffer = (uint8_t *)av_malloc(av_image_get_buffer_size(
        output_codec_context->pix_fmt, output_codec_context->width, output_codec_context->height, 1));
    av_image_fill_arrays(output_video_frame->data, output_video_frame->linesize, output_video_buffer,
                         output_codec_context->pix_fmt, output_codec_context->width, output_codec_context->height, 1);

    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "begin write AVPacket.");
    // 读取视频帧并压缩
    AVPacket input_packet;
    av_init_packet(&input_packet);
    int index = 0;
    while (av_read_frame(input_format_context, &input_packet) >= 0) {
        // 处理视频帧
        index++;
        if (input_packet.stream_index == video_stream_index) {
            // av_rescale_q_rnd, 以bq为时基表示的数值a, 表达成以cq为时基的数值, 重要, 否则压缩后视频长度会有问题。
            input_packet.pts =
                av_rescale_q_rnd(input_packet.pts, input_format_context->streams[input_packet.stream_index]->time_base,
                                 output_format_context->streams[input_packet.stream_index]->time_base,
                                 AVRounding(AV_ROUND_NEAR_INF | AV_ROUND_PASS_MINMAX));
            input_packet.dts =
                av_rescale_q_rnd(input_packet.dts, input_format_context->streams[input_packet.stream_index]->time_base,
                                 output_format_context->streams[input_packet.stream_index]->time_base,
                                 (AVRounding)(AV_ROUND_NEAR_INF | AV_ROUND_PASS_MINMAX));
            input_packet.duration =
                av_rescale_q(input_packet.duration, input_format_context->streams[input_packet.stream_index]->time_base,
                             output_format_context->streams[input_packet.stream_index]->time_base);

            // 解码视频帧
            int input_frame_finished = 0;
            // 将input_packet发送到视频流解码器上下文
            if (avcodec_send_packet(input_codec_context, &input_packet) == 0) {
                // 输入帧缓存区 接收将input_packet数据
                while (avcodec_receive_frame(input_codec_context, input_video_frame) == 0) {
                    // 转换视频帧
                    sws_scale(video_sws_context, input_video_frame->data, input_video_frame->linesize, 0,
                              input_codec_context->height, output_video_frame->data, output_video_frame->linesize);
                    output_video_frame->pts = input_video_frame->pts;

                    // 编码视频帧
                    AVPacket output_packet;
                    av_init_packet(&output_packet);
                    output_packet.data = NULL;
                    output_packet.size = 0;

                    int output_frame_finished = 0;
                    if (avcodec_send_frame(output_codec_context, output_video_frame) == 0) {
                        while (avcodec_receive_packet(output_codec_context, &output_packet) == 0) {
                            // 写入视频帧
                            av_write_frame(output_format_context, &output_packet);
                            av_packet_unref(&output_packet);
                            output_frame_finished = 1;
                            OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "av_write_video success.%{public}d",
                                         index);
                        }
                    }
                    if (!output_frame_finished) {
                        av_packet_unref(&output_packet);
                    }
                }
            }
            input_frame_finished = 1;
            if (!input_frame_finished) {
                av_packet_unref(&input_packet);
            }
        } else if (input_packet.stream_index == audio_stream_index) {
            // 处理音频帧
            ret = av_write_frame(output_format_context, &input_packet);
            if (ret >= 0) {
                OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "av_write_audio success.%{public}d", index);
                av_packet_unref(&input_packet);
            } else {
                OH_LOG_Print(LOG_APP, LOG_ERROR, GLOBAL_RESMGR, TAG,
                             "av_write_audio_find.ret：%{public}d，errNo：%{public}d，err：%{public}s, "
                             "err2：%{public}s,index:%{public}d",
                             ret, errno, av_err2str(ret), av_err2str(errno), index);
            }
        }
    }

    // 写输出文件尾
    av_write_trailer(output_format_context);
    // 释放资源
    // 关闭输入输出
    avformat_close_input(&input_format_context);
    avformat_close_input(&output_format_context);
    // 释放输出文件上下文
    if (output_format_context && !(output_format_context->oformat->flags & AVFMT_NOFILE)) {
        avio_closep(&output_format_context->pb);
    }
    if (input_format_context && !(input_format_context->oformat->flags & AVFMT_NOFILE)) {
        avio_closep(&input_format_context->pb);
    }
    avformat_free_context(output_format_context);
    avformat_free_context(input_format_context);
    // 释放 codec_context
    avcodec_close(input_codec_context);
    avcodec_free_context(&input_codec_context);
    avcodec_close(output_codec_context);
    avcodec_free_context(&output_codec_context);
    // 释放图像转换上下文
    sws_freeContext(video_sws_context);
    av_frame_free(&input_video_frame);
    av_frame_free(&output_video_frame);
    av_free(output_video_buffer);
    av_frame_free(&output_audio_frame);
    OH_LOG_Print(LOG_APP, LOG_INFO, GLOBAL_RESMGR, TAG, "videoCompress finish");
    return 0;
}

EXTERN_C_START
// 导出接口
int VideoCompressWrapper(const char *input_filename, const char *output_filename, int resolvingpower,
                         bool bDebugFFmpeg) {
    return VideoCompress(input_filename, output_filename, resolvingpower, bDebugFFmpeg);
}
EXTERN_C_END

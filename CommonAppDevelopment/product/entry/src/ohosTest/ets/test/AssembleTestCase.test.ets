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

import { deviceInfo } from '@kit.BasicServicesKit';
import pageFlipTest from './feature/PageFlip.test';
import customAddressPickerTest from './feature/CustomAddressPicker.test';
import { customAnimationTabTest } from './feature/CustomAnimationTab.test';
import { expandTitleTest } from './feature/ExpandTitle.test';
import databaseUpgradeTest from './feature/DataBaseUpgrade.test';
import globalStateDialogTest from './feature/GlobalStateDialog.test';
import immersiveViewTest from './feature/ImmersiveView.test';
import imperativeViewTest from './feature/ImperativeView.test';
import paintComponentTest from './feature/PaintComponent.test';
import statusBarAnimationTest from './feature/StatusBarAnimation.test';
import pipWindowTest from './feature/PipWindow.test';
import votingComponentTest from './feature/VotingComponent.test';
import verticalHorizontalLinkageTest from './feature/VerticalHorizontalLinkage.test';
import hiLogMonitorManagementTest from './feature/HiLogMonitorManagement.test';
import bottomDrawerSlideCaseTest from './feature/BottomDrawerSlideCase.test';
import bottomPanelSlideTest from './feature/BottomPanelSlide.test';
import nativeRawfileTest from './feature/NativeRawFile.test';
import navigationParameterTransferTest from './feature/navigationparametertransfer.test';
import nativeSavePicToSandboxTest from './feature/nativesavepictosandbox.test';
import gridExchangeTest from './feature/GridExchange.test';
import keyboardAvoidTest from './feature/KeyboardAvoid.test';
import chatWithExpressionTest from './feature/ChatWithExpression.test';
import imageMosaicTest from './feature/ImageMosaic.test';
import imageDepthCopyTest from './feature/ImageDepthCopy.test';
import bluetoothTest from './feature/Bluetooth.test';
import multipleFilesDownloadTest from './feature/MultipleFilesDownload.test';
import akiUsePracticeTest from './feature/AkiUsePractice.test';
import groupAvatarTest from './feature/GroupAvatar.test';
import pageTurningAnimationTest from './feature/PageTurningAnimation.test';
import imageCompressionTest from './feature/ImageCompression.test';
import barChartTest from './feature/BarChart.test';
import miniPlayerAnimationTest from './feature/MiniPlayerAnimation.test';
import calendarSwitchTest from './feature/CalendarSwitch.test';
import skeletonDiagramTest from './feature/SkeletonDiagram.test';
import operateRDBInTaskPoolTest from './feature/OperateRDBInTaskPool.test';
import webPDFViewerTest from './feature/WebPDFViewer.test';
import componentStackTest from './feature/ComponentStack.test';
import fitForDarkModeTest from './feature/FitForDarkMode.test';
import pageLoadingTest from './feature/PageLoading.test';
import nativeProgressNotifyTest from './feature/NativeProgressNotify.test';
import clickAnimationTest from './feature/ClickAnimation.test';
import collapseMenuTest from './feature/CollapseMenu.test'
import decompressFileTest from './feature/DecompressFile.test';
import handWritingToImageTest from './feature/HandWritingToImage.test';
import compressFileTest from './feature/CompressFile.test';
import waterRipplesTest from './feature/WaterRipples.test';
import listSlideToHistoryTest from './feature/ListSlideToHistory.test';
import imageTheftTest from './feature/ImageTheft.test';
import chineseToPinyin from './feature/ChineseToPinyin.test';
import selectTextMenu from './feature/SelectTextMenu.test';
import searchSwiper from './feature/SearchSwiper.test';
import pullToRefreshNews from './feature/PullToRefreshNews.test';


/**
 * 主要功能：引入添加feature中编写的测试用例
 */
export default function assembleTestCase() {
  selectTextMenu();
  chineseToPinyin();
  searchSwiper();
  pullToRefreshNews();
  // // 配置ImageKnife请求头实现防盗链功能
  // imageTheftTest();
  // // 长列表滑动到指定列表项动效实现案例
  // listSlideToHistoryTest();
  // // 水波纹动画案例
  // waterRipplesTest();
  // //折叠面板案例
  // collapseMenuTest()
  // // 手写绘制及保存图片案例
  // handWritingToImageTest();
  // // Worker子线程中解压文件案例
  // decompressFileTest();
  // // 文件压缩案例
  // compressFileTest();
  // // 点击图标动画效果实现案例
  // clickAnimationTest();
  // // 在Native侧实现进度通知功能
  // nativeProgressNotifyTest();
  //
  // if (deviceInfo.productModel !== 'emulator') {
  //   // 模拟器不支持蓝牙验证
  //   // 测试前请确保其他设备已经开启蓝牙心率服务，否则会影响部分蓝牙测试用例通过
  //   // 蓝牙实现服务端和客户端通讯
  //   bluetoothTest();
  // }
  // // PixelMap深拷贝案例
  // imageDepthCopyTest();
  // // 群头像拼接案例
  // groupAvatarTest();
  // // 组件随软键盘弹出避让案例
  // keyboardAvoidTest();
  // // 图片编辑实现马赛克效果
  // imageMosaicTest();
  // // 表情聊天案例
  // chatWithExpressionTest();
  // if (deviceInfo.abiList.includes('arm64-v8a')) {
  //   // Native保存图片到应用沙箱
  //   nativeSavePicToSandboxTest();
  // }
  // // Navigation页面跳转对象传递案例
  // navigationParameterTransferTest();
  //
  // // 阅读翻页方式案例
  // pageFlipTest();
  // // 底部抽屉滑动效果案例
  // bottomDrawerSlideCaseTest();
  // // 底部面板嵌套列表滑动案例
  // bottomPanelSlideTest();
  // // 预加载so并读取RawFile文件
  // nativeRawfileTest();
  // // 监听HiLog日志实现测试用例验证
  // hiLogMonitorManagementTest();
  // // 自定义地址选择案例
  // customAddressPickerTest();
  // // 网格元素交换案例
  // gridExchangeTest();
  // // 纵向横向列表联动
  // verticalHorizontalLinkageTest();
  // // 视频悬浮窗
  // pipWindowTest();
  // // 标题下拉案例
  // expandTitleTest();
  // // 自定义动效tab案例
  // customAnimationTabTest();
  // // 沉浸式适配案例
  // immersiveViewTest();
  // // 使用ArkUI的FrameNode扩展实现动态布局类框架
  // imperativeViewTest();
  // // 全局状态保留能力弹窗
  // globalStateDialogTest();
  // // 数据库版本升级案例
  // databaseUpgradeTest();
  // // 投票动效实现案例
  // votingComponentTest();
  // // 使用绘制组件实现自定义进度动画案例
  // paintComponentTest();
  // // 状态栏动画案例
  // statusBarAnimationTest();
  // // 骨架屏实现案例
  // skeletonDiagramTest();
  // // 在TaskPool线程中操作关系型数据库实现案例
  // operateRDBInTaskPoolTest();
  // // 页面加载效果实现案例
  // pageLoadingTest();
  // // Web组件预览PDF文件实现案例
  // webPDFViewerTest();
  // // 滚动吸顶效果实现案例
  // componentStackTest();
  // // 滚动吸顶效果实现案例
  // fitForDarkModeTest();
  // // 多文件下载监听案例
  // multipleFilesDownloadTest();
  // // 使用AKI轻松实现跨语言调用
  // akiUsePracticeTest();
  // // 翻页动效案例
  // pageTurningAnimationTest();
  // // 图片压缩方案
  // imageCompressionTest();
  // // MpChart图表实现案例
  // barChartTest();
  // // 音乐播放转场一镜到底效果实现
  // miniPlayerAnimationTest();
  // // 日历切换案例
  // calendarSwitchTest();

}
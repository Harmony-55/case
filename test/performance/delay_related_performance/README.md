# 时延类性能问题分析实践

## 概要

本示例为[时延类性能问题分析实践](../../../docs/performance/delay_related_performance.md)的示例代码，主要展示占位符加载导致完成时延不满足标准经典场景。


## 效果预览

![](../../../docs/performance/figures/delay_related_performance_21.gif)

### 使用说明

1、父页面点击"PullToRefreshNews"文本按钮，跳转子页面PullToRefreshNews。

2、跳转子页面PullToRefreshNews页面，多次上拉加载，对比查看时延类性能问题。

### 工程目录
```
├──entry/src/main/ets
│  ├──constants 
│  │  ├──NewsConstants                      // PullToRefreshNews页面常量
│  │  └──CommonConstants.ets                // 页面相关公共常量
│  ├──entryability
│  │  └──EntryAbility.ets                   // Ability的生命周期回调内容
│  ├──entrybackupability
│  │  └──EntryBackupAbility.ets             // 程序入口类
│  ├──viewModel    
│  │  └──BasicDataSource.ets                // 基本数据源                      
│  └──pages
│     ├──components                         
│     │  └──ImageText.ets                   // 图片&文字组合组件
│     ├──Index.ets                          // 主页面
│     └──PullToRefeshNews.ets               // 视图层-静态模糊页面  
└──entry/src/main/resources                 // 应用静态资源目录
```

### 相关权限

不涉及。

### 依赖

不涉及。

### 约束与限制

1.本示例仅支持标准系统上运行，支持设备：华为手机。

2.HarmonyOS系统：HarmonyOS NEXT Release及以上。

3.DevEco Studio版本：DevEco Studio NEXT Release及以上。

4.HarmonyOS SDK版本：HarmonyOS NEXT Release SDK及以上。

### 相关资料

[时延类性能问题分析实践](../../../docs/performance/delay_related_performance.md)

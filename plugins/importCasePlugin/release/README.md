# 案例自动导入插件

## 介绍

本插件可在DevEco Studio中安装使用，提供case仓案例和OpenHarmony三方库列表，可拉取case仓案例源代码到本地直接引用，也可以自动添加三方库依赖并调用其中的组件代码。

## 使用说明

### 安装插件

在DevEco Studio中，选择左上角File→Setting，找到Plugins，点击齿轮图标，选择Install Plugin from Disk，选择插件所在路径，进行安装。

![install](image/install.gif)

### 自动获取case仓案例源代码

在光标处点击鼠标右键，选择Add ArkUI Component，弹出对话框，选择源代码，选择需要下载的案例，点击OK，选择下载代码的路径，等待源代码拉取完成。

![](image/pull_code.gif)

### 自动引入三方库

在光标处点击鼠标右键，选择Add ArkUI Component，弹出对话框，选择三方库，选择需要引入的三方库，点击OK，可以自动添加三方库依赖、import组件及添加组件调用代码。

![](image/add_component.gif)

## 约束限制条件

1.需要在DevEco Studio中安装使用

2.获取case仓案例源代码时，本地需要安装Git，并在Gitee中配置ssh，能够通过Git拉取代码。

## 版本号

2024/9/30：v1.0.0

## 链接地址

[下载地址](https://gitee.com/harmonyos-cases/cases)
# 折叠屏音乐播放器方案

### 介绍

本示例介绍使用ArkUI中的容器组件FolderStack在折叠屏设备中实现音乐播放器场景，同时支持播控中心控制播放和后台播放能力。

### 效果图预览

<img src="../../product/entry/src/main/resources/base/media/music_player.gif" width="200">

**使用说明**

1. 播放器预加载了歌曲，支持播放、暂停、重新播放，在折叠屏上，支持横屏悬停态下的组件自适应动态变更，支持退到后台，由播控中心控制操作和拉起应用。

### 实现思路

1. 采用MVVM模式进行架构设计，目录结构中区分展示层、模型层、控制层，展示层通过控制层与模型层沟通，展示层的状态数据与控制层进行双向绑定，模型层的变更通过回调形式通知给控制层，并最终作用于展示层。

2. 在可折叠设备上使用FolderStack组件作为容器组件，承载播放器的所有功能组件，在半折叠态上，使需要移动到上屏的子组件产生相应的动态效果。
```typescript
// TODO：知识点：FolderStack继承于Stack控件，通过upperItems字段识别指定id的组件，自动避让折叠屏折痕区后移到上半屏
FolderStack({ upperItems: [CommonConstants.FOLDER_STACK_UP_COMP_ID] }) {
    MusicPlayerInfoComp({ musicModel: this.musicModel, curFoldStatus: this.curFoldStatus })
        .id(CommonConstants.FOLDER_STACK_UP_COMP_ID)
    MusicPlayerCtrlComp({ musicModel: this.musicModel })
}
```

源码请参考[MusicPlayerPage.ets](./src/main/ets/pages/MusicPlayerPage.ets)

3. 在需要移动到上屏的子组件上添加属性动效，当组件属性发生变更时，达成动态展示效果。
```typescript
Image(this.musicModel.coverRes)
  .width(this.curImgSize)
  .height(this.curImgSize)
  .margin(20)
  .animation(this.attrAniCfg)
  .interpolation(ImageInterpolation.High)
  .draggable(false)
```

源码请参考[MusicPlayerInfoComp.ets](./src/main/ets/components/MusicPlayerInfoComp.ets)

4. 折叠屏设备上，依赖display的屏幕状态事件，监听屏幕折叠状态变更，通过对折叠状态的分析，更新UI属性。
```typescript
display.on('foldStatusChange', (curFoldStatus: display.FoldStatus) => {
    this.curFoldStatus = curFoldStatus;
    this.windowModel.updateMainWinPreferredOrientation(curFoldStatus);
})
```

源码请参考[MusicPlayerPage.ets](./src/main/ets/pages/MusicPlayerPage.ets)

5. 创建AVSession实例，注册AVSession实例事件，激活AVSession实例，接入系统播控中心
```typescript
// TODO：知识点：创建AVSession实例
this.session = await AVSessionManager.createAVSession(this.bindContext!, this.avSessionTag, this.avSessionType);
// TODO：知识点：注册AVSession事件
await this.registerSessionListener(eventListener);
// TODO：知识点：激活AVSession实例
await this.session.activate();
```

源码请参考[AVSessionModel.ets](./src/main/ets/pages/AVSessionModel.ets)

6. 设置AVSession实例元信息和播放状态
```typescript
// 设置必要的媒体信息
let metadata: AVSessionManager.AVMetadata = {
  assetId: '0', // 由应用指定，用于标识应用媒体库里的媒体
  title: musicModel?.title,
  mediaImage: imagePixel,
  artist: musicModel?.singer,
  duration: musicModel?.totalTime,
  displayTags: AVSessionManager.DisplayTag.TAG_AUDIO_VIVID
}
// TODO：知识点：设置AVSession元信息
this.session?.setAVMetadata(metadata).then(() => {
  logger.info(`SetAVMetadata successfully`);
}).catch((err: BusinessError) => {
  logger.error(`Failed to set AVMetadata. Code: ${err.code}, message: ${err.message}`);
});


// TODO：知识点：设置AVSession当前状态
this.session?.setAVPlaybackState(this.curState, (err) => {
  if (err) {
    console.error(`Failed to set AVPlaybackState. Code: ${err.code}, message: ${err.message}`);
  } else {
    console.info(`SetAVPlaybackState successfully`);
  }
});
```

源码请参考[AVSessionModel.ets](./src/main/ets/pages/AVSessionModel.ets)

7. 创建WantAgent实例，确认后台任务类型，启动后台任务
```typescript
let wantAgentInfo: wantAgent.WantAgentInfo = {
  // 点击通知后，将要执行的动作列表
  // 添加需要被拉起应用的bundleName和abilityName
  wants: [
    {
      bundleName: "com.north.commonappdevelopment",
      abilityName: "com.north.commonappdevelopment.EntryAbility"
    }
  ],
  // 指定点击通知栏消息后的动作是拉起ability
  actionType: wantAgent.OperationType.START_ABILITY,
  // 使用者自定义的一个私有值
  requestCode: 0,
  // 点击通知后，动作执行属性
  actionFlags: [wantAgent.WantAgentFlags.UPDATE_PRESENT_FLAG]
};
// 通过wantAgent模块下getWantAgent方法获取WantAgent对象
wantAgent.getWantAgent(wantAgentInfo).then((wantAgentObj: WantAgent) => {
  // TODO：知识点：设置后台任务类型，启动后台任务
  backgroundTaskManager.startBackgroundRunning(this.bindContext!,
    backgroundTaskManager.BackgroundMode.AUDIO_PLAYBACK, wantAgentObj).then(() => {
    // 此处执行具体的长时任务逻辑，如放音等。
    console.info(`Succeeded in operationing startBackgroundRunning.`);
    this.isBackgroundTaskRunning = true;
  }).catch((err: BusinessError) => {
    console.error(`Failed to operation startBackgroundRunning. Code is ${err.code}, message is ${err.message}`);
  });
});
```

源码请参考[AVSessionModel.ets](./src/main/ets/pages/AVSessionModel.ets)

### 高性能知识点

暂无

### 工程结构&模块类型

   ```
   foldablescreencases                  // har类型
   |---common
   |   |---constants
   |   |    |---CommonConstants.ets     // 通用常量
   |   |    |---SysCapConstants.ets     // 系统能力常量
   |---components
   |   |---MusicPlayerCtrlComp.ets      // 自定义组件-音乐播放器控制栏
   |   |---MusicPlayerInfoComp.ets      // 自定义组件-音乐播放器歌曲详情展示
   |---model
   |   |---AVPlayerModel.ets            // 模型层-音频播放管理器 
   |   |---AVSessionModel.ets           // 模型层-音频会话管理器
   |   |---MusicModel.ets               // 模型层-音乐歌曲数据模型 
   |   |---SysCapModel.ets              // 模型层-系统能力管理器 
   |   |---WindowModel.ets              // 模型层-窗口管理器 
   |---pages
   |   |---MusicPlayerPage.ets          // 展示层-音乐播放器 
   |---viewmodel
   |   |---MusicPlayerViewModel.ets     // 控制层-音乐播放器控制器
   ```

### 模块依赖

依赖本地的utils模块

### 参考资料

- [FolderStack](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-container-folderstack-0000001821000897)
- [属性动画](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-animatorproperty-0000001774281022)
- [AVPlayer](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/using-avplayer-for-playback-0000001820880265)
- [状态管理](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/3_2_u72b6_u6001_u7ba1_u7406-0000001774119938)
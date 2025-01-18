# 自定义PhotoPicker

### 介绍

本示例展示了如何使用[系统提供](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/photoaccesshelper-resource-guidelines-V5)的接口，获取图库中的媒体数据，实现自定义的PhotoPicker。

### 效果图预览

![效果图](../../product/entry/src/main/resources/base/media/custom_photo_picker.gif)

### 实现思路

1. 申请读取图库媒体权限
2. 用户同意权限后，获取所有图库列表和相册列表
3. 显示图库列表
4. 用户选择相册时，根据选择的相册获取对应相册下的媒体列表
5. 选中相册中的媒体，将数据返回到首页

### 具体实现

1. 首先需要申请读取图库媒体权限，当用户同意后才可以获取媒体和相册列表。详细代码可参考[PhotoPickerResultPage.ts](./src/main/ets/components/PhotoPickerResultPage.ets)，其中申请权限的代码可参考[MediaUtils.ts](./src/main/ets/utils/MediaUtils.ets)。

    ```typescript
    Image($r('app.media.icon_select_pic'))
      .id('id_select_pic')
      .onClick(async () => {
        // 获取媒体权限
        let permissionResult: PermissionResult =
          await MediaUtils.requestPermission(getContext(this) as common.UIAbilityContext)
        switch (permissionResult) {
          case PermissionResult.Agree:
            // 用户同意权限，显示媒体列表
            this.showMediaList();
            break; 
          case PermissionResult.Disagree:
                // 用户拒绝权限，不做操作
            break;
          case PermissionResult.Retry:
                // 用户拒绝权限后重新申请权限
            let retryPermissionResult: PermissionResult =
              await MediaUtils.requestPermissionOnSetting(getContext(this) as common.UIAbilityContext);
            // 如果用户同意权限，则显示媒体列表
            if (retryPermissionResult === PermissionResult.Agree) {
              this.showMediaList();
            }
            break;
        }
      })
      ...
    ```

2. 用户同意权限后，获取所有图库列表和相册列表。详细代码可参考[PhotoPickerResultPage.ts](./src/main/ets/components/PhotoPickerResultPage.ets)。

    ```typescript
    async showMediaList() {
      this.mediaList = [];
      // 获取媒体列表
      this.mediaList = await MediaUtils.getMediaList();
      this.albumList = [];
      // 获取相册列表
      this.albumList = await MediaUtils.getAlbumList();
      if (this.mediaList.length > 0) {
        // 如果媒体列表不为空，则设置媒体列表中第一张图/视频的缩略图为封面
        this.albumList[0].cover = await this.mediaList[0].info?.getThumbnail();
      } else {
        // 如果媒体列表是空的，则设置默认封面图片
        this.albumList[0].cover = $r('app.media.no_thumb');
      }
        this.albumList[0].count = await this.mediaList.length;
        this.showMediaView = true;
    }
    ```
    getMediaList()方法获取媒体列表。

    ```typescript
    static async getMediaList(album?: photoAccessHelper.Album): Promise<MediaInfo[]> {
      let mediaList: Array<MediaInfo> = [];
      let predicates: dataSharePredicates.DataSharePredicates = new dataSharePredicates.DataSharePredicates();
      // 需要获取的媒体信息的key值，详细信息可参考https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V13/js-apis-photoaccesshelper-V13#fetchoptions
      let fetchOptions: photoAccessHelper.FetchOptions = {
        fetchColumns: ['duration', 'width', 'height', 'date_modified', 'date_added', 'size', 'subtype'],
        predicates: predicates
      };

      let mediaListAssets: Array<photoAccessHelper.PhotoAsset> = [];
      let fetchResult: photoAccessHelper.FetchResult<photoAccessHelper.PhotoAsset> | undefined = undefined;
      try {
        if (album) {
          // 获取相册下的媒体列表
          fetchResult = await album.getAssets(fetchOptions);
          mediaListAssets = await fetchResult.getAllObjects();
        } else {
          // 获取所有的媒体列表
          fetchResult = await phAccessHelper.getAssets(fetchOptions);
          mediaListAssets = await fetchResult.getAllObjects();
        }
      } catch (err) {
        console.error('getThumbnail failed with err: ' + err);
      }
      // 将系统返回的媒体列表转换为自定义类型
      mediaListAssets.forEach((media: photoAccessHelper.PhotoAsset) => {
        let item: MediaInfo = new MediaInfo();
        item.info = media;
        mediaList.push(item);
      });
      // 释放FetchResult实例并使其失效
      fetchResult?.close();
      return mediaList;
    }
    ```
    getAlbumList()方法获取相册列表。

    ```typescript
    static async getAlbumList(): Promise<Array<AlbumInfo>> {
      let albumListReturn: Array<AlbumInfo> = [];
      albumListReturn.push(new AlbumInfo("最近项目", 0, '', undefined));

      let predicates: dataSharePredicates.DataSharePredicates = new dataSharePredicates.DataSharePredicates();
      // 设置需要查询的媒体的信息列
      let fetchOptions: photoAccessHelper.FetchOptions = {
        fetchColumns: ['uri', 'album_name'],
        predicates: predicates
      };
      // 获取所有系统相册
      let fetchResult: photoAccessHelper.FetchResult<photoAccessHelper.Album> =
        await phAccessHelper.getAlbums(photoAccessHelper.AlbumType.SYSTEM, photoAccessHelper.AlbumSubtype.ANY,
          fetchOptions);
      let albumList: Array<photoAccessHelper.Album> = await fetchResult.getAllObjects();
      // 将相册信息转换为自定义类型，由于获取不到系统相册的名字，所以会根据相册子类型进行数据自定义
      albumList.forEach(async (album: photoAccessHelper.Album) => {
        // 空相册不显示
        if (album.count > 0) {
          if (album.albumSubtype === photoAccessHelper.AlbumSubtype.VIDEO) {
            albumListReturn.push(new AlbumInfo("视频", album.count, await MediaUtils.getVideoCover(album), album));
          }
          if (album.albumSubtype === photoAccessHelper.AlbumSubtype.IMAGE) {
            albumListReturn.push(new AlbumInfo("图片", album.count, album.coverUri, album));
          }
          if (album.albumSubtype === photoAccessHelper.AlbumSubtype.FAVORITE) {
            albumListReturn.push(new AlbumInfo("收藏", album.count, album.coverUri, album));
          }
        }
      });
      // 获取所有的用户相册
      fetchResult =
        await phAccessHelper.getAlbums(photoAccessHelper.AlbumType.USER, photoAccessHelper.AlbumSubtype.ANY,
          fetchOptions);
      albumList = await fetchResult.getAllObjects();
      albumList.forEach((album: photoAccessHelper.Album) => {
        // 空相册不显示
        if (album.count > 0) {
          albumListReturn.push(new AlbumInfo(album.albumName, album.count, album.coverUri, album));
        }
      });
      fetchResult.close();
      return albumListReturn;
    }
    ```

3. 显示图库列表，详细代码可参考[MediaView](./src/main/ets/components/MediaView.ets)。

    ```typescript
    Grid(this.scroller) {
      ForEach(this.mediaList, (item: MediaInfo, index: number) => {
        GridItem() {
          MediaViewItem({
            mediaItem: item, onSelectedChange: (selected: boolean) => {
              // 当媒体被选中/取消选中时，更新选中状态以及被选中时的序号
              // 被选中时，序号就是当前被选中列表的数量
              // 取消选中时，当前item的序号重置，大于当前item的序号-1，小于当前item的序号不变
              if (selected) {
                this.selectedMediaList.push(item);
                item.selectedNumber = this.selectedMediaList.length;
              } else {
                this.selectedMediaList.splice(this.selectedMediaList.lastIndexOf(item), 1);
                let selectedIndex: number = item.selectedNumber;
                this.selectedMediaList.forEach((mediaInfo: MediaInfo) => {
                  if (mediaInfo.selectedNumber > selectedIndex) {
                    mediaInfo.selectedNumber--;
                  }
                })
                item.selectedNumber = -1;
              }
              // 当前是否有选中的媒体，用于判断页面下方的发送、预览、原图等按钮是否可以用
              this.hasSelectedMedia = this.selectedMediaList.length > 0;
            }
          })
        }.height(this.itemWidth)
      }, (item: MediaInfo, index: number) => item.info?.displayName + '_' + index)
    }
    .columnsGap(GridColumnGap)
    .rowsGap(GridRowGap)
    .columnsTemplate('1fr '.repeat(GridColumnCount))
    .backgroundColor(Color.Black)
    .alignRules({
      top: { anchor: "id_text_albums", align: VerticalAlign.Bottom },
      left: { anchor: "__container__", align: HorizontalAlign.Start },
      right: { anchor: "__container__", align: HorizontalAlign.End },
      bottom: { anchor: "id_column_bottom", align: VerticalAlign.Top }
    })
    .id('id_grid_media')
    ```

4. 用户选择相册时，根据选择的相册获取对应相册下的媒体列表。详细代码可参考[AlbumView](./src/main/ets/components/AlbumView.ets)。

    ```typescript
    Column() {
      List() {
        ForEach(this.albumList, (item: AlbumInfo) => {
          ListItem() {
            AlbumItemView({ album: item })
          }.onClick(() => {
            this.albumItemClick(item);
          })
        })
      }
    }
    // 设置转场动画
    .transition(TransitionEffect.move(TransitionEdge.BOTTOM).animation({ duration: 200 }))
    .width('100%')
    .height('100%')
    ```

5. 选中相册中的媒体，将数据返回到首页，详细代码可参考[MediaView](./src/main/ets/components/MediaView.ets)。

    ```typescript
    Text("发送" + (this.selectedMediaList.length > 0 ? `(${this.selectedMediaList.length})` : ""))
      .border({
        radius: 6
      })
      .fontColor(this.hasSelectedMedia ? Color.White : "#718FB3")
      .backgroundColor(this.hasSelectedMedia ? "#377DF6" : "#204885")
      .layoutWeight(1)
      .margin({
         left: 5
      })
      .textAlign(TextAlign.Center)
      .height('100%')
      .onClick(() => {
         // 隐藏媒体列表，并将选中的媒体列表返回给前一个页面
         this.showMedia = false;
         this.selectMediaListResultListener(this.getSelectedMedia());
      })
      .enabled(this.hasSelectedMedia)
    ```

### 高性能知识点

**不涉及**

### 工程结构&模块类型

   ```
   customphotopicker                   // har类型
   |---components                      // 自定义组件
   |   ---AlbumView.ets                // 相册View 
   |   ---MediaView.ets                // 媒体View
   |   ---PhotoPickerResultPage.ets    // 首页
   |---constants                       // 常量/模型层
   |   ---Constants.ets                // 定义常量数据
   |   ---MediaInfo.ets                // 媒体数据结构类
   |---utils                           // 工具包
   |   ---logger.ets                   // 日志打印类
   |   ---MediaUtils.ets               // 媒体工具类
   ```

### 模块依赖

1. 依赖[路由模块](../routermodule)，供entry模块实现路由导航

### 参考资料

[photoAccessHelper](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V13/js-apis-photoaccesshelper-V13)

[dataSharePredicates](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V13/js-apis-data-datasharepredicates-V13)

[媒体资源使用指导](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/photoaccesshelper-resource-guidelines-V5)

### 注意事项

由于使用了系统权限ohos.permission.READ_IMAGEVIDEO，编译安装时需要手动签名。


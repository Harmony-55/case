import { AppRouter } from '@ohos/dynamicsrouter';
import { PicturePreview } from './view/PicturePreview';

@AppRouter({ name: "imageviewer/ImageViewerView" })
@Component
export struct ImageViewerView {
  @State imageList: string[] = [];
  @State listDirection: Axis = Axis.Horizontal;

  aboutToAppear(): void {
    let imageSource:string = $r("app.media.picturepreview_image") as ESObject;
    this.imageList.push(
      imageSource,
      imageSource,
      imageSource
    )
  }

  build() {
    PicturePreview({ imageList: this.imageList, listDirection: this.listDirection })
  }
}
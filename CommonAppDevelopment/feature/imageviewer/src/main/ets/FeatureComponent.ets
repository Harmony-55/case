import { AppRouter } from '@ohos/dynamicsrouter';
import { picturePreviewSample } from './picturePreviewSample/picturePreviewSample';

@AppRouter({ name: "imageviewer/ImageViewerView" })
@Component
export struct ImageViewerView {
  build() {
    picturePreviewSample()
  }
}
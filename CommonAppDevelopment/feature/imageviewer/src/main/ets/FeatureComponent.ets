import { AppRouter } from '@ohos/dynamicsrouter';
import { ImageViewerViewComponent } from './view/ImageViewerView';

@AppRouter({ name: "imageviewer/ImageViewerView" })
@Component
export struct ImageViewerView {
  build() {
    ImageViewerViewComponent()
  }
}
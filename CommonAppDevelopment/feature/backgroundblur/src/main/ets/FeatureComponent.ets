import { AppRouter } from '@ohos/dynamicsrouter';
import { TabsSample } from './pages/TabsSample';

@AppRouter({ name: "backgroundblur/BackgroundBlurView" })
@Component
export struct BackgroundBlurView {
  build() {
    TabsSample()
  }
}
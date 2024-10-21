import { AppRouter } from '@ohos/dynamicsrouter';
import { TabViewComponent } from './view/TabView';

@AppRouter({ name: "customtabbar/TabView" })
@Component
export struct TabView {
  build() {
    TabViewComponent()
  }
}
import { AppRouter } from '@ohos/dynamicsrouter';
import { DialogMainPageComponent } from './mainpage/MainPage';

@AppRouter({ name: "customdialog/MainPage" })
@Component
export struct MainPage{
  build() {
    // CustomDialogComponent()
    DialogMainPageComponent()
  }
}
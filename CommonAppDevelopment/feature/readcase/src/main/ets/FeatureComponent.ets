import { AppRouter } from '@ohos/dynamicsrouter';
import { ReadCaseMainPage } from './pages/ReadCaseMainPage';


@AppRouter({ name: "readcase/ReadCaseMain" })
@Component
export struct ReadCaseMain {
  build() {
    ReadCaseMainPage()
  }
}
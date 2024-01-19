import router from '@ohos.router';
import { logger }  from '@ohos/base';
import { LaunchAppView } from '@ohos/launchscenes';

const TAG = 'LaunchPage'

@Entry
@Component
struct LaunchPage {

  onPageShow() {
    setTimeout(() => {
      try {
        router.replaceUrl({ url: 'pages/LaunchAdvertPage' }, router.RouterMode.Standard)
      } catch (err) {
        logger.error(TAG, '%{public}s', `replaceUrl failed, code: ${err.code}, message: ${err.message}`);
      }
    }, 5000)
  }

  build() {
    Column() {
      LaunchAppView()
    }
    .width('100%')
    .height('100%')
  }
}
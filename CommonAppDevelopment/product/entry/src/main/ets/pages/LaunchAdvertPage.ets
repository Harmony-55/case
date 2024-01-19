import router from '@ohos.router';
import { logger }  from '@ohos/base';
import { LaunchAdvertView } from '@ohos/launchscenes';

const TAG = 'LaunchAdvertView'

@Entry
@Component
struct LaunchAdvertPage {

  build() {
    Column() {
      LaunchAdvertView({enterClicked: () => {
        try {
          router.replaceUrl({ url: 'pages/EntryView' }, router.RouterMode.Standard)
        } catch (err) {
          logger.error(TAG, '%{public}s', `replaceUrl failed, code: ${err.code}, message: ${err.message}`);
        }
      }})
    }
    .width('100%')
    .height('100%')
  }
}


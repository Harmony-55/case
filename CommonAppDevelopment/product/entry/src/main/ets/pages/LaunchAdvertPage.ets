import router from '@ohos.router';
import { logger }  from '@ohos/base';
import { LaunchAdvertView } from '@ohos/launchscenes';

const TAG = 'LaunchAdvertView'

@Entry
@Component
struct LaunchAdvertPage {

  build() {
    Column() {
      // TODO 知识点: 广告页点击进入首页的回调方法，使用 router.replaceUrl 更换当前展示的Page.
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


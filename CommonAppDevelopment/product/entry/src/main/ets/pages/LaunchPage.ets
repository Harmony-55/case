import router from '@ohos.router';
import { logger }  from '@ohos/base';
import { LaunchAppView } from '@ohos/launchscenes';

const TAG = 'LaunchPage'

@Entry
@Component
struct LaunchPage {

  // TODO 知识点: 应用启动页展示时，添加一个5秒的定时器，定时器结束后，使用 router.replaceUrl 更换当前展示的Page.
  // TODO 知识点: 当前启动页及跳转页都需在main_pages.json文件中配置。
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
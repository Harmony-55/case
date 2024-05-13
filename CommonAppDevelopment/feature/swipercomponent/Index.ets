import { RouterInfo } from '@ohos/dynamicsrouter/Index';

export { SwiperComponent } from './src/main/ets/components/mainpage/SwiperComponent'


// 动态import时需要调用的接口，接口名请使用harInit，用于动态加载页面
export function harInit(pageName: string) {
  switch (pageName) {
    case RouterInfo.SWIPER_COMPONENT.pageName:
      import('./src/main/ets/components/mainpage/SwiperComponent');
      break;
  }
}
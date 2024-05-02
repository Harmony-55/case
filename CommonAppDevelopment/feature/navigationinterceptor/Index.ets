import { RouterInfo } from '@ohos/dynamicsrouter/Index';
export { InterceptorPage } from './src/main/ets/view/InterceptorPage';

// 动态import时需要调用的接口，接口名请使用harInit，用于动态加载页面
export function harInit(pageName: string) {
  switch (pageName) {
    case RouterInfo.NAVIGATION_INTERCEPTOR.pageName:
      import ('./src/main/ets/view/InterceptorPage');
      break;
  }
}
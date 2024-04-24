/*
* Copyright (C) 2024 Huawei Device Co., Ltd.
* Licensed under the Apache License, Version 2.0 (the "License");
* you may not use this file except in compliance with the License.
* You may obtain a copy of the License at
*
* http://www.apache.org/licenses/LICENSE-2.0
*
* Unless required by applicable law or agreed to in writing, software
* distributed under the License is distributed on an "AS IS" BASIS,
* WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
* See the License for the specific language governing permissions and
* limitations under the License.
*/

import { RouterInfo } from '../constants/RouterInfo';
import { DynamicsRouter } from '../router/DynamicsRouter';

/**
 * Navigation路由拦截：
 * 实现步骤：
 * 1、注册需要拦截的页面+初始化登陆状态（true：已登录过，false：未登录）
 * 2、在路由模块增加路由拦截器interceptor，定义拦截方法。
 * 3、在路由模块的动态路由.push()中调用拦截方法，如果未登陆且跳转页面为需要拦截的页面，则跳转到登录页
 * 4、在登录页点击：一键登录后，登陆成功，登陆状态置为true，且跳转到主页。
 * 5、详情页中点击：注销登录，登录状态置为false，退出登录。
 * Navigation参考文档:https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ts-basic-components-navigation-0000001815927580
 */

/**
 * 定义重定向类
 */
export class RedirectModel {
  routerInfo: RouterInfo = RouterInfo.HOME_PAGE;
  param?: string = '';
}

/**
 * 定义拦截器方法
 */
export class Interceptor {
  // 定义拦截页和排除页
  static includePage: Map<string, RouterInfo> = new Map<string, RouterInfo>();
  static excludePage: Map<string, RouterInfo> = new Map<string, RouterInfo>();
  // 默认重定向页是首页
  static redirectModel: RedirectModel = new RedirectModel();

  /**
   * 注册需要拦截的页面
   */
  public static registerIncludePage(routerInfo: RouterInfo): void {
    Interceptor.includePage.set(routerInfo.pageName, routerInfo);
  }

  /**
   * 注册需要放行的页面
   */
  public static registerExcludePage(routerInfo: RouterInfo): void {
    Interceptor.excludePage.set(routerInfo.pageName, routerInfo);
  }

  /**
   * 通过获取页面栈跳转到指定页面
   */
  public static interceptor(routerInfo: RouterInfo, param?: string): boolean {
    // 记录来源页和参数，以便于成功后重定向
    Interceptor.redirectModel.routerInfo = routerInfo;
    Interceptor.redirectModel.param = param;
    // 如果当前页需要拦截并且处于未登录状态
    if (Interceptor.includePage.get(routerInfo.pageName) && !AppStorage.get("login")) {
      // 跳到登录页
      DynamicsRouter.push(RouterInfo.MULTI_MODAL_TRANSITION, param);
      return true;
    }
    return false;
  }
}
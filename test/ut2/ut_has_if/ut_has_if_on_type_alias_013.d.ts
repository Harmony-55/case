/*
 * Copyright (c) 2025 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

declare namespace test {
  /**
   * Test class.
   *
   * @syscap SystemCapability.BarrierFree.Accessibility.Core
   * @since 8
   * @name TestInterface
   */
  interface TestInterface {
    /**
     * Test type in test class
     * @type { string }
     * @syscap SystemCapability.BarrierFree.Accessibility.Core
     * @since 8
     */
    testType: string;

    /**
     * Test function in test class
     *
     * @syscap SystemCapability.Account.AppAccount
     * @since 8
     */
    testFun(): void;
  }
  /*** if arkts 1.2 */
  /**
   * PermissionRequestResult interface.
   *
   * @typedef { _PermissionRequestResult }
   * @syscap SystemCapability.Security.AccessToken
   * @stagemodelonly
   * @crossplatform
   * @atomicservice
   * @since 11
   */
    /**
   * PermissionRequestResult interface.
   *
   * @typedef { _PermissionRequestResult }
   * @syscap SystemCapability.Security.AccessToken
   * @stagemodelonly
   * @crossplatform
   * @atomicservice
   */
  export type PermissionRequestResult = _PermissionRequestResult;
  /*** end if */
}

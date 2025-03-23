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
   * @name TestClass
   */
  /**
   * Test class.
   *
   * @syscap SystemCapability.BarrierFree.Accessibility.Core
   * @interface TestClass
   */
  interface TestClass {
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
   * Queries the list of accessibility abilities.
   *
   * @param { AbilityType } abilityType The type of the accessibility ability. {@code AbilityType} eg.spoken
   * @param { AbilityState } stateType The state of the accessibility ability.  {@code AbilityState} eg.installed
   * @returns { Promise<Array<AccessibilityAbilityInfo>> } Returns the list of abilityInfos.
   * @throws { BusinessError } 401 - Input parameter error. Possible causes:
   *     1. Mandatory parameters are left unspecified;
   *     2. Incorrect parameter types;
   *     3. Parameter verification failed.
   * @syscap SystemCapability.BarrierFree.Accessibility.Core
   * @since 9
   */
  function getAccessibilityExtensionList(
    abilityType: AbilityType,
    stateType: AbilityState
  ): Promise<Array<AccessibilityAbilityInfo>>;
  /*** end if */
}

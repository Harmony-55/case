/*
 * Copyright (c) 2024 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License")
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

interface ArticleTopCategory {
  type: number,
  title: string,
  url?: string
}

//性能文章一级分类
export const ARTICLE_TYPE: Array<ArticleTopCategory> = [
  {type:1,title:'HarmonyOS NEXT应用开发性能优化入门引导',url:'https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/README.md'},
  {type:2,title:'性能优化实操宝典',url:'https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/performance-optimization-practical-guidance.md'},
  {type:3,title:'ArkTS高性能编程'},
  {type:4,title:'减少卡顿丢帧'},
  {type:5,title:'提升应用启动和响应速度'},
  {type:6,title:'性能工具'},
]

/**
 * 文章实例
 */
export class ArticleCase {
  // 归属一级分类的type
  belongType: number = 0;
  // 文章名称
  title: string = '';
  //gitee链接
  url: string = '';

  constructor(belongType: number, title: string,url: string) {
    this.belongType = belongType;
    this.title = title;
    this.url = url
  }
}

export const ArticleList: Array<ArticleCase> = [
  new ArticleCase(3, '高性能编程规范','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/high-performance-programming.md'),
  new ArticleCase(3, '高效并发编程','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/develop-Native-modules-using-NAPI-safely-and-efficiently.md'),
  new ArticleCase(3, 'N-API高效开发指导','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/develop-Native-modules-using-NAPI-safely-and-efficiently.md'),
  new ArticleCase(3, '多线程能力场景化','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/multi_thread_capability.md'),
  new ArticleCase(3, '利用native的方式实现跨线程调用','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/native-threads-call-js.md'),
  new ArticleCase(3, '避免开发过程中的冗余操作','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/avoiding-redundant-operations.md'),
  new ArticleCase(4, '正确使用LazyForEach优化','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/lazyforeach_optimization.md'),
  new ArticleCase(4, '组件复用使用指导','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/component-recycle.md'),
  new ArticleCase(4, '组件复用四板斧','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/component_recycle_case.md'),
  new ArticleCase(4, '组件复用总览','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/component-reuse-overview.md'),
  new ArticleCase(4, 'WaterFlow高性能开发指导','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/waterflow_optimization.md'),
  new ArticleCase(4, 'Swiper高性能开发指导','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/swiper_optimization.md'),
  new ArticleCase(4, '合理进行状态管理','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/proper_state_management.md'),
  new ArticleCase(4, '精准控制组件的更新范围','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/precisely-control-render-scope.md'),
  new ArticleCase(4, '合理使用renderGroup','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/reasonable-using-renderGroup.md'),
  new ArticleCase(4, '合理使用多线程共享内存','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/thread_memory_shared.md'),
  new ArticleCase(4, 'Grid高性能开发指导','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/grid_optimization.md'),
  new ArticleCase(4, '状态管理优秀实践','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/arkts-state-management-best-practices.md'),
  new ArticleCase(4, '合理处理高负载组件的渲染','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/reasonably-dispose-highly-loaded-component-render.md'),
  new ArticleCase(4, '合理使用自定义组件冻结功能','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/custom_component_freeze.md'),
  new ArticleCase(4, '避免在滑动场景的高频回调接口中处理耗时操作','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/avoid_high_frequency_callback_execute_lengthy_operation.md'),
  new ArticleCase(4, '避免在主线程中执行耗时操作','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/avoid_time_consuming_operations_in_mainthread.md'),
  new ArticleCase(4, '合理使用系统接口','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/reasonable_using_system_interfaces.md'),
  new ArticleCase(5, '提升应用冷启动速度','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/improve-application-cold-start-speed.md'),
  new ArticleCase(5, '提升应用响应速度','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/improve-application-response.md'),
  new ArticleCase(5, 'Flex布局性能提升使用指导','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/flex-development-performance-boost.md'),
  new ArticleCase(5, '优化布局性能','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/reduce-view-nesting-levels.md'),
  new ArticleCase(5, '合理选择条件渲染和显隐控制','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/proper-choice-between-if-and-visibility.md'),
  new ArticleCase(5, '合理使用IPC通信','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/reasonable-using-ipc.md'),
  new ArticleCase(5, '文件上传下载性能提升指导','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/improve-file-upload-and-download-performance.md'),
  new ArticleCase(5, '减少首帧绘制时的冗余操作','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/reduce-redundant-operations-when-render-first-frame.md'),
  new ArticleCase(5, '列表场景性能提升实践','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/list-perf-improvment.md'),
  new ArticleCase(5, '动效能力实践','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/animation_practice.md'),
  new ArticleCase(5, '性能提升的其他方法','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/arkts-performance-improvement-recommendation.md'),
  new ArticleCase(5, '运行时动态加载页面提升性能','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/performance-dynamic-import.md'),
  new ArticleCase(5, '合理运行后台任务','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/reasonable-running-backgroundTask.md'),
  new ArticleCase(5, 'Web组件开发性能提升指导','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/performance-web-import.md'),
  new ArticleCase(5, '使用同层渲染在Web上渲染原生组件','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/webview-render-app-components.md'),
  new ArticleCase(5, '减小应用包大小','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/reduce-package-size.md'),
  new ArticleCase(5, '全局自定义组件复用实现','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/node_custom_component_reusable_pool.md'),
  new ArticleCase(6, '性能分析工具CPU Profiler','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/application-performance-analysis.md'),
  new ArticleCase(6, '页面布局检查器ArkUI Inspector','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/arkUI-inspector.md'),
  new ArticleCase(6, '内存分析器Allocation Profiler','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/profiler-allocation.md'),
  new ArticleCase(6, '帧率分析工具 Frame Profiler','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/profiler-frame.md'),
  new ArticleCase(6, '启动分析工具Launch Profiler','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/profiler-launch.md'),
  new ArticleCase(6, '内存快照Snapshot Profiler','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/profiler-snapshot.md'),
  new ArticleCase(6, '耗时分析器Time Profiler','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/profiler-time.md'),
  new ArticleCase(6, '性能测试工具SmartPerf Editor','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/smartperf-editor.md'),
  new ArticleCase(6, '性能优化工具HiDumper','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/performance-optimization-using-hidumper.md'),
  new ArticleCase(6, '性能优化工具SmartPerf-Host','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/performance-optimization-using-smartperf-host.md'),
  new ArticleCase(6, '常用trace使用指导','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/common-trace-using-instructions.md'),
  new ArticleCase(6, '状态变量组件定位工具实践','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/state_variable_dfx_pratice.md'),
  new ArticleCase(6, '应用滑动场景帧率问题分析实践','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/long-frame-optimization.md'),
  new ArticleCase(6, 'Web性能问题分析案例','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/web-analyse.md'),
  new ArticleCase(6, '时延类性能问题分析实践','https://gitee.com/harmonyos-cases/cases/blob/master/docs/performance/delay_related_performance.md'),
]
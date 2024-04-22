# GTest接入应用指导

### 介绍

本示例主要介绍如何在鸿蒙应用中使用GTest测试C++代码

### 测试效果预览

![](./src/main/resources/rawfile/test_pass.png)

**使用说明**

1. 运行一次程序，或者在build里面执行Build Hap

2. 双击执行push_and_test.sh 在终端里查看执行结果

### 实现思路


#### GTest接入流程说明：
1. 参考[三方库适配](https://gitee.com/openharmony-sig/tpc_c_cplusplus/tree/master#三方库适配)，编译[GoogleTest](https://github.com/google/googletest/releases/tag/v1.14.0)。Google Test 是由 Google 推出的 C++ 测试框架，具有稳定、跨平台、快速等特点，能够为 C++ 开发人员提供有效的单元测试和集成测试工具。Google Test 支持 Linux、macOS 和 Windows 操作系统，同时支持 gcc、clang 和 MSVC 等多种编译器和构建系统。Google Test 还提供了大量的失败信息，方便开发人员排查问题。

2. 引入googleTest的头文件并将构建好的gtest 和 gtest_main动态链接库和对应的软连接放到模块下的libs相应目录

3. 编写测试代码
   ```c++
   TestSuiteName_TestCaseName 的组合应该是唯一的。
   GTest 生成的类名是带下划线的，所以些名字里不建议有下划线
   TestSuiteName 用来汇总 test case，相关的 test case 应该是相同的 TestSuiteName。一个文件里只能有一个 TestSuiteName，建议命名为这个文件测试的类名。
   TestCaseName 是测试用例的名称。建议有意义，比如“被测试的函数名称”，或者被测试的函数名的不同输入的情况。
   
   TEST(DlUtilTest, loadLibraryTest) {
     void *handler = load_library(libCurlDownload);
     // 判断返回的不为空指针
     ASSERT_NE(handler, nullptr);
     dlclose(handler);
   }     
   ```   
4. 在CMakeLists中生成可执行文件。

   ```c++
   # 设置动态链接库位置
   link_directories(${CMAKE_CURRENT_SOURCE_DIR}/../../../libs/${OHOS_ARCH}/)
   # 设置测试文件的检索范围
   set(TEST_SRC_DIR ${CMAKE_CURRENT_SOURCE_DIR}/../../)
   # 获取文件下所有的.cpp后缀的源文件
   file(GLOB_RECURSE TEST_SRC_FILES ${TEST_SRC_DIR}/*.cpp)
   # 测试文件和源文件打到一个可执行测试文件中
   add_executable(util_test ${TEST_SRC_FILES} dl_util.cpp)
   target_link_libraries(util_test PUBLIC gtest gtest_main libace_napi.z.so libcurlDownload.so libhilog_ndk.z.so librawfile.z.so)
   ```
### 高性能知识点

**不涉及**

### 工程结构&模块类型

   ```
   nativesavepictosandbox             // har类型 
   |---libs
   |   |---libgtest.so                // GTest动态链接库
   |   |---libgtest_main.so           // GTest_Main动态链接库
   |---src\main\cpp\
   |   |---dl_util.h                  // 共享库操作定义
   |   |---dl_util.cpp                // 共享库操作实现
   |---src\main\ohostest\cpp
   |   |---dl_util_test.cpp           // 测试文件  
   ```

### 模块依赖
无

### 参考资料    
[三方库适配](https://gitee.com/openharmony-sig/tpc_c_cplusplus/tree/master#三方库适配)
[GoogleTest](https://github.com/google/googletest/releases/tag/v1.14.0)
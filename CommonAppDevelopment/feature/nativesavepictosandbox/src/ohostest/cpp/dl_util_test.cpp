#include "gtest/gtest.h"
#include "dl_util.h"
#include <dlfcn.h>
const char libCurlDownload[256] = "libcurlDownload.so";
typedef std::string (*DownloadInternetFileFunc)(char *, char *);

/**
 * TestSuiteName_TestCaseName 的组合应该是唯一的。
 * GTest 生成的类名是带下划线的，所以些名字里不建议有下划线
 * TestSuiteName 用来汇总 test case，相关的 test case 应该是相同的 TestSuiteName。一个文件里只能有一个 TestSuiteName，建议命名为这个文件测试的类名。
 * TestCaseName 是测试用例的名称。建议有意义，比如“被测试的函数名称”，或者被测试的函数名的不同输入的情况。
 */
TEST(DlUtilTest, loadLibraryTest) {
    void *handler = load_library(libCurlDownload);
    // 判断返回的不为空指针
    ASSERT_NE(handler, nullptr);
    dlclose(handler);
}

TEST(DlUtilTest, getFunctionTest) {
    void *handler = load_library(libCurlDownload);
    DownloadInternetFileFunc downloadInternetWrapper =
        reinterpret_cast<DownloadInternetFileFunc>(get_function(handler, "DownloadInternetFileWrapper"));
    // 判断返回的不为空指针
    ASSERT_NE(downloadInternetWrapper, nullptr);
    dlclose(handler);
}

GTEST_API_ int main(int args, char **argv) {
    printf("Running main() from %s\n", __FILE__);
    testing::InitGoogleTest(&args, argv);
    return RUN_ALL_TESTS();
}

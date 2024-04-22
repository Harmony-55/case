#include <stdio.h>
#include <dlfcn.h>

void *load_library(const char *library_path) {
    // 打开共享库
    void *handle = dlopen(library_path, RTLD_LAZY);
    if (!handle) {
        fprintf(stderr, "Error opening library: %s\n", dlerror());
        return NULL;
    }
    return handle;
}

void *get_function(void *handle, const char *function_name) {
    // 获取共享库中的函数指针
    void *function_ptr = dlsym(handle, function_name);
    if (!function_ptr) {
        fprintf(stderr, "Error getting function: %s\n", dlerror());
        return NULL;
    }
    return function_ptr;
}

void close_library(void *handle) {
    // 关闭共享库
    if (handle) {
        dlclose(handle);
    }
}


//
// Created on 2024/4/3.
//
// Node APIs are not fully supported. To solve the compilation error of the interface cannot be found,
// please include "napi/native_api.h".

#ifndef COMMONAPPDEVELOPMENT_DL_UTIL_H
#define COMMONAPPDEVELOPMENT_DL_UTIL_H

void *load_library(const char *library_path);

void *get_function(void *handle, const char *function_name);

void close_library(void *handle);

#endif

package com.harmonyos.cases.listener;

import com.harmonyos.cases.bean.CodeInfo;
import com.intellij.openapi.actionSystem.AnActionEvent;

public interface CodeListener {
    AnActionEvent getActionEvent();
    void insertCode(String type, CodeInfo codeInfo,String downloadPath);
}

package com.harmonyos.cases.bean;

public class CodeInfo {
    private String insertCode;
    private String importCode;
    private String dependenciesName;
    private String dependenciesVersion;
    private String casePath;
    private String caseRepositoriesInfo;

    public String getCasePath() {
        return casePath;
    }

    public void setCasePath(String casePath) {
        this.casePath = casePath;
    }

    public String getCaseRepositoriesInfo() {
        return caseRepositoriesInfo;
    }

    public void setCaseRepositoriesInfo(String caseRepositoriesInfo) {
        this.caseRepositoriesInfo = caseRepositoriesInfo;
    }

    public String getInsertCode() {
        return insertCode;
    }

    public void setInsertCode(String insertCode) {
        this.insertCode = insertCode;
    }

    public String getImportCode() {
        return importCode;
    }

    public void setImportCode(String importCode) {
        this.importCode = importCode;
    }

    public String getDependenciesName() {
        return dependenciesName;
    }

    public void setDependenciesName(String dependenciesName) {
        this.dependenciesName = dependenciesName;
    }

    public String getDependenciesVersion() {
        return dependenciesVersion;
    }

    public void setDependenciesVersion(String dependenciesVersion) {
        this.dependenciesVersion = dependenciesVersion;
    }
}

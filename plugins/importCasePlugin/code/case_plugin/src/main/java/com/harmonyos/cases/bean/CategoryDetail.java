package com.harmonyos.cases.bean;

import java.util.List;

public class CategoryDetail {
    private TypeInfo typeInfo;
    private List<RepositoriesInfo> repositoriesInfoList;

    public TypeInfo getTypeInfo() {
        return typeInfo;
    }

    public void setTypeInfo(TypeInfo typeInfo) {
        this.typeInfo = typeInfo;
    }

    public List<RepositoriesInfo> getRepositoriesInfoList() {
        return repositoriesInfoList;
    }

    public void setRepositoriesInfoList(List<RepositoriesInfo> repositoriesInfoList) {
        this.repositoriesInfoList = repositoriesInfoList;
    }
}

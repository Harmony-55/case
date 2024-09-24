package com.harmonyos.cases.bean;

import java.util.List;

public class Result {
    private CategoryInfo category;

    private List<CategoryDetail> categoryDetailList;

    public CategoryInfo getCategory() {
        return category;
    }

    public void setCategory(CategoryInfo category) {
        this.category = category;
    }

    public List<CategoryDetail> getCategoryDetailList() {
        return categoryDetailList;
    }

    public void setCategoryDetailList(List<CategoryDetail> categoryDetailList) {
        this.categoryDetailList = categoryDetailList;
    }
}

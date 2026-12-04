package com.plastic.model;

import java.time.LocalDate;

public class ReductionSuggestion {
    private int suggestionId;
    private int userId;
    private String category;
    private String title;
    private String description;
    private String impactLevel;
    private int estimatedReduction;
    private boolean isImplemented;
    private LocalDate createdAt;
    private LocalDate implementedDate;

    public ReductionSuggestion() {}

    public ReductionSuggestion(int userId, String category, String title, String description,
                               String impactLevel, int estimatedReduction) {
        this.userId = userId;
        this.category = category;
        this.title = title;
        this.description = description;
        this.impactLevel = impactLevel;
        this.estimatedReduction = estimatedReduction;
        this.isImplemented = false;
        this.createdAt = LocalDate.now();
    }

    public int getSuggestionId() {
        return suggestionId;
    }

    public void setSuggestionId(int suggestionId) {
        this.suggestionId = suggestionId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getImpactLevel() {
        return impactLevel;
    }

    public void setImpactLevel(String impactLevel) {
        this.impactLevel = impactLevel;
    }

    public int getEstimatedReduction() {
        return estimatedReduction;
    }

    public void setEstimatedReduction(int estimatedReduction) {
        this.estimatedReduction = estimatedReduction;
    }

    public boolean isImplemented() {
        return isImplemented;
    }

    public void setImplemented(boolean implemented) {
        isImplemented = implemented;
    }

    public LocalDate getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDate createdAt) {
        this.createdAt = createdAt;
    }

    public LocalDate getImplementedDate() {
        return implementedDate;
    }

    public void setImplementedDate(LocalDate implementedDate) {
        this.implementedDate = implementedDate;
    }

    @Override
    public String toString() {
        return "ReductionSuggestion{" +
                "suggestionId=" + suggestionId +
                ", userId=" + userId +
                ", category='" + category + '\'' +
                ", title='" + title + '\'' +
                ", impactLevel='" + impactLevel + '\'' +
                ", estimatedReduction=" + estimatedReduction +
                ", isImplemented=" + isImplemented +
                '}';
    }
}

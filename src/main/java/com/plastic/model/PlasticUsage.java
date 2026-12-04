package com.plastic.model;

import java.sql.Date;
import java.sql.Timestamp;
import java.util.List;
import java.util.ArrayList;

public class PlasticUsage {
    private int usageId;
    private int userId;
    private Date usageDate;
    private int plasticBottles;
    private int plasticCovers;
    private int plasticBags;
    private int otherPlasticItems;
    private int totalItems;
    private Double weightKg;
    private Double totalWeightG;
    private int ecoScore;
    private String usageStatus;
    private String status;
    private Timestamp createdAt;

    private String notes;
    private List<UsageDetails> detailedItems = new ArrayList<>();

    // Default Constructor
    public PlasticUsage() {}

    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }

    public List<UsageDetails> getDetailedItems() { return detailedItems; }
    public void setDetailedItems(List<UsageDetails> detailedItems) { this.detailedItems = detailedItems; }

    // Getters and Setters
    public int getUsageId() { return usageId; }
    public void setUsageId(int usageId) { this.usageId = usageId; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public Date getUsageDate() { return usageDate; }
    public void setUsageDate(Date usageDate) { this.usageDate = usageDate; }

    public int getPlasticBottles() { return plasticBottles; }
    public void setPlasticBottles(int plasticBottles) { this.plasticBottles = plasticBottles; }

    public int getPlasticCovers() { return plasticCovers; }
    public void setPlasticCovers(int plasticCovers) { this.plasticCovers = plasticCovers; }

    public int getPlasticBags() { return plasticBags; }
    public void setPlasticBags(int plasticBags) { this.plasticBags = plasticBags; }

    public int getOtherPlasticItems() { return otherPlasticItems; }
    public void setOtherPlasticItems(int otherPlasticItems) { this.otherPlasticItems = otherPlasticItems; }

    public int getTotalItems() { return totalItems; }
    public void setTotalItems(int totalItems) { this.totalItems = totalItems; }

    public Double getWeightKg() { return weightKg; }
    public void setWeightKg(Double weightKg) { this.weightKg = weightKg; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Double getTotalWeightG() { return totalWeightG; }
    public void setTotalWeightG(Double totalWeightG) { this.totalWeightG = totalWeightG; }

    public int getEcoScore() { return ecoScore; }
    public void setEcoScore(int ecoScore) { this.ecoScore = ecoScore; }

    public String getUsageStatus() { return usageStatus; }
    public void setUsageStatus(String usageStatus) { this.usageStatus = usageStatus; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}

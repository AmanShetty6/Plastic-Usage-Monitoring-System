package com.plastic.model;

import java.sql.Timestamp;

public class PlasticItem {
    private int itemId;
    private String itemName;
    private double weightPerItem;
    private int dailyLimit;
    private String status;
    private Timestamp createdAt;

    public PlasticItem() {
        this.status = "ACTIVE";
    }

    public PlasticItem(String itemName, double weightPerItem, int dailyLimit) {
        this.itemName = itemName;
        this.weightPerItem = weightPerItem;
        this.dailyLimit = dailyLimit;
        this.status = "ACTIVE";
    }

    // Getters and Setters
    public int getItemId() { return itemId; }
    public void setItemId(int itemId) { this.itemId = itemId; }

    public String getItemName() { return itemName; }
    public void setItemName(String itemName) { this.itemName = itemName; }

    public double getWeightPerItem() { return weightPerItem; }
    public void setWeightPerItem(double weightPerItem) { this.weightPerItem = weightPerItem; }

    public int getDailyLimit() { return dailyLimit; }
    public void setDailyLimit(int dailyLimit) { this.dailyLimit = dailyLimit; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}

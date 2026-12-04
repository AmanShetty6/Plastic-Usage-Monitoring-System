package com.plastic.model;

public class UsageDetails {
    private int detailId;
    private int usageId;
    private int itemId;
    private String itemName;
    private int quantity;
    private double weightCalculated;

    public UsageDetails() {}

    public UsageDetails(int usageId, int itemId, int quantity, double weightCalculated) {
        this.usageId = usageId;
        this.itemId = itemId;
        this.quantity = quantity;
        this.weightCalculated = weightCalculated;
    }

    public int getDetailId() { return detailId; }
    public void setDetailId(int detailId) { this.detailId = detailId; }

    public int getUsageId() { return usageId; }
    public void setUsageId(int usageId) { this.usageId = usageId; }

    public int getItemId() { return itemId; }
    public void setItemId(int itemId) { this.itemId = itemId; }

    public String getItemName() { return itemName; }
    public void setItemName(String itemName) { this.itemName = itemName; }

    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }

    public double getWeightCalculated() { return weightCalculated; }
    public void setWeightCalculated(double weightCalculated) { this.weightCalculated = weightCalculated; }
}

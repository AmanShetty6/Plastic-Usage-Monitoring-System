package com.plastic.model;

import java.sql.Timestamp;

public class UsageAlert {
    private int alertId;
    private int userId;
    private java.sql.Date alertDate;
    private String alertType;
    private String message;
    private boolean isRead;
    private Timestamp createdAt;

    public UsageAlert() {}

    public UsageAlert(int userId, java.sql.Date alertDate, String alertType, String message) {
        this.userId = userId;
        this.alertDate = alertDate;
        this.alertType = alertType;
        this.message = message;
        this.isRead = false;
    }

    // Getters and Setters
    public int getAlertId() {
        return alertId;
    }

    public void setAlertId(int alertId) {
        this.alertId = alertId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public java.sql.Date getAlertDate() {
        return alertDate;
    }

    public void setAlertDate(java.sql.Date alertDate) {
        this.alertDate = alertDate;
    }

    public String getAlertType() {
        return alertType;
    }

    public void setAlertType(String alertType) {
        this.alertType = alertType;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }

    public boolean isRead() {
        return isRead;
    }

    public void setRead(boolean read) {
        isRead = read;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    @Override
    public String toString() {
        return "UsageAlert{" +
                "alertId=" + alertId +
                ", userId=" + userId +
                ", alertDate=" + alertDate +
                ", alertType='" + alertType + '\'' +
                ", message='" + message + '\'' +
                ", isRead=" + isRead +
                ", createdAt=" + createdAt +
                '}';
    }
}

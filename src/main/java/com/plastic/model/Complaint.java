package com.plastic.model;

import java.time.LocalDateTime;

public class Complaint {
    private int complaintId;
    private int userId;
    private String complaintText;
    private String status;
    private LocalDateTime createdAt;
    
    // Additional fields for joined queries
    private String userName;

    public Complaint() {
        this.status = "OPEN";
    }

    public Complaint(int userId, String complaintText) {
        this.userId = userId;
        this.complaintText = complaintText;
        this.status = "OPEN";
    }

    public int getComplaintId() {
        return complaintId;
    }

    public void setComplaintId(int complaintId) {
        this.complaintId = complaintId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getComplaintText() {
        return complaintText;
    }

    public void setComplaintText(String complaintText) {
        this.complaintText = complaintText;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public String getUserName() {
        return userName;
    }

    public void setUserName(String userName) {
        this.userName = userName;
    }
}

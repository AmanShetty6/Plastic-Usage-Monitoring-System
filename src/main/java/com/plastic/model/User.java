package com.plastic.model;

import java.sql.Timestamp;

public class User {
    private int userId;
    private String username;
    private String email;
    private String passwordHash;
    private String fullName;
    private Timestamp createdAt;
    private Timestamp lastLogin;
    private int dailyLimit;
    private double monthlyPlasticLimit;
    private double dailyWeightLimit;
    private boolean isActive;
    private int loginCount;

    public User() {
        this.isActive = true;
        this.monthlyPlasticLimit = 30.0;
        this.dailyWeightLimit = 200.0;
    }

    public User(String username, String email, String passwordHash, String fullName, int dailyLimit) {
        this.username = username;
        this.email = email;
        this.passwordHash = passwordHash;
        this.fullName = fullName;
        this.dailyLimit = dailyLimit;
        this.monthlyPlasticLimit = 30.0;
        this.dailyWeightLimit = 200.0;
        this.isActive = true;
    }

    // Getters and Setters
    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPasswordHash() {
        return passwordHash;
    }

    public void setPasswordHash(String passwordHash) {
        this.passwordHash = passwordHash;
    }

    public String getFullName() {
        return fullName;
    }

    public void setFullName(String fullName) {
        this.fullName = fullName;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public Timestamp getLastLogin() {
        return lastLogin;
    }

    public void setLastLogin(Timestamp lastLogin) {
        this.lastLogin = lastLogin;
    }

    public int getDailyLimit() {
        return dailyLimit;
    }

    public void setDailyLimit(int dailyLimit) {
        this.dailyLimit = dailyLimit;
    }

    public double getMonthlyPlasticLimit() {
        return monthlyPlasticLimit;
    }

    public void setMonthlyPlasticLimit(double monthlyPlasticLimit) {
        this.monthlyPlasticLimit = monthlyPlasticLimit;
    }

    public double getDailyWeightLimit() {
        return dailyWeightLimit;
    }

    public void setDailyWeightLimit(double dailyWeightLimit) {
        this.dailyWeightLimit = dailyWeightLimit;
    }

    public boolean isActive() {
        return isActive;
    }

    public void setActive(boolean active) {
        isActive = active;
    }

    public int getLoginCount() {
        return loginCount;
    }

    public void setLoginCount(int loginCount) {
        this.loginCount = loginCount;
    }

    @Override
    public String toString() {
        return "User{" +
                "userId=" + userId +
                ", username='" + username + '\'' +
                ", email='" + email + '\'' +
                ", fullName='" + fullName + '\'' +
                ", dailyLimit=" + dailyLimit +
                ", isActive=" + isActive +
                '}';
    }
}

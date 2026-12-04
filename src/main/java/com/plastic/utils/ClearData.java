package com.plastic.utils;

import com.plastic.database.MySQLDatabaseConnection;

public class ClearData {
    public static void main(String[] args) {
        System.out.println("Clearing old usage data...");
        try {
            MySQLDatabaseConnection.executeUpdate("SET FOREIGN_KEY_CHECKS = 0");
            MySQLDatabaseConnection.executeUpdate("TRUNCATE TABLE usage_details");
            MySQLDatabaseConnection.executeUpdate("TRUNCATE TABLE plastic_usage");
            MySQLDatabaseConnection.executeUpdate("TRUNCATE TABLE usage_alerts");
            MySQLDatabaseConnection.executeUpdate("SET FOREIGN_KEY_CHECKS = 1");
            System.out.println("Data cleared successfully.");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}

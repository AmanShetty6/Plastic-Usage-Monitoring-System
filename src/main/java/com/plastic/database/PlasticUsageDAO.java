package com.plastic.database;

import com.plastic.model.PlasticUsage;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import com.plastic.model.UsageDetails;

public class PlasticUsageDAO {
    
    public boolean saveOrUpdateUsage(PlasticUsage usage) {
        String sql = "INSERT INTO plastic_usage (user_id, usage_date, plastic_bottles, plastic_covers, plastic_bags, other_plastic_items, notes, total_weight_g, eco_score, usage_status) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?) " +
                     "ON DUPLICATE KEY UPDATE " +
                     "plastic_bottles = VALUES(plastic_bottles), " +
                     "plastic_covers = VALUES(plastic_covers), " +
                     "plastic_bags = VALUES(plastic_bags), " +
                     "other_plastic_items = VALUES(other_plastic_items), " +
                     "notes = VALUES(notes), " +
                     "total_weight_g = VALUES(total_weight_g), " +
                     "eco_score = VALUES(eco_score), " +
                     "usage_status = VALUES(usage_status)";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection()) {
            boolean isH2 = conn.getMetaData().getDatabaseProductName().toLowerCase().contains("h2");
            if (isH2) {
                sql = "MERGE INTO plastic_usage (user_id, usage_date, plastic_bottles, plastic_covers, plastic_bags, other_plastic_items, notes, total_weight_g, eco_score, usage_status) " +
                      "KEY(user_id, usage_date) " +
                      "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            }
            
            try (PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                stmt.setInt(1, usage.getUserId());
                stmt.setDate(2, usage.getUsageDate());
                stmt.setInt(3, usage.getPlasticBottles());
                stmt.setInt(4, usage.getPlasticCovers());
                stmt.setInt(5, usage.getPlasticBags());
                stmt.setInt(6, usage.getOtherPlasticItems());
                stmt.setString(7, usage.getNotes());
                stmt.setDouble(8, usage.getTotalWeightG() != null ? usage.getTotalWeightG() : 0.0);
                stmt.setInt(9, usage.getEcoScore());
                stmt.setString(10, usage.getUsageStatus() != null ? usage.getUsageStatus() : "NORMAL");
                
                int affectedRows = stmt.executeUpdate();
                if (affectedRows > 0) {
                    try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                        if (generatedKeys.next()) {
                            usage.setUsageId(generatedKeys.getInt(1));
                        }
                    }
                    return true;
                }
                return false;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean insertUsageDetails(int usageId, int itemId, int quantity, double weightCalculated) {
        String sql = "INSERT INTO usage_details (usage_id, item_id, quantity, weight_calculated) VALUES (?, ?, ?, ?)";
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, usageId);
            stmt.setInt(2, itemId);
            stmt.setInt(3, quantity);
            stmt.setDouble(4, weightCalculated);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean updateWeightAndStatus(int usageId, double weightKg, String status) {
        String sql = "UPDATE plastic_usage SET weight_kg = ?, status = ? WHERE usage_id = ?";
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setDouble(1, weightKg);
            stmt.setString(2, status);
            stmt.setInt(3, usageId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<PlasticUsage> getRecentUsageByUserId(int userId, int limit) {
        List<PlasticUsage> usageList = new ArrayList<>();
        String sql = "SELECT * FROM plastic_usage WHERE user_id = ? ORDER BY usage_date DESC LIMIT ?";
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            stmt.setInt(2, limit);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    usageList.add(mapResultSetToUsage(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return usageList;
    }

    public PlasticUsage getUsageByDate(int userId, Date date) {
        String sql = "SELECT * FROM plastic_usage WHERE user_id = ? AND usage_date = ?";
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            stmt.setDate(2, date);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToUsage(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<PlasticUsage> getAllUsages() {
        List<PlasticUsage> usageList = new ArrayList<>();
        String sql = "SELECT * FROM plastic_usage ORDER BY usage_date DESC";
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                usageList.add(mapResultSetToUsage(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return usageList;
    }

    private PlasticUsage mapResultSetToUsage(ResultSet rs) throws SQLException {
        PlasticUsage usage = new PlasticUsage();
        usage.setUsageId(rs.getInt("usage_id"));
        usage.setUserId(rs.getInt("user_id"));
        usage.setUsageDate(rs.getDate("usage_date"));
        usage.setPlasticBottles(rs.getInt("plastic_bottles"));
        usage.setPlasticCovers(rs.getInt("plastic_covers"));
        usage.setPlasticBags(rs.getInt("plastic_bags"));
        usage.setOtherPlasticItems(rs.getInt("other_plastic_items"));
        usage.setTotalItems(rs.getInt("total_items"));
        usage.setNotes(rs.getString("notes"));
        
        Double weightKg = rs.getDouble("weight_kg");
        if (rs.wasNull()) weightKg = null;
        usage.setWeightKg(weightKg);
        
        try {
            usage.setTotalWeightG(rs.getDouble("total_weight_g"));
        } catch (SQLException e) {
            usage.setTotalWeightG(0.0);
        }
        
        try {
            usage.setEcoScore(rs.getInt("eco_score"));
        } catch (SQLException e) {
            usage.setEcoScore(100);
        }
        
        try {
            usage.setUsageStatus(rs.getString("usage_status"));
        } catch (SQLException e) {
            usage.setUsageStatus("NORMAL");
        }
        
        usage.setStatus(rs.getString("status"));
        usage.setCreatedAt(rs.getTimestamp("created_at"));
        
        populateDetailedItems(usage);
        return usage;
    }

    private void populateDetailedItems(PlasticUsage usage) {
        String sql = "SELECT d.detail_id, d.usage_id, d.item_id, d.quantity, d.weight_calculated, i.item_name " +
                     "FROM usage_details d JOIN plastic_items i ON d.item_id = i.item_id " +
                     "WHERE d.usage_id = ?";
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, usage.getUsageId());
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    UsageDetails detail = new UsageDetails();
                    detail.setDetailId(rs.getInt("detail_id"));
                    detail.setUsageId(rs.getInt("usage_id"));
                    detail.setItemId(rs.getInt("item_id"));
                    detail.setQuantity(rs.getInt("quantity"));
                    detail.setWeightCalculated(rs.getDouble("weight_calculated"));
                    detail.setItemName(rs.getString("item_name"));
                    usage.getDetailedItems().add(detail);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}

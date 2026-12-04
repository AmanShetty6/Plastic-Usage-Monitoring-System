package com.plastic.dao;

import com.plastic.database.MySQLDatabaseConnection;
import com.plastic.model.PlasticItem;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class PlasticItemDAO {
    private static final Logger logger = LoggerFactory.getLogger(PlasticItemDAO.class);

    public boolean createPlasticItem(PlasticItem item) {
        String sql = "INSERT INTO plastic_items (item_name, weight_per_item, daily_limit, status) VALUES (?, ?, ?, ?)";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            pstmt.setString(1, item.getItemName());
            pstmt.setDouble(2, item.getWeightPerItem());
            pstmt.setInt(3, item.getDailyLimit());
            pstmt.setString(4, item.getStatus());
            
            int affectedRows = pstmt.executeUpdate();
            
            if (affectedRows > 0) {
                try (ResultSet generatedKeys = pstmt.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        item.setItemId(generatedKeys.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            logger.error("Error creating plastic item: {}", e.getMessage());
        }
        return false;
    }

    public boolean updatePlasticItem(PlasticItem item) {
        String sql = "UPDATE plastic_items SET item_name = ?, weight_per_item = ?, daily_limit = ?, status = ? WHERE item_id = ?";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, item.getItemName());
            pstmt.setDouble(2, item.getWeightPerItem());
            pstmt.setInt(3, item.getDailyLimit());
            pstmt.setString(4, item.getStatus());
            pstmt.setInt(5, item.getItemId());
            
            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            logger.error("Error updating plastic item: {}", e.getMessage());
        }
        return false;
    }

    public boolean deletePlasticItem(int itemId) {
        String sql = "DELETE FROM plastic_items WHERE item_id = ?";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, itemId);
            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            logger.error("Error deleting plastic item: {}", e.getMessage());
        }
        return false;
    }

    public Optional<PlasticItem> getPlasticItemById(int itemId) {
        String sql = "SELECT * FROM plastic_items WHERE item_id = ?";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, itemId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapResultSetToItem(rs));
                }
            }
        } catch (SQLException e) {
            logger.error("Error getting plastic item by ID: {}", e.getMessage());
        }
        return Optional.empty();
    }

    public Optional<PlasticItem> getPlasticItemByName(String itemName) {
        String sql = "SELECT * FROM plastic_items WHERE item_name = ?";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, itemName);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapResultSetToItem(rs));
                }
            }
        } catch (SQLException e) {
            logger.error("Error getting plastic item by name: {}", e.getMessage());
        }
        return Optional.empty();
    }

    public List<PlasticItem> getAllPlasticItems() {
        List<PlasticItem> items = new ArrayList<>();
        String sql = "SELECT * FROM plastic_items ORDER BY item_name ASC";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                items.add(mapResultSetToItem(rs));
            }
        } catch (SQLException e) {
            logger.error("Error getting all plastic items: {}", e.getMessage());
        }
        return items;
    }

    public List<PlasticItem> getActivePlasticItems() {
        List<PlasticItem> items = new ArrayList<>();
        String sql = "SELECT * FROM plastic_items WHERE status = 'ACTIVE' ORDER BY item_name ASC";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                items.add(mapResultSetToItem(rs));
            }
        } catch (SQLException e) {
            logger.error("Error getting active plastic items: {}", e.getMessage());
        }
        return items;
    }

    private PlasticItem mapResultSetToItem(ResultSet rs) throws SQLException {
        PlasticItem item = new PlasticItem();
        item.setItemId(rs.getInt("item_id"));
        item.setItemName(rs.getString("item_name"));
        item.setWeightPerItem(rs.getDouble("weight_per_item"));
        item.setDailyLimit(rs.getInt("daily_limit"));
        item.setStatus(rs.getString("status"));
        item.setCreatedAt(rs.getTimestamp("created_at"));
        return item;
    }
}

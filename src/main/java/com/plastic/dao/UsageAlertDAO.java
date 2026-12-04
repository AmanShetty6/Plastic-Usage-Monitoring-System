package com.plastic.dao;

import com.plastic.database.MySQLDatabaseConnection;
import com.plastic.model.UsageAlert;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class UsageAlertDAO {
    private static final Logger logger = LoggerFactory.getLogger(UsageAlertDAO.class);

    public boolean createAlert(UsageAlert alert) {
        String sql = "INSERT INTO usage_alerts (user_id, alert_date, alert_type, message) VALUES (?, ?, ?, ?)";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            pstmt.setInt(1, alert.getUserId());
            pstmt.setDate(2, alert.getAlertDate());
            pstmt.setString(3, alert.getAlertType());
            pstmt.setString(4, alert.getMessage());
            
            int affectedRows = pstmt.executeUpdate();
            
            if (affectedRows > 0) {
                try (ResultSet generatedKeys = pstmt.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        alert.setAlertId(generatedKeys.getInt(1));
                    }
                }
                logger.info("Alert created successfully for user {}", alert.getUserId());
                return true;
            }
        } catch (SQLException e) {
            logger.error("Error creating alert: {}", e.getMessage());
        }
        return false;
    }

    public Optional<UsageAlert> getAlertById(int alertId) {
        String sql = "SELECT * FROM usage_alerts WHERE alert_id = ?";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, alertId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapResultSetToAlert(rs));
                }
            }
        } catch (SQLException e) {
            logger.error("Error getting alert by ID: {}", e.getMessage());
        }
        return Optional.empty();
    }

    public List<UsageAlert> getAlertsByUserId(int userId) {
        List<UsageAlert> alerts = new ArrayList<>();
        String sql = "SELECT * FROM usage_alerts WHERE user_id = ? ORDER BY created_at DESC";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    alerts.add(mapResultSetToAlert(rs));
                }
            }
        } catch (SQLException e) {
            logger.error("Error getting alerts by user ID: {}", e.getMessage());
        }
        return alerts;
    }

    public List<UsageAlert> getUnreadAlerts(int userId) {
        List<UsageAlert> alerts = new ArrayList<>();
        String sql = "SELECT * FROM usage_alerts WHERE user_id = ? AND is_read = FALSE ORDER BY created_at DESC";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    alerts.add(mapResultSetToAlert(rs));
                }
            }
        } catch (SQLException e) {
            logger.error("Error getting unread alerts: {}", e.getMessage());
        }
        return alerts;
    }

    public boolean markAsRead(int alertId) {
        String sql = "UPDATE usage_alerts SET is_read = TRUE WHERE alert_id = ?";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, alertId);
            
            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            logger.error("Error marking alert as read: {}", e.getMessage());
        }
        return false;
    }

    public boolean markAllAsRead(int userId) {
        String sql = "UPDATE usage_alerts SET is_read = TRUE WHERE user_id = ? AND is_read = FALSE";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            
            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            logger.error("Error marking all alerts as read: {}", e.getMessage());
        }
        return false;
    }

    public boolean deleteAlert(int alertId) {
        String sql = "DELETE FROM usage_alerts WHERE alert_id = ?";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, alertId);
            
            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            logger.error("Error deleting alert: {}", e.getMessage());
        }
        return false;
    }

    public int getUnreadCount(int userId) {
        String sql = "SELECT COUNT(*) as count FROM usage_alerts WHERE user_id = ? AND is_read = FALSE";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("count");
                }
            }
        } catch (SQLException e) {
            logger.error("Error getting unread alert count: {}", e.getMessage());
        }
        return 0;
    }

    private UsageAlert mapResultSetToAlert(ResultSet rs) throws SQLException {
        UsageAlert alert = new UsageAlert();
        alert.setAlertId(rs.getInt("alert_id"));
        alert.setUserId(rs.getInt("user_id"));
        alert.setAlertDate(rs.getDate("alert_date"));
        alert.setAlertType(rs.getString("alert_type"));
        alert.setMessage(rs.getString("message"));
        alert.setRead(rs.getBoolean("is_read"));
        alert.setCreatedAt(rs.getTimestamp("created_at"));
        return alert;
    }
}

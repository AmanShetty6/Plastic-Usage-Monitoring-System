package com.plastic.dao;

import com.plastic.database.MySQLDatabaseConnection;
import com.plastic.model.Complaint;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ComplaintDAO {
    private static final Logger logger = LoggerFactory.getLogger(ComplaintDAO.class);

    public boolean createComplaint(Complaint complaint) {
        String sql = "INSERT INTO complaints (user_id, complaint_text, status) VALUES (?, ?, ?)";

        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            pstmt.setInt(1, complaint.getUserId());
            pstmt.setString(2, complaint.getComplaintText());
            pstmt.setString(3, complaint.getStatus());

            int affectedRows = pstmt.executeUpdate();

            if (affectedRows > 0) {
                try (ResultSet generatedKeys = pstmt.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        complaint.setComplaintId(generatedKeys.getInt(1));
                    }
                }
                logger.info("Complaint recorded for user {}", complaint.getUserId());
                return true;
            }
        } catch (SQLException e) {
            logger.error("Error creating complaint: {}", e.getMessage());
        }
        return false;
    }

    public List<Complaint> getRecentComplaints(int limit) {
        List<Complaint> complaints = new ArrayList<>();
        String sql = "SELECT c.*, u.full_name FROM complaints c JOIN users u ON c.user_id = u.user_id ORDER BY c.created_at DESC LIMIT ?";

        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, limit);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Complaint complaint = new Complaint();
                    complaint.setComplaintId(rs.getInt("complaint_id"));
                    complaint.setUserId(rs.getInt("user_id"));
                    complaint.setComplaintText(rs.getString("complaint_text"));
                    complaint.setStatus(rs.getString("status"));
                    complaint.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
                    complaint.setUserName(rs.getString("full_name"));
                    complaints.add(complaint);
                }
            }
        } catch (SQLException e) {
            logger.error("Error getting recent complaints: {}", e.getMessage());
        }
        return complaints;
    }
    
    public int getTotalComplaintsCount() {
        String sql = "SELECT COUNT(*) as count FROM complaints";
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            if (rs.next()) {
                return rs.getInt("count");
            }
        } catch (SQLException e) {
            logger.error("Error getting total complaints count: {}", e.getMessage());
        }
        return 0;
    }
}

package com.plastic.dao;

import com.plastic.database.MySQLDatabaseConnection;
import com.plastic.model.ReductionSuggestion;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class ReductionSuggestionDAO {
    private static final Logger logger = LoggerFactory.getLogger(ReductionSuggestionDAO.class);

    public boolean createSuggestion(ReductionSuggestion suggestion) {
        String sql = "INSERT INTO reduction_suggestions (user_id, category, title, description, " +
                     "impact_level, estimated_reduction, is_implemented, created_at) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            pstmt.setInt(1, suggestion.getUserId());
            pstmt.setString(2, suggestion.getCategory());
            pstmt.setString(3, suggestion.getTitle());
            pstmt.setString(4, suggestion.getDescription());
            pstmt.setString(5, suggestion.getImpactLevel());
            pstmt.setInt(6, suggestion.getEstimatedReduction());
            pstmt.setBoolean(7, suggestion.isImplemented());
            pstmt.setDate(8, Date.valueOf(suggestion.getCreatedAt()));

            int affectedRows = pstmt.executeUpdate();

            if (affectedRows > 0) {
                try (ResultSet generatedKeys = pstmt.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        suggestion.setSuggestionId(generatedKeys.getInt(1));
                    }
                }
                logger.info("Reduction suggestion created for user {}", suggestion.getUserId());
                return true;
            }
        } catch (SQLException e) {
            logger.error("Error creating reduction suggestion: {}", e.getMessage());
        }
        return false;
    }

    public List<ReductionSuggestion> getSuggestionsByUserId(int userId) {
        List<ReductionSuggestion> suggestions = new ArrayList<>();
        String sql = "SELECT * FROM reduction_suggestions WHERE user_id = ? ORDER BY created_at DESC";

        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, userId);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    suggestions.add(mapResultSetToSuggestion(rs));
                }
            }
        } catch (SQLException e) {
            logger.error("Error getting suggestions by user ID: {}", e.getMessage());
        }
        return suggestions;
    }

    public List<ReductionSuggestion> getPendingSuggestionsByUserId(int userId) {
        List<ReductionSuggestion> suggestions = new ArrayList<>();
        String sql = "SELECT * FROM reduction_suggestions WHERE user_id = ? AND is_implemented = FALSE ORDER BY created_at DESC";

        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, userId);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    suggestions.add(mapResultSetToSuggestion(rs));
                }
            }
        } catch (SQLException e) {
            logger.error("Error getting pending suggestions: {}", e.getMessage());
        }
        return suggestions;
    }

    public List<ReductionSuggestion> getImplementedSuggestionsByUserId(int userId) {
        List<ReductionSuggestion> suggestions = new ArrayList<>();
        String sql = "SELECT * FROM reduction_suggestions WHERE user_id = ? AND is_implemented = TRUE ORDER BY implemented_date DESC";

        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, userId);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    suggestions.add(mapResultSetToSuggestion(rs));
                }
            }
        } catch (SQLException e) {
            logger.error("Error getting implemented suggestions: {}", e.getMessage());
        }
        return suggestions;
    }

    public boolean markAsImplemented(int suggestionId) {
        String sql = "UPDATE reduction_suggestions SET is_implemented = TRUE, implemented_date = ? WHERE suggestion_id = ?";

        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setDate(1, Date.valueOf(LocalDate.now()));
            pstmt.setInt(2, suggestionId);

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            logger.error("Error marking suggestion as implemented: {}", e.getMessage());
        }
        return false;
    }

    public boolean deleteSuggestion(int suggestionId) {
        String sql = "DELETE FROM reduction_suggestions WHERE suggestion_id = ?";

        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, suggestionId);
            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            logger.error("Error deleting suggestion: {}", e.getMessage());
        }
        return false;
    }

    public Optional<ReductionSuggestion> getSuggestionById(int suggestionId) {
        String sql = "SELECT * FROM reduction_suggestions WHERE suggestion_id = ?";

        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, suggestionId);

            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapResultSetToSuggestion(rs));
                }
            }
        } catch (SQLException e) {
            logger.error("Error getting suggestion by ID: {}", e.getMessage());
        }
        return Optional.empty();
    }

    public int getTotalEstimatedReduction(int userId) {
        String sql = "SELECT COALESCE(SUM(estimated_reduction), 0) as total FROM reduction_suggestions " +
                     "WHERE user_id = ? AND is_implemented = TRUE";

        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, userId);

            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("total");
                }
            }
        } catch (SQLException e) {
            logger.error("Error getting total estimated reduction: {}", e.getMessage());
        }
        return 0;
    }

    private ReductionSuggestion mapResultSetToSuggestion(ResultSet rs) throws SQLException {
        ReductionSuggestion suggestion = new ReductionSuggestion();
        suggestion.setSuggestionId(rs.getInt("suggestion_id"));
        suggestion.setUserId(rs.getInt("user_id"));
        suggestion.setCategory(rs.getString("category"));
        suggestion.setTitle(rs.getString("title"));
        suggestion.setDescription(rs.getString("description"));
        suggestion.setImpactLevel(rs.getString("impact_level"));
        suggestion.setEstimatedReduction(rs.getInt("estimated_reduction"));
        suggestion.setImplemented(rs.getBoolean("is_implemented"));
        Date createdDate = rs.getDate("created_at");
        if (createdDate != null) {
            suggestion.setCreatedAt(createdDate.toLocalDate());
        }
        Date implDate = rs.getDate("implemented_date");
        if (implDate != null) {
            suggestion.setImplementedDate(implDate.toLocalDate());
        }
        return suggestion;
    }
}

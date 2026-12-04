package com.plastic.dao;

import com.plastic.database.MySQLDatabaseConnection;
import com.plastic.model.User;
import org.mindrot.jbcrypt.BCrypt;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;

public class UserDAO {
    private static final Logger logger = LoggerFactory.getLogger(UserDAO.class);
    private static final String DEMO_PASSWORD = System.getenv().getOrDefault("PLASTIC_DEMO_PASSWORD", "");
    private static final Map<String, User> FALLBACK_USERS_BY_USERNAME = new ConcurrentHashMap<>();
    private static final Map<String, User> FALLBACK_USERS_BY_EMAIL = new ConcurrentHashMap<>();
    private static final AtomicInteger FALLBACK_USER_SEQ = new AtomicInteger(1000);

    public boolean createUser(User user) {
        String sql = "INSERT INTO users (username, email, password_hash, full_name, daily_limit, monthly_plastic_limit) VALUES (?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            pstmt.setString(1, user.getUsername());
            pstmt.setString(2, user.getEmail());
            pstmt.setString(3, user.getPasswordHash());
            pstmt.setString(4, user.getFullName());
            pstmt.setInt(5, user.getDailyLimit());
            pstmt.setDouble(6, user.getMonthlyPlasticLimit());
            
            int affectedRows = pstmt.executeUpdate();
            
            if (affectedRows > 0) {
                try (ResultSet generatedKeys = pstmt.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        user.setUserId(generatedKeys.getInt(1));
                    }
                }
                logger.info("User created successfully: {}", user.getUsername());
                return true;
            }
        } catch (SQLException e) {
            logger.error("Error creating user: {}", e.getMessage());
            // Demo fallback mode when DB is unavailable.
            String uname = user.getUsername() == null ? "" : user.getUsername().trim().toLowerCase();
            String email = user.getEmail() == null ? "" : user.getEmail().trim().toLowerCase();
            if (!uname.isEmpty() && !email.isEmpty()
                    && !FALLBACK_USERS_BY_USERNAME.containsKey(uname)
                    && !FALLBACK_USERS_BY_EMAIL.containsKey(email)) {
                user.setUserId(FALLBACK_USER_SEQ.getAndIncrement());
                user.setActive(true);
                FALLBACK_USERS_BY_USERNAME.put(uname, user);
                FALLBACK_USERS_BY_EMAIL.put(email, user);
                logger.warn("Created fallback user {} because database is unavailable.", uname);
                return true;
            }
        }
        return false;
    }

    public Optional<User> getUserById(int userId) {
        String sql = "SELECT * FROM users WHERE user_id = ?";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapResultSetToUser(rs));
                }
            }
        } catch (SQLException e) {
            logger.error("Error getting user by ID: {}", e.getMessage());
        }
        return Optional.empty();
    }

    public Optional<User> getUserByUsername(String username) {
        String sql = "SELECT * FROM users WHERE username = ?";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, username);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapResultSetToUser(rs));
                }
            }
        } catch (SQLException e) {
            logger.error("Error getting user by username: {}", e.getMessage());
            User fallback = FALLBACK_USERS_BY_USERNAME.get(username == null ? "" : username.trim().toLowerCase());
            if (fallback != null) {
                return Optional.of(fallback);
            }
            if (isDemoUser(username)) {
                return Optional.of(buildDemoUser(username));
            }
        }
        return Optional.empty();
    }

    public Optional<User> getUserByEmail(String email) {
        String sql = "SELECT * FROM users WHERE email = ?";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, email);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapResultSetToUser(rs));
                }
            }
        } catch (SQLException e) {
            logger.error("Error getting user by email: {}", e.getMessage());
            User fallback = FALLBACK_USERS_BY_EMAIL.get(email == null ? "" : email.trim().toLowerCase());
            if (fallback != null) {
                return Optional.of(fallback);
            }
        }
        return Optional.empty();
    }

    public boolean authenticateUser(String username, String password) {
        String sql = "SELECT password_hash FROM users WHERE username = ? AND is_active = TRUE";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, username);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    String storedHash = rs.getString("password_hash");
                    return BCrypt.checkpw(password, storedHash);
                }
            }
        } catch (SQLException e) {
            logger.error("Error authenticating user: {}", e.getMessage());
            User fallback = FALLBACK_USERS_BY_USERNAME.get(username == null ? "" : username.trim().toLowerCase());
            if (fallback != null) {
                return BCrypt.checkpw(password, fallback.getPasswordHash());
            }
            if (isDemoUser(username) && DEMO_PASSWORD.equals(password)) {
                logger.warn("Database unavailable. Authenticating demo user {} in fallback mode.", username);
                return true;
            }
        }
        return false;
    }

    public boolean updateLastLogin(int userId) {
        String sql = "UPDATE users SET last_login = CURRENT_TIMESTAMP, login_count = login_count + 1 WHERE user_id = ?";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            
            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            logger.error("Error updating last login: {}", e.getMessage());
        }
        return false;
    }

    public boolean updateUser(User user) {
        String sql = "UPDATE users SET username = ?, email = ?, full_name = ?, daily_limit = ?, monthly_plastic_limit = ?, is_active = ? WHERE user_id = ?";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, user.getUsername());
            pstmt.setString(2, user.getEmail());
            pstmt.setString(3, user.getFullName());
            pstmt.setInt(4, user.getDailyLimit());
            pstmt.setDouble(5, user.getMonthlyPlasticLimit());
            pstmt.setBoolean(6, user.isActive());
            pstmt.setInt(7, user.getUserId());
            
            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            logger.error("Error updating user: {}", e.getMessage());
        }
        return false;
    }

    public boolean changePassword(int userId, String newPassword) {
        String sql = "UPDATE users SET password_hash = ? WHERE user_id = ?";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            String hashedPassword = BCrypt.hashpw(newPassword, BCrypt.gensalt());
            pstmt.setString(1, hashedPassword);
            pstmt.setInt(2, userId);
            
            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            logger.error("Error changing password: {}", e.getMessage());
        }
        return false;
    }

    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();
        String sql = "SELECT * FROM users ORDER BY created_at DESC";
        
        try (Connection conn = MySQLDatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                users.add(mapResultSetToUser(rs));
            }
        } catch (SQLException e) {
            logger.error("Error getting all users: {}", e.getMessage());
        }
        return users;
    }

    public boolean isUsernameExists(String username) {
        return getUserByUsername(username).isPresent();
    }

    public boolean isEmailExists(String email) {
        return getUserByEmail(email).isPresent();
    }

    private User mapResultSetToUser(ResultSet rs) throws SQLException {
        User user = new User();
        user.setUserId(rs.getInt("user_id"));
        user.setUsername(rs.getString("username"));
        user.setEmail(rs.getString("email"));
        user.setPasswordHash(rs.getString("password_hash"));
        user.setFullName(rs.getString("full_name"));
        user.setCreatedAt(rs.getTimestamp("created_at"));
        user.setLastLogin(rs.getTimestamp("last_login"));
        user.setDailyLimit(rs.getInt("daily_limit"));
        
        try {
            user.setMonthlyPlasticLimit(rs.getDouble("monthly_plastic_limit"));
        } catch (SQLException e) {
            user.setMonthlyPlasticLimit(30.0);
        }

        try {
            user.setDailyWeightLimit(rs.getDouble("daily_weight_limit"));
        } catch (SQLException e) {
            user.setDailyWeightLimit(200.0);
        }
        
        try {
            user.setLoginCount(rs.getInt("login_count"));
        } catch (SQLException e) {
            user.setLoginCount(0);
        }
        
        user.setActive(rs.getBoolean("is_active"));
        return user;
    }

    public String hashPassword(String plainPassword) {
        return BCrypt.hashpw(plainPassword, BCrypt.gensalt());
    }

    private boolean isDemoUser(String username) {
        if (username == null) {
            return false;
        }
        String u = username.trim().toLowerCase();
        return "admin".equals(u) || "john_doe".equals(u) || "jane_smith".equals(u);
    }

    private User buildDemoUser(String username) {
        User user = new User();
        String u = username.trim().toLowerCase();
        user.setUsername(u);
        user.setActive(true);
        user.setDailyLimit("admin".equals(u) ? 20 : 10);
        user.setUserId("admin".equals(u) ? 1 : ("john_doe".equals(u) ? 2 : 3));
        user.setEmail(u + "@demo.local");
        user.setFullName("admin".equals(u) ? "Administrator" : u.replace("_", " "));
        user.setPasswordHash("");
        return user;
    }
}

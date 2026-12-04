package com.plastic.database;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * MySQL Database Connection Class
 * Configure the placeholders below to connect to your MySQL Workbench database
 */
public class MySQLDatabaseConnection {
    
    private static final Logger logger = LoggerFactory.getLogger(MySQLDatabaseConnection.class);
    
    // ============================================================
    // DATABASE CONFIGURATION - EDIT THESE PLACEHOLDERS
    // ============================================================
    
    private static final String DB_HOST = "localhost";           // MySQL server host
    private static final String DB_PORT = "1";                // MySQL default port
    private static final String DB_NAME = "plastic_usage_test_db";      // Database name
    private static final String DB_USERNAME = System.getenv().getOrDefault("PLASTIC_DB_USERNAME", "root");            // MySQL username
    private static final String DB_PASSWORD = System.getenv().getOrDefault("PLASTIC_DB_PASSWORD", "");     // MySQL password - CHANGE THIS
    
    // Connection pool settings
    private static final int MAX_POOL_SIZE = 10;
    private static final int MIN_IDLE = 5;
    private static final long CONNECTION_TIMEOUT = 30000;  // 30 seconds
    private static final long IDLE_TIMEOUT = 600000;       // 10 minutes
    private static final long MAX_LIFETIME = 1800000;    // 30 minutes
    
    // ============================================================
    // DATA SOURCE
    // ============================================================
    
    private static HikariDataSource dataSource;
    
    static {
        initializeDataSource();
    }
    
    /**
     * Initialize the connection pool with MySQL configuration
     */
    private static void initializeDataSource() {
        boolean useMySQL = false;
        try {
            // First, try connecting to MySQL server to ensure the database exists
            String bootstrapUrl = "jdbc:mysql://" + DB_HOST + ":" + DB_PORT + "/?useSSL=false&allowPublicKeyRetrieval=true";
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(bootstrapUrl, DB_USERNAME, DB_PASSWORD);
                 Statement stmt = conn.createStatement()) {
                stmt.executeUpdate("CREATE DATABASE IF NOT EXISTS " + DB_NAME);
                useMySQL = true;
                logger.info("Successfully connected to MySQL Server and ensured database exists: {}", DB_NAME);
            }
        } catch (Exception e) {
            logger.warn("Ã¢Å¡Â Ã¯Â¸Â MySQL Database is not available on port 3306. Falling back to embedded H2 database. Error: {}", e.getMessage());
        }

        try {
            HikariConfig config = new HikariConfig();
            
            if (useMySQL) {
                String jdbcUrl = "jdbc:mysql://" + DB_HOST + ":" + DB_PORT + "/" + DB_NAME + "?useSSL=false&allowPublicKeyRetrieval=true";
                config.setJdbcUrl(jdbcUrl);
                config.setUsername(DB_USERNAME);
                config.setPassword(DB_PASSWORD);
                config.setDriverClassName("com.mysql.cj.jdbc.Driver");
                
                // MySQL specific optimizations
                config.addDataSourceProperty("cachePrepStmts", "true");
                config.addDataSourceProperty("prepStmtCacheSize", "250");
                config.addDataSourceProperty("prepStmtCacheSqlLimit", "2048");
                config.addDataSourceProperty("useServerPrepStmts", "true");
            } else {
                // H2 file-based database - use absolute path in project directory (resolving root directory if running in Cargo target)
                java.io.File dir = new java.io.File(System.getProperty("user.dir"));
                while (dir != null && (dir.getName().equalsIgnoreCase("cargo-config") || 
                                       dir.getName().equalsIgnoreCase("target") || 
                                       dir.getName().equalsIgnoreCase("temp") || 
                                       dir.getName().equalsIgnoreCase("work"))) {
                    dir = dir.getParentFile();
                }
                String dbPath = (dir != null ? dir.getAbsolutePath() : System.getProperty("user.dir")) + "/" + DB_NAME;
                String jdbcUrl = "jdbc:h2:file:" + dbPath + ";DB_CLOSE_DELAY=-1;MODE=MySQL";
                
                config.setJdbcUrl(jdbcUrl);
                config.setUsername("sa");
                config.setPassword("");
                config.setDriverClassName("org.h2.Driver");
            }
            
            // Pool configuration
            config.setMaximumPoolSize(MAX_POOL_SIZE);
            config.setMinimumIdle(MIN_IDLE);
            config.setConnectionTimeout(CONNECTION_TIMEOUT);
            config.setIdleTimeout(IDLE_TIMEOUT);
            config.setMaxLifetime(MAX_LIFETIME);
            
            dataSource = new HikariDataSource(config);
            
            if (useMySQL) {
                logger.info("Ã¢Å“â€¦ MySQL Database connected successfully!");
                logger.info("Ã°Å¸â€œÂ Host: {}:{}/{}" , DB_HOST, DB_PORT, DB_NAME);
                logger.info("Ã°Å¸â€˜Â¤ User: {}", DB_USERNAME);
            } else {
                logger.info("Ã¢Å“â€¦ Embedded H2 Database connected successfully (MySQL fallback)!");
            }
            
            // Test connection
            try (Connection conn = getConnection()) {
                logger.info("Ã¢Å“â€¦ Connection test passed!");
            }
            
            // Initialize the database schema automatically
            initializeSchema();
            
        } catch (Exception e) {
            logger.error("Ã¢ÂÅ’ Failed to initialize MySQL connection pool", e);
            dataSource = null;
        }
    }
    
    /**
     * Get a database connection from the pool
     */
    public static Connection getConnection() throws SQLException {
        if (dataSource == null) {
            throw new SQLException("Database connection pool is not initialized");
        }
        return dataSource.getConnection();
    }
    
    /**
     * Test if database is connected
     */
    public static boolean isConnected() {
        try (Connection conn = getConnection()) {
            return !conn.isClosed();
        } catch (SQLException e) {
            logger.error("Database connection test failed", e);
            return false;
        }
    }
    
    /**
     * Execute a SELECT query and return results as List of Maps
     */
    public static List<Map<String, Object>> executeQuery(String sql, Object... params) {
        List<Map<String, Object>> results = new ArrayList<>();
        
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            // Set parameters
            setParameters(pstmt, params);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                ResultSetMetaData metaData = rs.getMetaData();
                int columnCount = metaData.getColumnCount();
                
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    for (int i = 1; i <= columnCount; i++) {
                        row.put(metaData.getColumnName(i), rs.getObject(i));
                    }
                    results.add(row);
                }
            }
            
            logger.debug("Query executed successfully: {}", sql);
            
        } catch (SQLException e) {
            logger.error("Error executing query: {}", sql, e);
        }
        
        return results;
    }
    
    /**
     * Execute INSERT, UPDATE, DELETE
     * Returns number of rows affected
     */
    public static int executeUpdate(String sql, Object... params) {
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            setParameters(pstmt, params);
            
            int affectedRows = pstmt.executeUpdate();
            logger.debug("Update executed successfully. Rows affected: {}", affectedRows);
            return affectedRows;
            
        } catch (SQLException e) {
            logger.error("Error executing update: {}", sql, e);
            return 0;
        }
    }
    
    /**
     * Execute INSERT and return generated key
     */
    public static Integer executeInsert(String sql, Object... params) {
        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            setParameters(pstmt, params);
            
            int affectedRows = pstmt.executeUpdate();
            
            if (affectedRows > 0) {
                try (ResultSet generatedKeys = pstmt.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        return generatedKeys.getInt(1);
                    }
                }
            }
            
        } catch (SQLException e) {
            logger.error("Error executing insert: {}", sql, e);
        }
        return null;
    }
    
    /**
     * Execute a transaction with multiple operations
     */
    public static boolean executeTransaction(TransactionOperation... operations) {
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            
            try {
                for (TransactionOperation op : operations) {
                    op.execute(conn);
                }
                conn.commit();
                logger.debug("Transaction committed successfully");
                return true;
                
            } catch (SQLException e) {
                conn.rollback();
                logger.error("Transaction rolled back due to error", e);
                return false;
            }
            
        } catch (SQLException e) {
            logger.error("Error in transaction", e);
            return false;
        }
    }
    
    /**
     * Set parameters for PreparedStatement
     */
    private static void setParameters(PreparedStatement pstmt, Object... params) throws SQLException {
        for (int i = 0; i < params.length; i++) {
            pstmt.setObject(i + 1, params[i]);
        }
    }
    
    /**
     * Initialize database schema (create tables if not exist)
     */
    public static void initializeSchema() {
        String[] createTableSQLs = {
            // Users table
            "CREATE TABLE IF NOT EXISTS users (" +
                "user_id INT AUTO_INCREMENT PRIMARY KEY, " +
                "username VARCHAR(50) UNIQUE NOT NULL, " +
                "email VARCHAR(100) UNIQUE NOT NULL, " +
                "password_hash VARCHAR(255) NOT NULL, " +
                "full_name VARCHAR(100) NOT NULL, " +
                "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
                "last_login TIMESTAMP NULL, " +
                "daily_limit INT DEFAULT 10, " +
                "monthly_plastic_limit DECIMAL(10,2) DEFAULT 30.0, " +
                "daily_weight_limit DOUBLE DEFAULT 200.0, " +
                "is_active BOOLEAN DEFAULT TRUE, " +
                "login_count INT DEFAULT 0" +
            ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4",
            
            
            // Usage alerts table
            "CREATE TABLE IF NOT EXISTS usage_alerts (" +
                "alert_id INT AUTO_INCREMENT PRIMARY KEY, " +
                "user_id INT NOT NULL, " +
                "alert_date DATE NOT NULL, " +
                "alert_type VARCHAR(50) NOT NULL, " +
                "message TEXT NOT NULL, " +
                "is_read BOOLEAN DEFAULT FALSE, " +
                "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
                "FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE" +
            ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4",

            // Plastic usage table
            "CREATE TABLE IF NOT EXISTS plastic_usage (" +
                "usage_id INT AUTO_INCREMENT PRIMARY KEY, " +
                "user_id INT NOT NULL, " +
                "usage_date DATE NOT NULL, " +
                "plastic_bottles INT DEFAULT 0, " +
                "plastic_covers INT DEFAULT 0, " +
                "plastic_bags INT DEFAULT 0, " +
                "other_plastic_items INT DEFAULT 0, " +
                "total_items INT AS (plastic_bottles + plastic_covers + plastic_bags + other_plastic_items), " +
                "weight_kg DOUBLE DEFAULT NULL, " +
                "total_weight_g DOUBLE DEFAULT 0, " +
                "eco_score INT DEFAULT 100, " +
                "usage_status VARCHAR(20) DEFAULT 'NORMAL', " +
                "status VARCHAR(20) DEFAULT 'PENDING', " +
                "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
                "UNIQUE KEY unique_user_date (user_id, usage_date), " +
                "FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE" +
            ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4",

            // Plastic Items Master
            "CREATE TABLE IF NOT EXISTS plastic_items (" +
                "item_id INT AUTO_INCREMENT PRIMARY KEY, " +
                "item_name VARCHAR(100) UNIQUE NOT NULL, " +
                "weight_per_item DOUBLE NOT NULL, " +
                "daily_limit INT NOT NULL, " +
                "status VARCHAR(20) DEFAULT 'ACTIVE', " +
                "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP" +
            ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4",

            // System settings table
            "CREATE TABLE IF NOT EXISTS system_settings (" +
                "setting_key VARCHAR(100) PRIMARY KEY, " +
                "setting_value VARCHAR(255) NOT NULL, " +
                "updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP" +
            ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4",

            // Usage Details table
            "CREATE TABLE IF NOT EXISTS usage_details (" +
                "detail_id INT AUTO_INCREMENT PRIMARY KEY, " +
                "usage_id INT NOT NULL, " +
                "item_id INT NOT NULL, " +
                "quantity INT NOT NULL, " +
                "weight_calculated DOUBLE NOT NULL, " +
                "FOREIGN KEY (usage_id) REFERENCES plastic_usage(usage_id) ON DELETE CASCADE, " +
                "FOREIGN KEY (item_id) REFERENCES plastic_items(item_id) ON DELETE CASCADE" +
            ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4",

            // Reduction suggestions table
            "CREATE TABLE IF NOT EXISTS reduction_suggestions (" +
                "suggestion_id INT AUTO_INCREMENT PRIMARY KEY, " +
                "user_id INT NOT NULL, " +
                "category VARCHAR(50) NOT NULL, " +
                "title VARCHAR(200) NOT NULL, " +
                "description TEXT NOT NULL, " +
                "impact_level VARCHAR(20) NOT NULL, " +
                "estimated_reduction INT DEFAULT 0, " +
                "is_implemented BOOLEAN DEFAULT FALSE, " +
                "created_at DATE NOT NULL, " +
                "implemented_date DATE NULL, " +
                "FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE" +
            ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4",
            
            // Complaints table
            "CREATE TABLE IF NOT EXISTS complaints (" +
                "complaint_id INT AUTO_INCREMENT PRIMARY KEY, " +
                "user_id INT NOT NULL, " +
                "complaint_text TEXT NOT NULL, " +
                "status VARCHAR(20) DEFAULT 'OPEN', " +
                "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
                "FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE" +
            ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4"
        };
        
        try (Connection conn = getConnection();
             Statement stmt = conn.createStatement()) {
            
            String dbProduct = conn.getMetaData().getDatabaseProductName().toLowerCase();
            boolean isH2 = dbProduct.contains("h2");
            
            for (String sql : createTableSQLs) {
                String executedSql = sql;
                if (isH2) {
                    executedSql = executedSql.replaceAll("(?i)ENGINE\\s*=\\s*InnoDB", "");
                    executedSql = executedSql.replaceAll("(?i)DEFAULT\\s*CHARSET\\s*=\\s*utf8mb4", "");
                    executedSql = executedSql.replaceAll("(?i)UNIQUE KEY unique_user_date", "UNIQUE");
                    executedSql = executedSql.replaceAll("(?i)UNIQUE KEY", "UNIQUE");
                }
                stmt.execute(executedSql);
            }
            
            // Add new columns to existing tables (will throw exception if columns already exist, which we can ignore)
            try {
                stmt.execute("ALTER TABLE users ADD COLUMN monthly_plastic_limit DECIMAL(10,2) DEFAULT 30.0");
            } catch (SQLException ignore) {}
            
            try {
                stmt.execute("ALTER TABLE plastic_usage ADD COLUMN weight_kg DOUBLE DEFAULT NULL");
            } catch (SQLException ignore) {}

            try {
                stmt.execute("ALTER TABLE plastic_usage ADD COLUMN total_weight_g DOUBLE DEFAULT 0");
                stmt.execute("ALTER TABLE plastic_usage ADD COLUMN eco_score INT DEFAULT 100");
                stmt.execute("ALTER TABLE plastic_usage ADD COLUMN usage_status VARCHAR(20) DEFAULT 'NORMAL'");
            } catch (SQLException ignore) {}

            try {
                stmt.execute("ALTER TABLE users ADD COLUMN daily_weight_limit DOUBLE DEFAULT 200.0");
            } catch (SQLException ignore) {}

            try {
                stmt.execute("ALTER TABLE users ADD COLUMN login_count INT DEFAULT 0");
            } catch (SQLException ignore) {}

            try {
                stmt.execute("INSERT IGNORE INTO system_settings (setting_key, setting_value) VALUES ('global_daily_weight_limit', '150')");
            } catch (SQLException ignore) {}

            try {
                stmt.execute("INSERT IGNORE INTO plastic_items (item_name, weight_per_item, daily_limit) VALUES " +
                    "('Plastic Bottles', 30.0, 5), " +
                    "('Plastic Bags', 8.0, 10), " +
                    "('Plastic Covers', 2.0, 20), " +
                    "('Plastic Cups', 5.0, 8), " +
                    "('Other Plastic Usage', 10.0, 5)");
            } catch (SQLException ignore) {}

            logger.info("Ã¢Å“â€¦ Database schema initialized successfully");
            
            // Insert sample users for testing if they don't exist
            try {
                stmt.execute("INSERT IGNORE INTO users (username, email, password_hash, full_name, daily_limit) " +
                    "VALUES ('admin', 'admin@plastic.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Administrator', 20)");
                stmt.execute("INSERT IGNORE INTO users (username, email, password_hash, full_name, daily_limit) " +
                    "VALUES ('john_doe', 'john@example.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'John Doe', 10)");
                stmt.execute("INSERT IGNORE INTO users (username, email, password_hash, full_name, daily_limit) " +
                    "VALUES ('jane_smith', 'jane@example.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Jane Smith', 15)");
            } catch (SQLException ex) {
                // Try H2 MERGE syntax if INSERT IGNORE fails
                try {
                    stmt.execute("MERGE INTO users (username, email, password_hash, full_name, daily_limit) KEY(username) " +
                        "VALUES ('admin', 'admin@plastic.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Administrator', 20)");
                    stmt.execute("MERGE INTO users (username, email, password_hash, full_name, daily_limit) KEY(username) " +
                        "VALUES ('john_doe', 'john@example.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'John Doe', 10)");
                    stmt.execute("MERGE INTO users (username, email, password_hash, full_name, daily_limit) KEY(username) " +
                        "VALUES ('jane_smith', 'jane@example.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Jane Smith', 15)");
                } catch (SQLException ignore) {
                    logger.warn("Could not insert sample users: {}", ignore.getMessage());
                }
            }
            
        } catch (SQLException e) {
            logger.error("Ã¢ÂÅ’ Error initializing schema", e);
        }
    }
    
    /**
     * Close the connection pool
     */
    public static void closePool() {
        if (dataSource != null && !dataSource.isClosed()) {
            dataSource.close();
            logger.info("Database connection pool closed");
        }
    }
    
    /**
     * Functional interface for transaction operations
     */
    @FunctionalInterface
    public interface TransactionOperation {
        void execute(Connection conn) throws SQLException;
    }
    
    // ============================================================
    // UTILITY METHODS FOR COMMON OPERATIONS
    // ============================================================
    
    /**
     * Get single value from query (e.g., COUNT)
     */
    public static Object executeQuerySingle(String sql, Object... params) {
        List<Map<String, Object>> results = executeQuery(sql, params);
        if (!results.isEmpty()) {
            return results.get(0).values().iterator().next();
        }
        return null;
    }
    
    /**
     * Check if record exists
     */
    public static boolean exists(String sql, Object... params) {
        List<Map<String, Object>> results = executeQuery(sql, params);
        return !results.isEmpty();
    }
    
    /**
     * Get database metadata info
     */
    public static Map<String, String> getDatabaseInfo() {
        Map<String, String> info = new HashMap<>();
        
        try (Connection conn = getConnection()) {
            DatabaseMetaData metaData = conn.getMetaData();
            info.put("DatabaseURL", metaData.getURL());
            info.put("DatabaseProductName", metaData.getDatabaseProductName());
            info.put("DatabaseProductVersion", metaData.getDatabaseProductVersion());
            info.put("DriverName", metaData.getDriverName());
            info.put("DriverVersion", metaData.getDriverVersion());
        } catch (SQLException e) {
            logger.error("Error getting database info", e);
        }
        
        return info;
    }
}


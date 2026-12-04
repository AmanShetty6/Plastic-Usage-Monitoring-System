package com.plastic.servlet;

import com.plastic.dao.UserDAO;
import com.plastic.database.PlasticUsageDAO;
import com.plastic.model.User;
import com.plastic.model.PlasticUsage;
import com.plastic.database.MySQLDatabaseConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Optional;

public class AdminUserDetailsServlet extends HttpServlet {
    private UserDAO userDAO;
    private PlasticUsageDAO plasticUsageDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
        plasticUsageDAO = new PlasticUsageDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        boolean isAdmin = session != null && Boolean.TRUE.equals(session.getAttribute("isAdmin"));
        if (!isAdmin) {
            response.sendRedirect("admin-login");
            return;
        }

        String userIdStr = request.getParameter("userId");
        if (userIdStr == null || userIdStr.isEmpty()) {
            response.sendRedirect("admin-dashboard");
            return;
        }

        int userId = Integer.parseInt(userIdStr);
        Optional<User> userOpt = userDAO.getUserById(userId);
        
        if (!userOpt.isPresent()) {
            response.sendRedirect("admin-dashboard");
            return;
        }
        
        User user = userOpt.get();
        request.setAttribute("userDetails", user);
        
        // Fetch detailed raw plastic usage records
        List<PlasticUsage> rawUsages = plasticUsageDAO.getRecentUsageByUserId(userId, 50);
        request.setAttribute("rawUsages", rawUsages);
        
        // Calculate today's total items
        int todayTotal = 0;
        for(PlasticUsage pu : rawUsages) {
            if(pu.getUsageDate() != null && pu.getUsageDate().toLocalDate().equals(LocalDate.now())) {
                todayTotal += pu.getTotalItems();
            }
        }
        boolean limitExceeded = todayTotal > user.getDailyLimit();
        request.setAttribute("todayTotal", todayTotal);
        request.setAttribute("limitExceeded", limitExceeded);
        
        request.getRequestDispatcher("/WEB-INF/views/admin-user-details.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        boolean isAdmin = session != null && Boolean.TRUE.equals(session.getAttribute("isAdmin"));
        if (!isAdmin) {
            response.sendRedirect("admin-login");
            return;
        }

        String action = request.getParameter("action");
        String userIdStr = request.getParameter("userId");
        
        if ("updateWeight".equals(action)) {
            int usageId = Integer.parseInt(request.getParameter("usageId"));
            String weightStr = request.getParameter("weightKg");
            double weightKg = (weightStr != null && !weightStr.trim().isEmpty()) ? Double.parseDouble(weightStr) : 0.0;
            String status = request.getParameter("status");
            plasticUsageDAO.updateWeightAndStatus(usageId, weightKg, status);
            session.setAttribute("successMessage", "Weight and status updated successfully.");
        } else if ("sendAlert".equals(action)) {
            int userId = Integer.parseInt(userIdStr);
            String message = request.getParameter("message");
            MySQLDatabaseConnection.TransactionOperation insertAlert = conn -> {
                java.sql.PreparedStatement pstmt = conn.prepareStatement(
                    "INSERT INTO usage_alerts (user_id, alert_date, alert_type, message) VALUES (?, ?, 'WARNING', ?)"
                );
                pstmt.setInt(1, userId);
                pstmt.setDate(2, java.sql.Date.valueOf(LocalDate.now()));
                pstmt.setString(3, message);
                pstmt.executeUpdate();
            };
            try {
                MySQLDatabaseConnection.executeTransaction(insertAlert);
                session.setAttribute("successMessage", "Alert sent to user.");
            } catch (Exception e) {
                session.setAttribute("errorMessage", "Failed to send alert.");
            }
        }
        
        response.sendRedirect("admin-user-details?userId=" + userIdStr);
    }
}

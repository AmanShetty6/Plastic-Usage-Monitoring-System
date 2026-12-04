package com.plastic.servlet;

import com.plastic.dao.UserDAO;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import java.util.Map;
import com.plastic.dao.ComplaintDAO;
import com.plastic.database.MySQLDatabaseConnection;

public class AdminDashboardServlet extends HttpServlet {
    private UserDAO userDAO;

    private ComplaintDAO complaintDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
        complaintDAO = new ComplaintDAO();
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

        // Get lists for tables
        List<com.plastic.model.User> users = userDAO.getAllUsers();
        request.setAttribute("users", users);


        request.setAttribute("unresolvedComplaints", MySQLDatabaseConnection.executeQuery(
            "SELECT c.complaint_id, c.complaint_text, u.full_name, u.username, u.email FROM complaints c JOIN users u ON c.user_id = u.user_id WHERE c.status = 'OPEN'"
        ));
        
        // --- New Metrics for Plastic Item Management ---
        request.setAttribute("avgWeightPerDay", MySQLDatabaseConnection.executeQuerySingle(
            "SELECT ROUND(AVG(total_weight_g), 2) FROM plastic_usage WHERE total_weight_g > 0"
        ));
        
        request.setAttribute("totalAlerts", MySQLDatabaseConnection.executeQuerySingle(
            "SELECT COUNT(*) FROM usage_alerts"
        ));
        
        request.setAttribute("mostUsedItem", MySQLDatabaseConnection.executeQuerySingle(
            "SELECT i.item_name FROM usage_details d JOIN plastic_items i ON d.item_id = i.item_id GROUP BY i.item_name ORDER BY SUM(d.quantity) DESC LIMIT 1"
        ));
        
        request.setAttribute("topHighUsageUsers", MySQLDatabaseConnection.executeQuery(
            "SELECT u.full_name, SUM(p.total_weight_g) as total_weight FROM plastic_usage p JOIN users u ON p.user_id = u.user_id WHERE p.usage_status = 'HIGH' GROUP BY u.user_id ORDER BY total_weight DESC LIMIT 5"
        ));
        
        request.setAttribute("todaysRecords", MySQLDatabaseConnection.executeQuerySingle(
            "SELECT COUNT(*) FROM plastic_usage WHERE usage_date = CURRENT_DATE"
        ));
        
        request.setAttribute("highUsageUsersCount", MySQLDatabaseConnection.executeQuerySingle(
            "SELECT COUNT(DISTINCT user_id) FROM plastic_usage WHERE usage_status = 'HIGH'"
        ));
        
        request.setAttribute("recentUsageRecords", MySQLDatabaseConnection.executeQuery(
            "SELECT u.full_name, p.total_items, p.total_weight_g, p.eco_score, p.usage_status, p.usage_id, u.user_id FROM plastic_usage p JOIN users u ON p.user_id = u.user_id ORDER BY p.created_at DESC LIMIT 10"
        ));
        
        request.getRequestDispatcher("/WEB-INF/views/admin-dashboard.jsp").forward(request, response);
    }
}


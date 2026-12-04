package com.plastic.servlet;

import com.plastic.model.User;
import com.plastic.service.AlertService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

public class DashboardServlet extends HttpServlet {
    private static final Logger logger = LoggerFactory.getLogger(DashboardServlet.class);
    private AlertService alertService;

    @Override
    public void init() throws ServletException {
        alertService = new AlertService();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login");
            return;
        }

        User user = (User) session.getAttribute("user");
        
        try {
            int unreadAlertCount = alertService.getUnreadAlertCount(user.getUserId());
            request.setAttribute("unreadAlertCount", unreadAlertCount);

            if (unreadAlertCount > 0) {
                List<com.plastic.model.UsageAlert> recentAlerts = alertService.getUnreadAlerts(user.getUserId());
                request.setAttribute("recentAlerts", recentAlerts);
            }
            
        } catch (Exception e) {
            logger.error("Error loading dashboard data for user {}: {}", user.getUserId(), e.getMessage());
            request.setAttribute("error", "Error loading dashboard data. Please try again.");
        }
        
        request.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(request, response);
    }
}

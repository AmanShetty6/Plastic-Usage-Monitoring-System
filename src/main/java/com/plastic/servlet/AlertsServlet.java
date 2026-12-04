package com.plastic.servlet;

import com.plastic.dao.UsageAlertDAO;
import com.plastic.model.User;
import com.plastic.model.UsageAlert;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

public class AlertsServlet extends HttpServlet {
    private UsageAlertDAO alertDAO;

    @Override
    public void init() throws ServletException {
        alertDAO = new UsageAlertDAO();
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
        
        // Mark all alerts as read when the user views the alerts page
        alertDAO.markAllAsRead(user.getUserId());
        
        List<UsageAlert> allAlerts = alertDAO.getAlertsByUserId(user.getUserId());
        request.setAttribute("alerts", allAlerts);
        request.getRequestDispatcher("/WEB-INF/views/alerts.jsp").forward(request, response);
    }
}

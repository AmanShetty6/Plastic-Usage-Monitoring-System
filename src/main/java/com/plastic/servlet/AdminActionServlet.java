package com.plastic.servlet;

import com.plastic.dao.UsageAlertDAO;
import com.plastic.database.MySQLDatabaseConnection;
import com.plastic.model.UsageAlert;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.time.LocalDate;

public class AdminActionServlet extends HttpServlet {
    private UsageAlertDAO alertDAO;

    @Override
    public void init() throws ServletException {
        alertDAO = new UsageAlertDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || !Boolean.TRUE.equals(session.getAttribute("isAdmin"))) {
            response.sendRedirect("admin-login");
            return;
        }

        String action = request.getParameter("action");
        
        try {
            if ("sendAlert".equals(action)) {
                int userId = Integer.parseInt(request.getParameter("userId"));
                String alertType = request.getParameter("alertType");
                String message = "";
                
                if ("LIMIT_EXCEEDED".equals(alertType)) {
                    message = "tdy you used more plastic it will hram envoirment and even u used more plastic tdy more kgs so reduce tmwr or u have to pay 150";
                    // Admin decides to add a manual penalty to their collections
                    MySQLDatabaseConnection.executeUpdate(
                        "UPDATE waste_collections SET penalty = penalty + 150 WHERE user_id = ? AND collection_date = CURRENT_DATE()", 
                        userId
                    );
                } else if ("SEPARATE_PLASTIC".equals(alertType)) {
                    message = "♻️ WARNING: Please separate your plastic waste (Recyclable vs Non-Recyclable) before giving it to the collector.";
                } else if ("CUSTOM_MESSAGE".equals(alertType)) {
                    message = request.getParameter("customMessage");
                }

                
                UsageAlert alert = new UsageAlert();
                alert.setUserId(userId);
                alert.setAlertDate(Date.valueOf(LocalDate.now()));
                alert.setAlertType(alertType);
                alert.setMessage(message);
                alertDAO.createAlert(alert);
                
                response.sendRedirect("admin-user-details?userId=" + userId + "&success=Message+sent");
                return;

            } else if ("sendAwareness".equals(action)) {
                int userId = Integer.parseInt(request.getParameter("userId"));
                UsageAlert alert = new UsageAlert();
                alert.setUserId(userId);
                alert.setAlertDate(Date.valueOf(LocalDate.now()));
                alert.setAlertType("AWARENESS");
                alert.setMessage("This is a friendly reminder to please be mindful of your single-use plastic consumption. Thank you for your efforts to protect the environment!");
                alertDAO.createAlert(alert);
                session.setAttribute("successMessage", "Awareness message sent successfully.");
                response.sendRedirect("admin-dashboard");
                return;

            } else if ("resolveComplaint".equals(action)) {
                int complaintId = Integer.parseInt(request.getParameter("complaintId"));
                MySQLDatabaseConnection.executeUpdate(
                    "UPDATE complaints SET status = 'RESOLVED' WHERE complaint_id = ?", 
                    complaintId
                );
                response.sendRedirect("admin-dashboard");
                return;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        response.sendRedirect("admin-dashboard");
    }
}

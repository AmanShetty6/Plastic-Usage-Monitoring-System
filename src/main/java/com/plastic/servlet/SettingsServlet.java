package com.plastic.servlet;

import com.plastic.dao.UserDAO;
import com.plastic.dao.ComplaintDAO;
import com.plastic.model.Complaint;
import com.plastic.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

public class SettingsServlet extends HttpServlet {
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
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login");
            return;
        }

        request.getRequestDispatcher("/WEB-INF/views/settings.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login");
            return;
        }

        User user = (User) session.getAttribute("user");
        String action = request.getParameter("action");

        if ("submitComplaint".equals(action)) {
            String complaintText = request.getParameter("complaintText");
            if (complaintText != null && !complaintText.trim().isEmpty()) {
                Complaint complaint = new Complaint(user.getUserId(), complaintText.trim());
                if (complaintDAO.createComplaint(complaint)) {
                    request.setAttribute("success", "Your complaint has been submitted to the admin.");
                } else {
                    request.setAttribute("error", "Failed to submit complaint. Please try again.");
                }
            } else {
                request.setAttribute("error", "Complaint text cannot be empty.");
            }
        } else {
            String dailyLimitStr = request.getParameter("dailyLimit");
            if (dailyLimitStr != null && !dailyLimitStr.isEmpty()) {
                try {
                    int dailyLimit = Integer.parseInt(dailyLimitStr);
                    user.setDailyLimit(dailyLimit);
                    userDAO.updateUser(user);
                    request.setAttribute("success", "Settings updated successfully!");
                } catch (NumberFormatException e) {
                    request.setAttribute("error", "Invalid daily limit value");
                }
            }
        }

        request.getRequestDispatcher("/WEB-INF/views/settings.jsp").forward(request, response);
    }
}

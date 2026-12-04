package com.plastic.servlet;

import com.plastic.dao.PlasticItemDAO;
import com.plastic.dao.SystemSettingsDAO;
import com.plastic.model.PlasticItem;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin-plastic-items")
public class AdminPlasticItemServlet extends HttpServlet {
    private PlasticItemDAO plasticItemDAO;
    private SystemSettingsDAO systemSettingsDAO;

    @Override
    public void init() throws ServletException {
        plasticItemDAO = new PlasticItemDAO();
        systemSettingsDAO = new SystemSettingsDAO();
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

        List<PlasticItem> items = plasticItemDAO.getAllPlasticItems();
        request.setAttribute("items", items);
        
        String globalLimit = systemSettingsDAO.getSettingValue("global_daily_weight_limit", "150");
        request.setAttribute("globalLimit", globalLimit);
        
        request.getRequestDispatcher("/WEB-INF/views/admin-plastic-items.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        boolean isAdmin = session != null && Boolean.TRUE.equals(session.getAttribute("isAdmin"));
        if (!isAdmin) {
            response.sendRedirect("admin-login");
            return;
        }

        String action = request.getParameter("action");
        try {
            if ("updateGlobalLimit".equals(action)) {
                String newLimit = request.getParameter("globalLimit");
                if (systemSettingsDAO.updateSettingValue("global_daily_weight_limit", newLimit)) {
                    session.setAttribute("successMessage", "Overall Daily Weight Limit updated to " + newLimit + " g.");
                } else {
                    session.setAttribute("errorMessage", "Failed to update Overall Daily Weight Limit.");
                }
            } else if ("add".equals(action)) {
                String itemName = request.getParameter("itemName");
                double weightPerItem = Double.parseDouble(request.getParameter("weightPerItem"));
                int dailyLimit = Integer.parseInt(request.getParameter("dailyLimit"));
                
                PlasticItem item = new PlasticItem(itemName, weightPerItem, dailyLimit);
                if (plasticItemDAO.createPlasticItem(item)) {
                    session.setAttribute("successMessage", "Plastic item added successfully.");
                } else {
                    session.setAttribute("errorMessage", "Failed to add plastic item. Name might already exist.");
                }
            } else if ("update".equals(action)) {
                int itemId = Integer.parseInt(request.getParameter("itemId"));
                String itemName = request.getParameter("itemName");
                double weightPerItem = Double.parseDouble(request.getParameter("weightPerItem"));
                int dailyLimit = Integer.parseInt(request.getParameter("dailyLimit"));
                String status = request.getParameter("status");
                
                PlasticItem item = new PlasticItem(itemName, weightPerItem, dailyLimit);
                item.setItemId(itemId);
                item.setStatus(status);
                
                if (plasticItemDAO.updatePlasticItem(item)) {
                    session.setAttribute("successMessage", "Plastic item updated successfully.");
                } else {
                    session.setAttribute("errorMessage", "Failed to update plastic item.");
                }
            } else if ("delete".equals(action)) {
                int itemId = Integer.parseInt(request.getParameter("itemId"));
                if (plasticItemDAO.deletePlasticItem(itemId)) {
                    session.setAttribute("successMessage", "Plastic item deleted successfully.");
                } else {
                    session.setAttribute("errorMessage", "Failed to delete plastic item.");
                }
            }
        } catch (Exception e) {
            session.setAttribute("errorMessage", "An error occurred: " + e.getMessage());
        }

        response.sendRedirect("admin-plastic-items");
    }
}

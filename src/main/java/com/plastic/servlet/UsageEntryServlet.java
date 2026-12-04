package com.plastic.servlet;

import com.plastic.database.PlasticUsageDAO;
import com.plastic.dao.UsageAlertDAO;
import com.plastic.model.PlasticUsage;
import com.plastic.model.UsageAlert;
import com.plastic.model.User;
import com.plastic.dao.PlasticItemDAO;
import com.plastic.model.PlasticItem;
import com.plastic.service.AlertService;
import com.plastic.dao.SystemSettingsDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.time.LocalDate;
import java.util.List;

public class UsageEntryServlet extends HttpServlet {
    
    private PlasticUsageDAO usageDAO;
    private PlasticItemDAO itemDAO;
    private AlertService alertService;
    private SystemSettingsDAO systemSettingsDAO;

    @Override
    public void init() throws ServletException {
        usageDAO = new PlasticUsageDAO();
        itemDAO = new PlasticItemDAO();
        alertService = new AlertService();
        systemSettingsDAO = new SystemSettingsDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect("login");
            return;
        }

        // Get selected date or today
        String dateParam = request.getParameter("date");
        Date selectedDate;
        if (dateParam != null && !dateParam.trim().isEmpty()) {
            try {
                selectedDate = Date.valueOf(dateParam);
            } catch (IllegalArgumentException e) {
                selectedDate = Date.valueOf(LocalDate.now());
            }
        } else {
            selectedDate = Date.valueOf(LocalDate.now());
        }

        PlasticUsage todaysUsage = usageDAO.getUsageByDate(user.getUserId(), selectedDate);
        boolean recordExists = (todaysUsage != null && todaysUsage.getUsageId() > 0);
        
        if (todaysUsage == null) {
            todaysUsage = new PlasticUsage();
            todaysUsage.setTotalItems(0);
        }
        // Get active plastic items
        List<PlasticItem> activeItems = itemDAO.getActivePlasticItems();
        request.setAttribute("plasticItems", activeItems);

        // Get recent usage for history
        List<PlasticUsage> recentUsage = usageDAO.getRecentUsageByUserId(user.getUserId(), 10);
        
        // Get latest unread alert
        UsageAlertDAO alertDAO = new UsageAlertDAO();
        List<UsageAlert> unreadAlerts = alertDAO.getUnreadAlerts(user.getUserId());
        UsageAlert latestAlert = null;
        if (unreadAlerts != null && !unreadAlerts.isEmpty()) {
            latestAlert = unreadAlerts.get(0);
        }
        
        request.setAttribute("todaysUsage", todaysUsage);
        request.setAttribute("recentUsage", recentUsage);
        request.setAttribute("latestAlert", latestAlert);
        request.setAttribute("selectedDate", selectedDate);
        request.setAttribute("recordExists", recordExists);
        
        request.getRequestDispatcher("/WEB-INF/views/usage-entry.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect("login");
            return;
        }

        try {
            String[] itemTypes = request.getParameterValues("itemType[]");
            String[] quantities = request.getParameterValues("quantity[]");
            
            String dateParam = request.getParameter("usageDate");
            Date selectedDate;
            try {
                selectedDate = Date.valueOf(dateParam);
            } catch (Exception e) {
                selectedDate = Date.valueOf(LocalDate.now());
            }
            
            PlasticUsage existingUsage = usageDAO.getUsageByDate(user.getUserId(), selectedDate);
            if (existingUsage != null && existingUsage.getUsageId() > 0) {
                session.setAttribute("errorMessage", "A record for this date has already been submitted to the admin and cannot be edited.");
                response.sendRedirect("usage?date=" + selectedDate.toString());
                return;
            }
            
            PlasticUsage usage = new PlasticUsage();
            usage.setUserId(user.getUserId());
            usage.setUsageDate(selectedDate);
            usage.setPlasticBottles(0);
            usage.setPlasticCovers(0);
            usage.setPlasticBags(0);
            usage.setOtherPlasticItems(0);
            usage.setNotes("");

            String notes = request.getParameter("notes");
            if (notes != null && !notes.trim().isEmpty()) {
                String currentNotes = usage.getNotes();
                if (currentNotes == null || currentNotes.trim().isEmpty()) {
                    usage.setNotes(notes.trim());
                } else {
                    usage.setNotes(currentNotes + " | " + notes.trim());
                }
            }

            double totalWeightG = 0.0;
            int totalItemsCount = 0;
            List<PlasticItem> activeItems = itemDAO.getActivePlasticItems();
            
            if (itemTypes != null && quantities != null) {
                for (int i = 0; i < itemTypes.length; i++) {
                    String type = itemTypes[i];
                    int qty = 0;
                    try {
                        qty = Integer.parseInt(quantities[i]);
                    } catch (NumberFormatException e) {
                        continue;
                    }
                    if (qty <= 0) continue;
                    
                    // Default values for backward compatibility matching
                    switch (type) {
                        case "Plastic Bottles": usage.setPlasticBottles(usage.getPlasticBottles() + qty); break;
                        case "Plastic Bags": usage.setPlasticBags(usage.getPlasticBags() + qty); break;
                        case "Plastic Covers": usage.setPlasticCovers(usage.getPlasticCovers() + qty); break;
                        default: usage.setOtherPlasticItems(usage.getOtherPlasticItems() + qty); break;
                    }
                    
                    totalItemsCount += qty;
                    
                    // Match with plastic items from DB
                    PlasticItem matchedItem = null;
                    for (PlasticItem pi : activeItems) {
                        if (pi.getItemName().equalsIgnoreCase(type)) {
                            matchedItem = pi;
                            break;
                        }
                    }
                    
                    if (matchedItem != null) {
                        totalWeightG += (matchedItem.getWeightPerItem() * qty);
                        
                        // Item-wise quantity check
                        if (qty > matchedItem.getDailyLimit()) {
                            alertService.createAlert(user.getUserId(), "ITEM_LIMIT_EXCEEDED", 
                                "You have used more " + matchedItem.getItemName() + " (" + qty + ") than the recommended daily limit (" + matchedItem.getDailyLimit() + ").");
                        }
                    } else {
                        // If no match found, assume default weight of 10g
                        totalWeightG += (10.0 * qty);
                    }
                }
            }
            
            usage.setTotalWeightG(totalWeightG);
            
            // Eco Score Logic: start at 100, subtract 1 point for every 10g above 50g
            int ecoScore = 100;
            if (totalWeightG > 50) {
                ecoScore -= (int)((totalWeightG - 50) / 10);
            }
            if (ecoScore < 0) ecoScore = 0;
            usage.setEcoScore(ecoScore);
            
            // Usage Status Logic
            double globalLimit = Double.parseDouble(systemSettingsDAO.getSettingValue("global_daily_weight_limit", "150"));
            
            if (totalWeightG > globalLimit) {
                usage.setUsageStatus("HIGH");
                alertService.createAlert(user.getUserId(), "HIGH_USAGE", 
                    "Your plastic usage today (" + totalWeightG + "g) exceeded the recommended daily limit (" + globalLimit + "g). Please reduce single-use plastic.");
            } else if (totalWeightG > (globalLimit * 0.75)) {
                usage.setUsageStatus("MODERATE");
            } else {
                usage.setUsageStatus("LOW");
            }

            if (usageDAO.saveOrUpdateUsage(usage)) {
                // If we need to save usage details, we can do it here using usage.getUsageId()
                if (itemTypes != null && quantities != null) {
                    for (int i = 0; i < itemTypes.length; i++) {
                        String type = itemTypes[i];
                        int qty = 0;
                        try { qty = Integer.parseInt(quantities[i]); } catch (Exception e) { continue; }
                        if (qty <= 0) continue;
                        
                        int itemId = -1;
                        double weightCalc = 0;
                        for (PlasticItem pi : activeItems) {
                            if (pi.getItemName().equalsIgnoreCase(type)) {
                                itemId = pi.getItemId();
                                weightCalc = pi.getWeightPerItem() * qty;
                                break;
                            }
                        }
                        
                        if (itemId != -1) {
                            usageDAO.insertUsageDetails(usage.getUsageId(), itemId, qty, weightCalc);
                        }
                    }
                }
                
                session.setAttribute("successMessage", "Plastic usage recorded successfully!");
                response.sendRedirect("usage?date=" + selectedDate.toString());
                return;
            } else {
                session.setAttribute("errorMessage", "Error saving record.");
            }
            
        } catch (Exception e) {
            session.setAttribute("errorMessage", "Error recording usage. Please try again.");
            e.printStackTrace();
        }
        
        response.sendRedirect("usage");
    }
}

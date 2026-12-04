package com.plastic.service;

import com.plastic.dao.UsageAlertDAO;
import com.plastic.dao.UserDAO;
import com.plastic.model.UsageAlert;
import com.plastic.model.User;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.time.LocalDate;
import java.sql.Date;
import java.util.List;
import java.util.Optional;

public class AlertService {
    private static final Logger logger = LoggerFactory.getLogger(AlertService.class);
    private final UsageAlertDAO alertDAO;
    private final UserDAO userDAO;

    public AlertService() {
        this.alertDAO = new UsageAlertDAO();
        this.userDAO = new UserDAO();
    }

    public void createAchievementAlert(int userId, String achievementType, String message) {
        try {
            UsageAlert alert = new UsageAlert(
                userId,
                Date.valueOf(LocalDate.now()),
                "ACHIEVEMENT",
                message
            );

            if (alertDAO.createAlert(alert)) {
                logger.info("Achievement alert created for user {}: {}", userId, achievementType);
            }
        } catch (Exception e) {
            logger.error("Error creating achievement alert for user {}: {}", userId, e.getMessage());
        }
    }

    public void createAlert(int userId, String alertType, String message) {
        try {
            UsageAlert alert = new UsageAlert(
                userId,
                Date.valueOf(LocalDate.now()),
                alertType,
                message
            );

            if (alertDAO.createAlert(alert)) {
                logger.info("Alert created for user {}: {}", userId, alertType);
            }
        } catch (Exception e) {
            logger.error("Error creating alert for user {}: {}", userId, e.getMessage());
        }
    }

    public List<UsageAlert> getUserAlerts(int userId) {
        return alertDAO.getAlertsByUserId(userId);
    }

    public List<UsageAlert> getUnreadAlerts(int userId) {
        return alertDAO.getUnreadAlerts(userId);
    }

    public int getUnreadAlertCount(int userId) {
        return alertDAO.getUnreadCount(userId);
    }

    public boolean markAlertAsRead(int alertId) {
        return alertDAO.markAsRead(alertId);
    }

    public boolean markAllAlertsAsRead(int userId) {
        return alertDAO.markAllAsRead(userId);
    }

    public boolean deleteAlert(int alertId) {
        return alertDAO.deleteAlert(alertId);
    }
}

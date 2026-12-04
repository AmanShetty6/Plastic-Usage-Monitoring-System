<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page import="com.plastic.service.AlertService" %>
<%
    int unreadAlertCount = 0;
    if (request.getSession().getAttribute("user") != null) {
        com.plastic.model.User user = (com.plastic.model.User) request.getSession().getAttribute("user");
        AlertService alertSvc = new AlertService();
        unreadAlertCount = alertSvc.getUnreadAlertCount(user.getUserId());
    }
    pageContext.setAttribute("unreadAlertCount", unreadAlertCount);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Alerts - EcoTrace</title>
    <style>
        :root {
            --primary: #10b981;
            --primary-light: rgba(16, 185, 129, 0.15);
            --sidebar-bg: rgba(2, 44, 34, 0.95);
            --main-bg: linear-gradient(135deg, #022c22 0%, #064e3b 50%, #0f172a 100%);
            --text-dark: #f8fafc;
            --text-muted: #94a3b8;
            --card-bg: rgba(15, 23, 42, 0.45);
            --border: rgba(255, 255, 255, 0.08);
            --success: #10b981;
            --warning: #f59e0b;
            --danger: #ef4444;
            --info: #3b82f6;
        }

        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            background: var(--main-bg) fixed;
            color: var(--text-dark);
            min-height: 100vh;
        }

        .app-container { display: flex; min-height: 100vh; }

        /* Sidebar */
        .sidebar {
            width: 260px;
            background: var(--sidebar-bg);
            border-right: 1px solid var(--border);
            display: flex;
            flex-direction: column;
            position: fixed;
            height: 100vh;
            z-index: 100;
        }

        .sidebar-header {
            padding: 20px;
            border-bottom: 1px solid var(--border);
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .logo-icon {
            width: 40px;
            height: 40px;
            background: linear-gradient(135deg, var(--primary), #22c55e);
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 20px;
        }

        .logo-text { font-weight: 700; font-size: 16px; color: var(--text-dark); }
        .logo-subtext { font-size: 11px; color: var(--text-muted); }

        .sidebar-nav {
            flex: 1;
            padding: 16px 12px;
            overflow-y: auto;
        }

        .nav-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px 16px;
            border-radius: 10px;
            color: var(--text-muted);
            text-decoration: none;
            font-size: 14px;
            font-weight: 500;
            margin-bottom: 4px;
            transition: all 0.2s;
        }

        .nav-item:hover { background: var(--primary-light); color: var(--primary); }
        .nav-item.active { background: var(--primary); color: white; }
        .nav-icon { font-size: 18px; width: 24px; text-align: center; }

        .badge {
            position: absolute;
            right: 12px;
            background: var(--danger);
            color: white;
            font-size: 10px;
            padding: 2px 6px;
            border-radius: 10px;
            font-weight: bold;
        }

        .sidebar-footer {
            padding: 16px;
            border-top: 1px solid var(--border);
        }

        .impact-card {
            background: linear-gradient(135deg, var(--primary), #15803d);
            border-radius: 16px;
            padding: 20px;
            color: white;
            text-align: center;
        }

        .impact-title { font-size: 14px; font-weight: 600; margin-bottom: 8px; }
        .impact-text { font-size: 12px; opacity: 0.9; line-height: 1.5; }

        /* Main Content */
        .main-content {
            flex: 1;
            margin-left: 260px;
            padding: 24px 32px;
        }

        /* Header */
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 24px;
        }

        .welcome-section h1 {
            font-size: 24px;
            font-weight: 700;
            margin-bottom: 4px;
        }

        .welcome-section p { color: var(--text-muted); font-size: 14px; }

        .user-section {
            display: flex;
            align-items: center;
            gap: 16px;
        }

        .user-profile {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 8px 16px;
            background: rgba(255, 255, 255, 0.03);
            border-radius: 10px;
            border: 1px solid var(--border);
            cursor: pointer;
            color: var(--text-dark);
        }

        .user-avatar {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary), #22c55e);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: 600;
            font-size: 14px;
        }

        /* Card */
        .card {
            background: var(--card-bg);
            border-radius: 16px;
            padding: 24px;
            border: 1px solid var(--border);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
        }

        .card-header {
            margin-bottom: 20px;
        }

        .card-title {
            font-size: 18px;
            font-weight: 600;
        }

        /* Alerts */
        .alert-list {
            display: flex;
            flex-direction: column;
            gap: 12px;
        }

        .alert-item {
            padding: 20px;
            border-radius: 12px;
            border: 1px solid rgba(255, 255, 255, 0.05);
            border-left: 4px solid var(--warning);
            background: rgba(245, 158, 11, 0.05);
            transition: transform 0.2s;
        }

        .alert-item:hover { transform: translateX(4px); }
        .alert-item.danger { border-left-color: var(--danger); background: rgba(239, 68, 68, 0.05); border-color: rgba(239, 68, 68, 0.1); }
        .alert-item.success { border-left-color: var(--success); background: rgba(16, 185, 129, 0.05); border-color: rgba(16, 185, 129, 0.1); }
        .alert-item.info { border-left-color: var(--info); background: rgba(59, 130, 246, 0.05); border-color: rgba(59, 130, 246, 0.1); }

        .alert-type {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 11px;
            font-weight: 600;
            text-transform: uppercase;
            margin-bottom: 8px;
        }

        .type-warning { background: rgba(245, 158, 11, 0.15); color: #fdba74; }
        .type-danger { background: rgba(239, 68, 68, 0.15); color: #fca5a5; }
        .type-success { background: rgba(16, 185, 129, 0.15); color: #86efac; }
        .type-info { background: rgba(59, 130, 246, 0.15); color: #93c5fd; }

        .alert-message { font-size: 15px; color: var(--text-dark); margin-bottom: 8px; font-weight: 500; }
        .alert-time { font-size: 12px; color: var(--text-muted); }

        .empty-state {
            text-align: center;
            padding: 60px;
            color: var(--text-muted);
        }

        .empty-state-icon { font-size: 64px; margin-bottom: 20px; }

        /* Button */
        .btn {
            padding: 12px 24px;
            background: linear-gradient(135deg, #10b981 0%, #059669 100%);
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            box-shadow: 0 4px 12px rgba(16, 185, 129, 0.15);
        }

        .btn:hover {
            transform: translateY(-1px);
            box-shadow: 0 8px 20px rgba(16, 185, 129, 0.25);
        }

        /* Responsive */
        @media (max-width: 768px) {
            .sidebar { width: 70px; }
            .logo-text, .logo-subtext, .nav-item span:not(.badge) { display: none; }
            .main-content { margin-left: 70px; padding: 16px; }
        }
    </style>
</head>
<body>
    <div class="app-container">
        <!-- Sidebar -->
        <aside class="sidebar">
            <div class="sidebar-header">
                <div class="logo">
                    <div class="logo-icon">♻️</div>
                    <div>
                        <div class="logo-text">EcoTrace</div>
                        <div class="logo-subtext">Sustainability Portal</div>
                    </div>
                </div>
            </div>
            
            <nav class="sidebar-nav">
                <a href="dashboard" class="nav-item">
                    <span class="nav-icon">📊</span>
                    <span>Dashboard</span>
                </a>

                <a href="usage" class="nav-item">
                    <span class="nav-icon">📝</span>
                    <span>Record Usage</span>
                </a>
                <a href="reports" class="nav-item">
                    <span class="nav-icon">📈</span>
                    <span>Reports</span>
                </a>

                <a href="alerts" class="nav-item active">
                    <span class="nav-icon">🔔</span>
                    <span>Alerts</span>
                    <c:if test="${unreadAlertCount > 0}">
                        <div class="badge">${unreadAlertCount}</div>
                    </c:if>
                </a>
                <a href="settings" class="nav-item">
                    <span class="nav-icon">⚙️</span>
                    <span>Settings</span>
                </a>
            </nav>
            
            <div class="sidebar-footer">
                <div class="impact-card">
                    <div class="impact-title">🔔 Stay Alert!</div>
                    <div class="impact-text">Monitor your usage limits!</div>
                </div>
            </div>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <header class="header">
                <div class="welcome-section">
                    <h1>Your Alerts 🔔</h1>
                    <p>Stay informed about your plastic usage</p>
                </div>
                <div class="user-section">
                    <div style="position: relative; width: 40px; height: 40px; border-radius: 10px; border: 1px solid var(--border); background: rgba(255, 255, 255, 0.03); display: flex; align-items: center; justify-content: center; cursor: pointer;" onclick="location.href='alerts'">
                        <span>🔔</span>
                        <c:if test="${unreadAlertCount > 0}">
                            <div style="position: absolute; top: -4px; right: -4px; width: 18px; height: 18px; background: #ef4444; color: white; border-radius: 50%; font-size: 10px; font-weight: 600; display: flex; align-items: center; justify-content: center;">${unreadAlertCount}</div>
                        </c:if>
                    </div>
                    <div class="user-profile" onclick="location.href='settings'">
                        <div class="user-avatar">${user.fullName.charAt(0)}</div>
                        <span style="font-weight: 500; font-size: 14px;">${user.fullName}</span>
                    </div>
                </div>
            </header>

            <!-- Banner Card -->
            <div class="card" style="position: relative; height: 160px; border-radius: 16px; overflow: hidden; padding: 0; margin-bottom: 24px;">
                <img src="images/alerts_concept.png" alt="Underwater ecosystem warning banner" style="width: 100%; height: 100%; object-fit: cover; filter: brightness(0.65);">
                <div style="position: absolute; bottom: 0; left: 0; right: 0; padding: 20px; background: linear-gradient(0deg, rgba(2, 44, 34, 0.95) 0%, rgba(2, 44, 34, 0.2) 60%, transparent 100%);">
                    <h2 style="font-size: 18px; font-weight: 700; color: #ffffff;">Eco Alerts & Achievements</h2>
                    <p style="font-size: 12px; color: #a7f3d0; margin-top: 4px;">Get warnings when usage is close to limits, and notifications for achievements.</p>
                </div>
            </div>

            <div class="card">
                <div class="card-header">
                    <h2 class="card-title">📋 Alert History</h2>
                </div>
                <c:choose>
                    <c:when test="${empty alerts}">
                        <div class="empty-state">
                            <div class="empty-state-icon">🎉</div>
                            <h3>No Alerts Yet</h3>
                            <p>You're doing great! No alerts to show at this time.</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="alert-list">
                            <c:forEach var="alert" items="${alerts}">
                                <div class="alert-item ${alert.alertType == 'DAILY_LIMIT_EXCEEDED' ? 'danger' : alert.alertType == 'ACHIEVEMENT' ? 'success' : 'info'}">
                                    <span class="alert-type ${alert.alertType == 'DAILY_LIMIT_EXCEEDED' ? 'type-danger' : alert.alertType == 'ACHIEVEMENT' ? 'type-success' : 'type-info'}">
                                        ${alert.alertType}
                                    </span>
                                    <div class="alert-message">${alert.message}</div>
                                    <div class="alert-time">
                                        <fmt:formatDate value="${alert.createdAt}" pattern="MMMM dd, yyyy 'at' HH:mm"/>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
                <div style="margin-top: 24px;">
                    <a href="dashboard" class="btn">← Back to Dashboard</a>
                </div>
            </div>
        </main>
    </div>
</body>
</html>

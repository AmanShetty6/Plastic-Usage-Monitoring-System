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
    <title>Settings - EcoTrace</title>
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
            position: relative;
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
        }

        .avatar-container {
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

        /* Form */
        .form-group {
            margin-bottom: 20px;
        }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 500;
            font-size: 14px;
        }

        .form-group input {
            width: 100%;
            padding: 12px 16px;
            background: rgba(255, 255, 255, 0.03);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 10px;
            color: #ffffff;
            font-size: 16px;
            transition: all 0.25s ease;
        }

        .form-group input:focus {
            outline: none;
            background: rgba(255, 255, 255, 0.05);
            border-color: #10b981;
            box-shadow: 0 0 0 4px rgba(16, 185, 129, 0.25);
        }

        /* Alert */
        .alert {
            padding: 16px;
            border-radius: 10px;
            margin-bottom: 20px;
            font-size: 14px;
        }

        .alert-success {
            background: rgba(16, 185, 129, 0.15);
            color: #a7f3d0;
            border: 1px solid rgba(16, 185, 129, 0.25);
        }

        .alert-error {
            background: rgba(239, 68, 68, 0.15);
            color: #fca5a5;
            border: 1px solid rgba(239, 68, 68, 0.25);
        }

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
            width: 100%;
            text-align: center;
            box-shadow: 0 4px 12px rgba(16, 185, 129, 0.15);
        }

        .btn:hover {
            transform: translateY(-1px);
            box-shadow: 0 8px 20px rgba(16, 185, 129, 0.25);
        }

        .btn-logout {
            background: rgba(239, 68, 68, 0.15);
            color: #fca5a5;
            border: 1px solid rgba(239, 68, 68, 0.25);
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: auto;
            padding: 12px 32px;
            box-shadow: none;
        }

        .btn-logout:hover {
            background: rgba(239, 68, 68, 0.25);
            box-shadow: none;
        }

        /* Info Box */
        .info-box {
            background: rgba(59, 130, 246, 0.05);
            border-left: 4px solid var(--info);
            border: 1px solid rgba(59, 130, 246, 0.15);
            padding: 16px;
            margin-bottom: 20px;
            border-radius: 8px;
        }

        .info-box p { margin: 0; color: var(--text-dark); font-size: 14px; }

        /* Profile Info */
        .profile-info {
            margin-top: 24px;
            padding-top: 24px;
            border-top: 1px solid var(--border);
        }

        .profile-info h3 {
            font-size: 16px;
            font-weight: 600;
            margin-bottom: 16px;
        }

        .profile-info p {
            margin-bottom: 8px;
            font-size: 14px;
            color: var(--text-muted);
        }

        .profile-info strong {
            color: var(--text-dark);
        }

        /* Responsive */
        @media (max-width: 1024px) {
            .grid-layout { grid-template-columns: 1fr !important; }
        }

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

                <a href="alerts" class="nav-item">
                    <span class="nav-icon">🔔</span>
                    <span>Alerts</span>
                    <c:if test="${unreadAlertCount > 0}">
                        <div class="badge">${unreadAlertCount}</div>
                    </c:if>
                </a>
                <a href="settings" class="nav-item active">
                    <span class="nav-icon">⚙️</span>
                    <span>Settings</span>
                </a>
            </nav>
            
            <div class="sidebar-footer">
                <div class="impact-card">
                    <div class="impact-title">⚙️ Customize!</div>
                    <div class="impact-text">Set your preferences!</div>
                </div>
            </div>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <header class="header">
                <div class="welcome-section">
                    <h1>Settings ⚙️</h1>
                    <p>Customize your plastic usage tracking</p>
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

            <!-- Two Column Settings Layout -->
            <div class="grid-layout" style="display: grid; grid-template-columns: 1.5fr 1fr; gap: 24px; max-width: 1200px;">
                <!-- Left: Card with controls -->
                <div class="card">
                    <div class="card-header">
                        <h2 class="card-title">🎯 Daily Limit Settings</h2>
                    </div>

                    <c:if test="${not empty success}">
                        <div class="alert alert-success">✅ ${success}</div>
                    </c:if>
                    <c:if test="${not empty error}">
                        <div class="alert alert-error">⚠️ ${error}</div>
                    </c:if>

                    <div class="info-box">
                        <p>💡 <strong>Tip:</strong> Setting a realistic daily limit helps you stay on track with reducing plastic usage!</p>
                    </div>

                    <form action="settings" method="post">
                        <div class="form-group">
                            <label for="dailyLimit">Daily Plastic Usage Limit (items)</label>
                            <input type="number" id="dailyLimit" name="dailyLimit" min="1" max="100" 
                                   value="${sessionScope.user.dailyLimit}" required>
                        </div>
                        <button type="submit" class="btn">💾 Save Settings</button>
                    </form>

                    <div class="profile-info">
                        <h3>👤 Profile Information</h3>
                        <p><strong>Username:</strong> ${sessionScope.user.username}</p>
                        <p><strong>Email:</strong> ${sessionScope.user.email}</p>
                        <p><strong>Full Name:</strong> ${sessionScope.user.fullName}</p>
                        <p><strong>Current Daily Limit:</strong> <span style="color: var(--primary); font-weight: 600;">${sessionScope.user.dailyLimit} items</span></p>

                        <div style="margin-top: 24px; padding-top: 20px; border-top: 1px solid var(--border);">
                            <h3 style="font-size: 14px; font-weight: 600; margin-bottom: 12px;">🚨 Report a Problem</h3>
                            <form action="settings" method="post" style="margin-bottom: 16px;">
                                <input type="hidden" name="action" value="submitComplaint">
                                <div class="form-group" style="margin-bottom: 12px;">
                                    <textarea name="complaintText" rows="3" required style="width: 100%; padding: 10px; background: rgba(255, 255, 255, 0.03); border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 8px; color: #ffffff; font-size: 14px; font-family: inherit; resize: vertical;" placeholder="Describe your issue or complaint here..."></textarea>
                                </div>
                                <button type="submit" class="btn" style="background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%); box-shadow: 0 4px 12px rgba(245, 158, 11, 0.15); padding: 8px 16px;">✉️ Submit to Admin</button>
                            </form>
                        </div>

                        <div style="margin-top: 24px; padding-top: 20px; border-top: 1px solid var(--border);">
                            <a href="logout" class="btn btn-logout">🚪 Logout</a>
                        </div>
                    </div>
                </div>

                <!-- Right: Visual Concept Card -->
                <div class="card" style="display: flex; flex-direction: column; justify-content: space-between; overflow: hidden; padding: 0; margin-bottom: 0;">
                    <div style="position: relative; flex: 1; min-height: 250px; width: 100%;">
                        <img src="images/settings_concept.png" alt="A green sprout representing environmental goals" style="width: 100%; height: 100%; object-fit: cover; position: absolute; top:0; left:0;">
                    </div>
                    <div style="padding: 24px; background: rgba(2, 44, 34, 0.4);">
                        <h3 style="font-size: 16px; font-weight: 700; color: #ffffff; margin-bottom: 8px;">🌱 Set Targets, Grow Habitats</h3>
                        <p style="font-size: 13px; color: #94a3b8; line-height: 1.5;">Configuring a small daily plastic usage limit is the first step toward nature preservation. Small daily actions lead to monumental growth.</p>
                    </div>
                </div>
            </div>
        </main>
    </div>
</body>
</html>

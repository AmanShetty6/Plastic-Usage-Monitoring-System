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
<%
    // Calculate values
    int dailyLimit = 10;
    if (request.getSession().getAttribute("user") != null) {
        com.plastic.model.User user = (com.plastic.model.User) request.getSession().getAttribute("user");
        dailyLimit = user.getDailyLimit();
    }
    
    com.plastic.model.PlasticUsage todaysUsage = (com.plastic.model.PlasticUsage) request.getAttribute("todaysUsage");
    int todaysRecorded = todaysUsage != null ? todaysUsage.getTotalItems() : 0;
    int remaining = Math.max(0, dailyLimit - todaysRecorded);
    int ecoScore = 100;
    if (dailyLimit > 0) {
        double ratio = (double)todaysRecorded / dailyLimit;
        ecoScore = (int)Math.max(0, Math.min(100, 100 - (ratio * 100)));
    }
    
    pageContext.setAttribute("dailyLimit", dailyLimit);
    pageContext.setAttribute("todaysRecorded", todaysRecorded);
    pageContext.setAttribute("remaining", remaining);
    pageContext.setAttribute("ecoScore", ecoScore);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Record Plastic Usage - EcoTrace</title>
    <style>
        :root {
            --primary: #10b981;
            --primary-light: rgba(16, 185, 129, 0.15);
            --sidebar-bg: rgba(2, 44, 34, 0.95);
            --main-bg: linear-gradient(135deg, #022c22 0%, #064e3b 50%, #0f172a 100%);
            --text-dark: #f8fafc;
            --text-muted: #94a3b8;
            --card-bg: rgba(15, 23, 42, 0.45);
            --border-color: rgba(255, 255, 255, 0.08);
            --danger-light: rgba(239, 68, 68, 0.15);
            --danger-text: #fca5a5;
            --success-light: rgba(16, 185, 129, 0.15);
            --success-text: #34d399;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Inter', system-ui, -apple-system, sans-serif;
        }

        body {
            background: var(--main-bg) fixed;
            color: var(--text-dark);
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar exactly as in image */
        .sidebar {
            width: 260px;
            background-color: var(--sidebar-bg);
            color: white;
            display: flex;
            flex-direction: column;
            position: fixed;
            height: 100vh;
            z-index: 100;
        }

        .logo-section {
            padding: 24px;
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .logo-icon {
            width: 40px;
            height: 40px;
            background: #10b981;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
        }

        .logo-text h2 {
            font-size: 18px;
            font-weight: 700;
            line-height: 1.2;
        }

        .logo-text p {
            font-size: 11px;
            color: #a7f3d0;
        }

        .nav-links {
            padding: 16px;
            flex: 1;
        }

        .nav-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 14px 16px;
            color: #d1fae5;
            text-decoration: none;
            border-radius: 8px;
            margin-bottom: 8px;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.2s;
            position: relative;
        }

        .nav-item:hover, .nav-item.active {
            background-color: #10b981;
            color: white;
        }
        
        .badge {
            background: #ef4444;
            color: white;
            border-radius: 50%;
            width: 20px;
            height: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 11px;
            position: absolute;
            right: 16px;
        }

        .bottom-banner {
            margin: 16px;
            padding: 16px;
            background: linear-gradient(135deg, #059669, #10b981);
            border-radius: 12px;
            text-align: center;
        }

        /* Main Content */
        .main-content {
            flex: 1;
            margin-left: 260px;
            display: flex;
            flex-direction: column;
        }

        .top-navbar {
            height: 70px;
            background: transparent;
            border-bottom: 1px solid var(--border-color);
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 0 32px;
        }

        .user-profile {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .page-container {
            padding: 32px;
            max-width: 1200px;
            margin: 0 auto;
            width: 100%;
        }

        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 24px;
        }

        .page-title h1 {
            font-size: 24px;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .page-title p {
            color: var(--text-muted);
            font-size: 14px;
            margin-top: 4px;
        }

        .date-picker {
            padding: 8px 16px;
            border: 1px solid var(--border-color);
            border-radius: 8px;
            background: var(--card-bg);
            font-size: 14px;
            color: var(--text-dark);
            display: flex;
            align-items: center;
            gap: 8px;
        }

        /* Stats Row */
        .stats-row {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
            margin-bottom: 32px;
        }

        .stat-card {
            background: var(--card-bg);
            padding: 20px;
            border-radius: 12px;
            border: 1px solid var(--border-color);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            display: flex;
            align-items: center;
            gap: 16px;
        }

        .stat-icon {
            width: 48px;
            height: 48px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
        }

        .icon-green { background: rgba(16, 185, 129, 0.15); color: #10b981; }
        .icon-blue { background: rgba(59, 130, 246, 0.15); color: #3b82f6; }
        .icon-yellow { background: rgba(249, 115, 22, 0.15); color: #f97316; }
        .icon-purple { background: rgba(168, 85, 129, 0.15); color: #a855f7; }

        .stat-info h4 {
            font-size: 12px;
            color: var(--text-muted);
            font-weight: 600;
        }

        .stat-info .value {
            font-size: 20px;
            font-weight: 700;
            margin: 4px 0;
            display: flex;
            align-items: baseline;
            gap: 4px;
        }

        .stat-info .value span {
            font-size: 14px;
            font-weight: 500;
            color: var(--text-muted);
        }

        .stat-info .subtext {
            font-size: 12px;
            color: var(--text-muted);
        }

        /* Content Grid */
        .content-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 24px;
        }

        .card {
            background: var(--card-bg);
            border-radius: 12px;
            border: 1px solid var(--border-color);
            padding: 24px;
            margin-bottom: 24px;
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
        }

        .card-title {
            font-size: 16px;
            font-weight: 700;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        /* Form Area */
        .form-row {
            display: flex;
            gap: 16px;
            margin-bottom: 16px;
            align-items: flex-end;
        }

        .form-group {
            flex: 1;
        }

        .form-group label {
            display: block;
            font-size: 13px;
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 8px;
        }

        .form-control {
            width: 100%;
            padding: 12px;
            border: 1px solid var(--border-color);
            border-radius: 8px;
            font-size: 14px;
            background: rgba(255, 255, 255, 0.05);
            color: var(--text-dark);
            outline: none;
            transition: border-color 0.2s;
        }

        .form-control:focus {
            border-color: var(--primary);
        }
        
        .input-with-icon {
            position: relative;
            display: flex;
            align-items: center;
        }
        
        .input-with-icon .icon-left {
            position: absolute;
            left: 12px;
            width: 24px;
            height: 24px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 4px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
        }
        
        .input-with-icon select option {
            background: var(--sidebar-bg);
            color: var(--text-dark);
        }
        
        .input-with-icon select, .input-with-icon input[list] {
            padding-left: 44px;
        }

        .btn-add {
            background: transparent;
            border: 1px solid var(--primary);
            color: var(--primary);
            padding: 8px 16px;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            margin-top: 8px;
        }

        .btn-remove {
            background: var(--danger-light);
            color: var(--danger-text);
            border: none;
            width: 44px;
            height: 44px;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            margin-bottom: 2px;
        }

        .btn-save {
            background: var(--primary);
            color: white;
            border: none;
            width: 100%;
            padding: 16px;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            margin-top: 32px;
            transition: background 0.2s;
        }

        .btn-save:hover {
            background: #065f46;
        }

        /* Right Panel */
        .alert-box {
            background: var(--danger-light);
            border-radius: 12px;
            padding: 16px;
            margin-bottom: 24px;
        }

        .alert-box h4 {
            color: var(--text-dark);
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 12px;
        }

        .alert-box p {
            color: var(--danger-text);
            font-size: 13px;
            line-height: 1.5;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            padding: 12px 0;
            border-bottom: 1px solid var(--border-color);
            font-size: 14px;
        }

        .summary-row:last-child {
            border-bottom: none;
        }

        .summary-label {
            color: var(--text-muted);
            font-weight: 500;
        }

        .summary-value {
            font-weight: 600;
        }

        .status-badge {
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }

        .status-badge.normal { background: var(--success-light); color: var(--success-text); }
        .status-badge.high { background: var(--danger-light); color: var(--danger-text); }

        .history-table {
            width: 100%;
            border-collapse: collapse;
        }

        .history-table th {
            text-align: left;
            padding: 12px 0;
            color: var(--text-muted);
            font-size: 12px;
            font-weight: 600;
            border-bottom: 1px solid var(--border-color);
        }

        .history-table td {
            padding: 12px 0;
            font-size: 13px;
            font-weight: 500;
            border-bottom: 1px solid var(--border-color);
        }
        
        .history-table td.notes-cell {
            font-size: 11px;
            color: var(--text-muted);
            max-width: 120px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .history-table tr:last-child td {
            border-bottom: none;
        }
    </style>
</head>
<body>

    <!-- Sidebar -->
    <aside class="sidebar">
        <div class="logo-section">
            <div class="logo-icon">♻️</div>
            <div class="logo-text">
                <h2>EcoTrace</h2>
                <p>Sustainability Portal</p>
            </div>
        </div>
        
        <nav class="nav-links">
            <a href="dashboard" class="nav-item">
                <span>🏠</span> Dashboard
            </a>
            <a href="usage" class="nav-item active">
                <span>🍶</span> Record Usage
            </a>
            <a href="reports" class="nav-item">
                <span>📊</span> Usage Report
            </a>
            <a href="alerts" class="nav-item">
                <span>🔔</span> Alerts
                <c:if test="${unreadAlertCount > 0}">
                    <div class="badge">${unreadAlertCount}</div>
                </c:if>
            </a>
            <a href="settings" class="nav-item">
                <span>⚙️</span> Settings
            </a>
        </nav>
        
        <div class="bottom-banner">
            <div style="font-size: 24px; margin-bottom: 8px;">🌍</div>
            <h4 style="font-size: 14px; margin-bottom: 4px;">Keep Our Planet Clean</h4>
            <p style="font-size: 11px; opacity: 0.9;">Reduce Plastic, Save Earth</p>
        </div>
    </aside>

    <!-- Main Content -->
    <main class="main-content">
        <!-- Top Navbar -->
        <header class="top-navbar">
            <div>
                <span style="font-size: 20px; color: var(--text-muted); cursor: pointer;">☰</span>
            </div>
            <div class="user-profile">
                <div style="position: relative; width: 40px; height: 40px; border-radius: 10px; border: 1px solid var(--border-color); background: rgba(255, 255, 255, 0.03); display: flex; align-items: center; justify-content: center; cursor: pointer;" onclick="location.href='alerts'">
                    <span>🔔</span>
                    <c:if test="${unreadAlertCount > 0}">
                        <div style="position: absolute; top: -4px; right: -4px; width: 18px; height: 18px; background: #ef4444; color: white; border-radius: 50%; font-size: 10px; font-weight: 600; display: flex; align-items: center; justify-content: center;">${unreadAlertCount}</div>
                    </c:if>
                </div>
                <div style="width: 32px; height: 32px; background: var(--primary-light); color: white; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: 600;">
                    A
                </div>
                <span style="font-size: 14px; font-weight: 500;">Ankita ▾</span>
            </div>
        </header>

        <div class="page-container">
            <!-- Header -->
            <div class="page-header">
                <div class="page-title">
                    <h1>Record Plastic Usage 🧴</h1>
                    <p>Enter the plastic items you used today.</p>
                </div>
                <div class="date-picker">
                    <span>📅</span>
                    <input type="date" id="usageDateSelector" value="${selectedDate}" max="<%= new java.sql.Date(System.currentTimeMillis()) %>" onchange="window.location.href='usage?date=' + this.value" style="border: none; background: transparent; color: var(--text-dark); font-family: inherit; font-size: 14px; outline: none; cursor: pointer;">
                </div>
            </div>
            
            <c:if test="${not empty successMessage}">
                <div style="background: var(--success-light); color: var(--success-text); padding: 12px; border-radius: 8px; margin-bottom: 24px;">
                    ${successMessage}
                </div>
                <% session.removeAttribute("successMessage"); %>
            </c:if>
            <c:if test="${not empty errorMessage}">
                <div style="background: var(--danger-light); color: var(--danger-text); padding: 12px; border-radius: 8px; margin-bottom: 24px;">
                    ${errorMessage}
                </div>
                <% session.removeAttribute("errorMessage"); %>
            </c:if>

            <!-- Stats -->
            <div class="stats-row">
                <div class="stat-card">
                    <div class="stat-icon icon-green">⚖️</div>
                    <div class="stat-info">
                        <h4>Daily Limit</h4>
                        <div class="value">${dailyLimit} <span>Items</span></div>
                        <div class="subtext">Your daily target daily limit setted by user not admin</div>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon icon-blue">🧺</div>
                    <div class="stat-info">
                        <h4>Total Recorded</h4>
                        <div class="value">${todaysRecorded} <span>Items</span></div>
                        <div class="subtext">On ${selectedDate}</div>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon icon-yellow">⏰</div>
                    <div class="stat-info">
                        <h4>Remaining</h4>
                        <div class="value">${remaining} <span>Items</span></div>
                        <div class="subtext">You can still add</div>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon icon-purple">🍃</div>
                    <div class="stat-info">
                        <h4>Eco Score</h4>
                        <div class="value">${ecoScore}/100</div>
                        <div class="subtext">${ecoScore > 70 ? 'Good going!' : 'Needs improvement!'}</div>
                    </div>
                </div>
            </div>

            <!-- Content -->
            <div class="content-grid">
                <!-- Form Area -->
                <div class="card" style="border: none; padding: 0;">
                    <form action="usage" method="post" id="usageForm">
                        <input type="hidden" name="usageDate" value="${selectedDate}">
                        <div class="card" style="margin-bottom: 0;">
                            <h3 class="card-title">Enter Plastic Items Used</h3>
                            
                            <c:choose>
                                <c:when test="${recordExists}">
                                    <div style="background: rgba(16, 185, 129, 0.1); border-left: 4px solid #10b981; padding: 16px; border-radius: 8px; margin-bottom: 20px;">
                                        <h4 style="color: #34d399; margin-bottom: 8px;">✅ Record Submitted</h4>
                                        <p style="color: var(--text-dark); font-size: 13px;">You have already recorded your plastic usage for this date. The record has been sent to the admin and cannot be edited.</p>
                                    </div>
                                    <div style="background: rgba(255, 255, 255, 0.02); border-radius: 8px; padding: 24px; text-align: center; color: var(--text-muted);">
                                        <span style="font-size: 24px; display: block; margin-bottom: 8px;">🔒</span>
                                        Form is locked. Check the summary panel to see your recorded usage.
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div id="itemsContainer">
                                        <div class="form-row">
                                            <div class="form-group" style="flex: 2;">
                                                <label>Plastic Item</label>
                                                <div class="input-with-icon">
                                                    <div class="icon-left">🧴</div>
                                                    <input type="text" name="itemType[]" list="plasticItems" class="form-control" placeholder="Select or type custom item..." required>
                                                    <datalist id="plasticItems">
                                                        <c:forEach var="item" items="${plasticItems}">
                                                            <option value="${item.itemName}">
                                                        </c:forEach>
                                                    </datalist>
                                                </div>
                                            </div>
                                            <div class="form-group" style="flex: 1;">
                                                <label>Quantity (Items) <span style="color:red">*</span></label>
                                                <input type="number" name="quantity[]" class="form-control" value="0" min="1" required>
                                            </div>
                                            <div style="width: 44px;"></div> <!-- Spacer for alignment -->
                                        </div>
                                    </div>

                                    <button type="button" class="btn-add" onclick="addAnotherItem()">
                                        ➕ Add Another Plastic Item
                                    </button>

                                    <div style="margin-top: 24px; border-top: 1px solid var(--border-color); padding-top: 16px;">
                                        <label style="display: block; font-size: 13px; font-weight: 600; color: var(--text-dark); margin-bottom: 8px;">📝 Additional Details / Notes (Optional)</label>
                                        <textarea name="notes" class="form-control" rows="2" placeholder="Where did you use this plastic? Describe any specific details here..."></textarea>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        
                        <c:if test="${not recordExists}">
                            <button type="submit" class="btn-save">Save Usage</button>
                        </c:if>
                    </form>
                </div>

                <!-- Right Panel -->
                <div>
                    <!-- Alert -->
                    <c:choose>
                        <c:when test="${not empty latestAlert}">
                            <div class="alert-box" style="background: var(--danger-light); border-left: 4px solid #ef4444; padding: 16px; border-radius: 12px; margin-bottom: 24px;">
                                <h4 style="color: var(--text-dark); font-size: 14px; display: flex; align-items: center; gap: 8px; margin-bottom: 12px;">🚨 New Alert from Admin</h4>
                                <div style="background: rgba(239, 68, 68, 0.1); padding: 12px; border-radius: 8px; margin-top: 12px; color: var(--danger-text);">
                                    <strong style="text-transform: uppercase; font-size: 12px; letter-spacing: 0.5px;">${latestAlert.alertType}:</strong>
                                    <p style="margin-top: 4px; font-size: 13px; line-height: 1.5;">${latestAlert.message}</p>
                                    <p style="font-size: 11px; margin-top: 8px; opacity: 0.8;">
                                        <fmt:formatDate value="${latestAlert.createdAt}" pattern="MMMM dd, yyyy 'at' HH:mm"/>
                                    </p>
                                </div>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="alert-box" style="background: rgba(59, 130, 246, 0.1); border-left: 4px solid #3b82f6; padding: 16px; border-radius: 12px; margin-bottom: 24px;">
                                <h4 style="color: var(--text-dark); font-size: 14px; display: flex; align-items: center; gap: 8px; margin-bottom: 12px;">ℹ️ Usage Information</h4>
                                <div style="background: rgba(59, 130, 246, 0.05); padding: 12px; border-radius: 8px; margin-top: 12px;">
                                    <p style="color: #93c5fd; font-size: 13px; line-height: 1.5;">You have no new alerts. An alert will be automatically generated if your usage exceeds your daily limit of <strong>${dailyLimit} Items</strong>.</p>
                                </div>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <!-- Summary -->
                    <div class="card">
                        <h3 class="card-title">📄 Selected Date Summary</h3>
                        <div class="summary-row">
                            <span class="summary-label">Date Selected</span>
                            <span class="summary-value"><fmt:formatDate value="${selectedDate}" pattern="MMM dd, yyyy" /></span>
                        </div>
                        <div class="summary-row">
                            <span class="summary-label">Daily Limit</span>
                            <span class="summary-value">${dailyLimit} Items</span>
                        </div>
                        <div class="summary-row">
                            <span class="summary-label">Recorded</span>
                            <span class="summary-value">${todaysRecorded} Items</span>
                        </div>
                        <div class="summary-row">
                            <span class="summary-label">Remaining</span>
                            <span class="summary-value">${remaining} Items</span>
                        </div>
                        <div class="summary-row">
                            <span class="summary-label">Status</span>
                            <span class="status-badge ${todaysRecorded > dailyLimit ? 'high' : 'normal'}">
                                ${todaysRecorded > dailyLimit ? 'Exceeded Limit' : 'Within Limit'}
                            </span>
                        </div>
                    </div>

                    <!-- History -->
                    <div class="card">
                        <h3 class="card-title">⏱️ Usage History</h3>
                        <table class="history-table">
                            <thead>
                                <tr>
                                    <th>Date</th>
                                    <th style="text-align: center;">Total Items Used</th>
                                    <th>Details</th>
                                    <th style="text-align: right;">Status</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="usage" items="${recentUsage}">
                                    <tr>
                                        <td><fmt:formatDate value="${usage.usageDate}" pattern="dd/MM/yyyy" /></td>
                                        <td style="text-align: center;">${usage.totalItems}</td>
                                        <td class="notes-cell" title="${usage.notes}">${empty usage.notes ? '-' : usage.notes}</td>
                                        <td style="text-align: right;">
                                            <span class="status-badge ${usage.totalItems > dailyLimit ? 'high' : 'normal'}">
                                                ${usage.totalItems > dailyLimit ? 'High' : 'Normal'}
                                            </span>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <script>
        function addAnotherItem() {
            const container = document.getElementById('itemsContainer');
            const newRow = document.createElement('div');
            newRow.className = 'form-row';
            newRow.innerHTML = `
                <div class="form-group" style="flex: 2;">
                    <div class="input-with-icon">
                        <div class="icon-left">⋯</div>
                        <input type="text" name="itemType[]" list="plasticItems" class="form-control" placeholder="Select or type custom item..." required>
                    </div>
                </div>
                <div class="form-group" style="flex: 1;">
                    <input type="number" name="quantity[]" class="form-control" placeholder="Enter quantity" min="1" required>
                </div>
                <button type="button" class="btn-remove" onclick="this.parentElement.remove()">🗑️</button>
            `;
            container.appendChild(newRow);
        }
    </script>
</body>
</html>

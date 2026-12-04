<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.List" %>
<%
    int unreadAlertCount = 0;
    Object alertCountObj = request.getAttribute("unreadAlertCount");
    if (alertCountObj instanceof Number) {
        unreadAlertCount = ((Number) alertCountObj).intValue();
    }
    pageContext.setAttribute("unreadAlertCount", unreadAlertCount);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Plastic Usage Monitoring System</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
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

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            background: var(--main-bg) fixed;
            color: var(--text-dark);
            min-height: 100vh;
        }

        .app-container {
            display: flex;
            min-height: 100vh;
        }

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

        .logo-text {
            font-weight: 700;
            font-size: 16px;
            color: var(--text-dark);
        }

        .logo-subtext {
            font-size: 11px;
            color: var(--text-muted);
        }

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

        .nav-item:hover {
            background: var(--primary-light);
            color: var(--primary);
        }

        .nav-item.active {
            background: var(--primary);
            color: white;
        }

        .nav-icon {
            font-size: 18px;
            width: 24px;
            text-align: center;
        }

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

        .impact-title {
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 8px;
        }

        .impact-text {
            font-size: 12px;
            opacity: 0.9;
            line-height: 1.5;
        }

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

        .welcome-section p {
            color: var(--text-muted);
            font-size: 14px;
        }

        .user-section {
            display: flex;
            align-items: center;
            gap: 16px;
        }

        .notification-btn {
            width: 40px;
            height: 40px;
            border-radius: 10px;
            border: 1px solid var(--border);
            background: rgba(255, 255, 255, 0.03);
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            position: relative;
            font-size: 18px;
            color: var(--text-dark);
        }

        .notification-badge {
            position: absolute;
            top: -4px;
            right: -4px;
            width: 18px;
            height: 18px;
            background: var(--danger);
            color: white;
            border-radius: 50%;
            font-size: 10px;
            font-weight: 600;
            display: flex;
            align-items: center;
            justify-content: center;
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

        /* Stats Cards */
        .stats-row {
            display: grid;
            grid-template-columns: repeat(5, 1fr);
            gap: 20px;
            margin-bottom: 24px;
        }

        .stat-card {
            background: var(--card-bg);
            border-radius: 16px;
            padding: 20px;
            border: 1px solid var(--border);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            transition: transform 0.2s, box-shadow 0.2s;
        }

        .stat-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 40px rgba(0,0,0,0.15);
        }

        .stat-header {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 12px;
        }

        .stat-icon-box {
            width: 48px;
            height: 48px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
        }

        .stat-icon-box.green { background: rgba(16, 185, 129, 0.15); color: #10b981; }
        .stat-icon-box.blue { background: rgba(59, 130, 246, 0.15); color: #3b82f6; }
        .stat-icon-box.orange { background: rgba(249, 115, 22, 0.15); color: #f97316; }
        .stat-icon-box.purple { background: rgba(168, 85, 129, 0.15); color: #a855f7; }
        .stat-icon-box.teal { background: rgba(20, 184, 166, 0.15); color: #14b8a6; }

        .stat-info h3 {
            font-size: 24px;
            font-weight: 700;
            color: var(--text-dark);
        }

        .stat-info p {
            font-size: 12px;
            color: var(--text-muted);
        }

        .stat-change {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            font-size: 12px;
            font-weight: 500;
            padding: 4px 8px;
            border-radius: 20px;
            margin-top: 8px;
        }

        .stat-change.positive {
            background: rgba(16, 185, 129, 0.15);
            color: #34d399;
        }

        .stat-change.negative {
            background: rgba(239, 68, 68, 0.15);
            color: #fca5a5;
        }

        /* Content Grid */
        .content-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 24px;
            margin-bottom: 24px;
        }

        .card {
            background: var(--card-bg);
            border-radius: 16px;
            padding: 24px;
            border: 1px solid var(--border);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
        }

        .card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }

        .card-title {
            font-size: 16px;
            font-weight: 600;
        }

        .card-badge {
            background: var(--primary-light);
            color: var(--primary);
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 500;
        }

        .chart-container {
            height: 250px;
            position: relative;
        }

        /* Bin Status */
        .bin-list {
            display: flex;
            flex-direction: column;
            gap: 16px;
        }

        .bin-item {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .bin-icon {
            width: 40px;
            height: 40px;
            border-radius: 10px;
            background: #f1f5f9;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
        }

        .bin-info {
            flex: 1;
        }

        .bin-name {
            font-size: 14px;
            font-weight: 500;
            margin-bottom: 4px;
        }

        .bin-location {
            font-size: 12px;
            color: var(--text-muted);
        }

        .bin-progress {
            width: 100px;
        }

        .progress-bar {
            height: 6px;
            background: var(--border);
            border-radius: 3px;
            overflow: hidden;
            margin-bottom: 4px;
        }

        .progress-fill {
            height: 100%;
            border-radius: 3px;
            transition: width 0.3s;
        }

        .progress-fill.high { background: var(--success); }
        .progress-fill.medium { background: var(--warning); }
        .progress-fill.low { background: var(--danger); }

        .progress-text {
            font-size: 11px;
            color: var(--text-muted);
            text-align: right;
        }

        /* Activity Section */
        .activity-list {
            display: flex;
            flex-direction: column;
            gap: 16px;
        }

        .activity-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px;
            border-radius: 12px;
            background: #f8fafc;
        }

        .activity-icon {
            width: 40px;
            height: 40px;
            border-radius: 10px;
            background: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
        }

        .activity-content {
            flex: 1;
        }

        .activity-title {
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 2px;
            color: #1e293b;
        }

        .activity-desc {
            font-size: 12px;
            color: #475569;
        }

        .activity-time {
            font-size: 11px;
            color: #64748b;
        }

        /* Bottom Section */
        .bottom-grid {
            display: grid;
            grid-template-columns: 1fr 2fr 1fr;
            gap: 24px;
        }

        /* Quick Actions */
        .quick-actions {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 12px;
        }

        .action-btn {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 8px;
            padding: 20px 12px;
            border-radius: 12px;
            border: 1px solid var(--border);
            background: white;
            text-decoration: none;
            color: #1e293b;
            transition: all 0.2s;
        }

        .action-btn:hover {
            border-color: var(--primary);
            background: var(--primary-light);
        }

        .action-icon {
            width: 48px;
            height: 48px;
            border-radius: 12px;
            background: var(--primary-light);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
        }

        .action-text {
            font-size: 12px;
            font-weight: 500;
        }

        /* Leaderboard */
        .leaderboard-list {
            display: flex;
            flex-direction: column;
            gap: 12px;
        }

        .leader-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px;
            border-radius: 12px;
            background: #f8fafc;
        }

        .leader-rank {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 700;
            font-size: 14px;
        }

        .leader-rank.gold {
            background: linear-gradient(135deg, #fcd34d, #f59e0b);
            color: white;
        }

        .leader-rank.silver {
            background: linear-gradient(135deg, #e5e7eb, #9ca3af);
            color: white;
        }

        .leader-rank.bronze {
            background: linear-gradient(135deg, #fed7aa, #f97316);
            color: white;
        }

        .leader-info {
            flex: 1;
        }

        .leader-name {
            font-size: 14px;
            font-weight: 500;
        }

        .leader-score {
            font-size: 12px;
            color: var(--text-muted);
        }

        .leader-bar {
            width: 60px;
            height: 6px;
            background: var(--border);
            border-radius: 3px;
            overflow: hidden;
        }

        .leader-bar-fill {
            height: 100%;
            border-radius: 3px;
            background: var(--success);
        }

        /* Responsive */
        @media (max-width: 1200px) {
            .stats-row {
                grid-template-columns: repeat(3, 1fr);
            }
            .content-grid {
                grid-template-columns: 1fr;
            }
            .bottom-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 768px) {
            .sidebar {
                width: 70px;
            }
            .logo-text, .logo-subtext, .nav-item span:not(.badge) {
                display: none;
            }
            .main-content {
                margin-left: 70px;
                padding: 16px;
            }
            .stats-row {
                grid-template-columns: repeat(2, 1fr);
            }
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
                        <div class="logo-text">Plastic Usage</div>
                        <div class="logo-subtext">Monitoring System</div>
                    </div>
                </div>
            </div>
            
            <nav class="sidebar-nav">
                <a href="dashboard" class="nav-item active">
                    <span class="nav-icon">📊</span>
                    <span>Dashboard</span>
                </a>

                <a href="usage" class="nav-item">
                    <span class="nav-icon">🍶</span>
                    <span>Record Usage</span>
                </a>
                <a href="reports" class="nav-item">
                    <span class="nav-icon">📊</span>
                    <span>Usage Report</span>
                </a>

                <a href="alerts" class="nav-item" style="position: relative;">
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
                    <div class="impact-title">🌍 Small Steps, Big Impact</div>
                    <div class="impact-text">Together we can reduce plastic waste and build a greener future!</div>
                </div>
            </div>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <!-- Header -->
            <header class="header">
                <div class="welcome-section">
                    <h1>Welcome Back, ${user.fullName} 🌱</h1>
                    <p>Together we can reduce plastic waste and build a better tomorrow.</p>
                </div>
                <div class="user-section">
                    <button class="notification-btn" onclick="location.href='alerts'">
                        🔔
                        <c:if test="${unreadAlertCount > 0}">
                            <span class="notification-badge">${unreadAlertCount}</span>
                        </c:if>
                    </button>
                    <div class="user-profile" onclick="location.href='settings'">
                        <div class="user-avatar">${user.fullName.charAt(0)}</div>
                        <span style="font-weight: 500; font-size: 14px;">${user.fullName}</span>
                        <span style="font-size: 12px; color: var(--text-muted);">▼</span>
                    </div>
                </div>
            </header>

            <!-- Dashboard Hero Banner -->
            <div class="dashboard-banner" style="position: relative; height: 160px; border-radius: 16px; overflow: hidden; margin-bottom: 24px; border: 1px solid var(--border);">
                <img src="images/dashboard_banner.png" alt="Clean Nature Park" style="width: 100%; height: 100%; object-fit: cover; filter: brightness(0.8);">
                <div style="position: absolute; bottom: 0; left: 0; right: 0; padding: 24px; background: linear-gradient(0deg, rgba(2, 44, 34, 0.95) 0%, rgba(2, 44, 34, 0.2) 60%, transparent 100%); display: flex; align-items: flex-end; justify-content: space-between;">
                    <div>
                        <h2 style="font-size: 20px; font-weight: 800; color: #ffffff;">EcoTrace Tracking System</h2>
                        <p style="font-size: 13px; color: #a7f3d0; margin-top: 4px;">Log your daily actions and protect our environment.</p>
                    </div>
                </div>
            </div>



            <!-- Bottom Section -->
            <div class="bottom-grid">
                <!-- Quick Actions -->
                <div class="card">
                    <div class="card-header">
                        <h3 class="card-title">⚡ Quick Actions</h3>
                    </div>
                    <div class="quick-actions">

                        <a href="usage" class="action-btn">
                            <div class="action-icon" style="background: #dcfce7;">🍶</div>
                            <span class="action-text">Record Usage</span>
                        </a>
                        <a href="reports" class="action-btn">
                            <div class="action-icon" style="background: #f3e8ff;">📊</div>
                            <span class="action-text">Usage Report</span>
                        </a>
                    </div>
                </div>



                <!-- Eco Tips -->
                <div class="card">
                    <div class="card-header">
                        <h3 class="card-title">💡 Eco Tips</h3>
                    </div>
                    <div style="display: flex; flex-direction: column; gap: 12px;">
                        <div style="padding: 12px; background: linear-gradient(135deg, #dcfce7, #bbf7d0); border-radius: 12px;">
                            <div style="font-weight: 600; font-size: 13px; color: #166534; margin-bottom: 4px;">🔄 Use Reusable Bags</div>
                            <div style="font-size: 12px; color: #15803d;">Carry cloth bags to avoid plastic bags</div>
                        </div>
                        <div style="padding: 12px; background: linear-gradient(135deg, #dbeafe, #bfdbfe); border-radius: 12px;">
                            <div style="font-weight: 600; font-size: 13px; color: #1e40af; margin-bottom: 4px;">🍶 Carry Water Bottle</div>
                            <div style="font-size: 12px; color: #1d4ed8;">Use refillable bottles instead of buying</div>
                        </div>
                        <div style="padding: 12px; background: linear-gradient(135deg, #ffedd5, #fed7aa); border-radius: 12px;">
                            <div style="font-weight: 600; font-size: 13px; color: #9a3412; margin-bottom: 4px;">♻️ Recycle Properly</div>
                            <div style="font-size: 12px; color: #c2410c;">Separate recyclable plastics correctly</div>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>

</body>
</html>

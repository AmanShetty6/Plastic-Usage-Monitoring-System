<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page import="java.util.Map" %>
<%
    // Safely extract all stats values
    double usageWidth = 0.0;
    double dailyTotal = 0;
    double dailyLimit = 10;
    double dailyRemaining = 10;
    boolean limitExceeded = false;
    boolean nearLimit = false;
    String dailyCardClass = "success";
    String dailyStrokeColor = "#1abc9c";

    try {
        Object dsObj = request.getAttribute("dailyStats");
        if (dsObj instanceof Map) {
            Map<?, ?> ds = (Map<?, ?>) dsObj;
            Object totalItemsObj = ds.get("totalItems");
            Object limitObj = ds.get("dailyLimit");
            Object remainingObj = ds.get("remainingLimit");
            Object exceededObj = ds.get("limitExceeded");

            if (totalItemsObj instanceof Number) dailyTotal = ((Number) totalItemsObj).doubleValue();
            if (limitObj instanceof Number) dailyLimit = ((Number) limitObj).doubleValue();
            if (remainingObj instanceof Number) dailyRemaining = ((Number) remainingObj).doubleValue();
            if (exceededObj instanceof Boolean) limitExceeded = (Boolean) exceededObj;

            if (dailyLimit > 0) {
                usageWidth = (dailyTotal * 100.0) / dailyLimit;
                if (usageWidth > 100.0) usageWidth = 100.0;
                if (usageWidth < 0.0) usageWidth = 0.0;
            }
            nearLimit = dailyTotal > dailyLimit * 0.8;

            if (limitExceeded) {
                dailyCardClass = "danger";
                dailyStrokeColor = "#e74c3c";
            } else if (nearLimit) {
                dailyCardClass = "warning";
                dailyStrokeColor = "#f39c12";
            }
        }
    } catch (Exception ignore) {}

    // Weekly stats
    double weeklyTotal = 0;
    double weeklyAvg = 0;
    try {
        Object wsObj = request.getAttribute("weeklyStats");
        if (wsObj instanceof Map) {
            Map<?, ?> ws = (Map<?, ?>) wsObj;
            Object totalObj = ws.get("totalItems");
            Object avgObj = ws.get("averageDaily");
            if (totalObj instanceof Number) weeklyTotal = ((Number) totalObj).doubleValue();
            if (avgObj instanceof Number) weeklyAvg = ((Number) avgObj).doubleValue();
        }
    } catch (Exception ignore) {}

    // Monthly stats
    double monthlyTotal = 0;
    double monthlyAvg = 0;
    double monthlyBottles = 0;
    double monthlyBags = 0;
    double monthlyCovers = 0;
    double monthlyOther = 0;
    try {
        Object msObj = request.getAttribute("monthlyStats");
        if (msObj instanceof Map) {
            Map<?, ?> ms = (Map<?, ?>) msObj;
            Object totalObj = ms.get("totalItems");
            Object avgObj = ms.get("averageDaily");
            Object bottlesObj = ms.get("totalBottles");
            Object bagsObj = ms.get("totalBags");
            Object coversObj = ms.get("totalCovers");
            Object otherObj = ms.get("totalOtherItems");
            if (totalObj instanceof Number) monthlyTotal = ((Number) totalObj).doubleValue();
            if (avgObj instanceof Number) monthlyAvg = ((Number) avgObj).doubleValue();
            if (bottlesObj instanceof Number) monthlyBottles = ((Number) bottlesObj).doubleValue();
            if (bagsObj instanceof Number) monthlyBags = ((Number) bagsObj).doubleValue();
            if (coversObj instanceof Number) monthlyCovers = ((Number) coversObj).doubleValue();
            if (otherObj instanceof Number) monthlyOther = ((Number) otherObj).doubleValue();
        }
    } catch (Exception ignore) {}

    pageContext.setAttribute("dailyTotal", (int)dailyTotal);
    pageContext.setAttribute("dailyLimit", (int)dailyLimit);
    pageContext.setAttribute("dailyRemaining", (int)dailyRemaining);
    pageContext.setAttribute("dailyCardClass", dailyCardClass);
    pageContext.setAttribute("dailyStrokeColor", dailyStrokeColor);
    pageContext.setAttribute("usageWidth", usageWidth);
    pageContext.setAttribute("weeklyTotal", (int)weeklyTotal);
    pageContext.setAttribute("weeklyAvg", weeklyAvg);
    pageContext.setAttribute("monthlyTotal", (int)monthlyTotal);
    pageContext.setAttribute("monthlyAvg", monthlyAvg);
    pageContext.setAttribute("monthlyBottles", (int)monthlyBottles);
    pageContext.setAttribute("monthlyBags", (int)monthlyBags);
    pageContext.setAttribute("monthlyCovers", (int)monthlyCovers);
    pageContext.setAttribute("monthlyOther", (int)monthlyOther);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Plastic Usage Monitoring System</title>
    <style>
        :root {
            --ocean-blue: #1e3a5f;
            --deep-teal: #0f4c5c;
            --recycling-teal: #1abc9c;
            --eco-green: #2ecc71;
            --coral: #e74c3c;
            --soft-coral: #ff7675;
            --light-bg: #f0f7ff;
            --card-bg: rgba(255,255,255,0.85);
            --glass-border: rgba(255,255,255,0.4);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            background: linear-gradient(135deg, #e0f7fa 0%, #f0f7ff 50%, #e8f5e9 100%);
            min-height: 100vh;
            position: relative;
            overflow-x: hidden;
            color: #2c3e50;
        }

        /* Floating Background Elements */
        .floating-bg {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            pointer-events: none;
            z-index: 0;
            overflow: hidden;
        }

        .float-item {
            position: absolute;
            opacity: 0.06;
            animation: floatUp linear infinite;
        }

        .float-bottle { animation-duration: 18s; left: 5%; font-size: 40px; }
        .float-leaf   { animation-duration: 22s; left: 20%; font-size: 30px; animation-delay: -5s; }
        .float-recycle{ animation-duration: 25s; left: 40%; font-size: 45px; animation-delay: -10s; }
        .float-bag    { animation-duration: 20s; left: 60%; font-size: 35px; animation-delay: -3s; }
        .float-leaf2  { animation-duration: 24s; left: 75%; font-size: 28px; animation-delay: -8s; }
        .float-bottle2{ animation-duration: 19s; left: 90%; font-size: 38px; animation-delay: -12s; }

        @keyframes floatUp {
            0% { transform: translateY(110vh) rotate(0deg); opacity: 0; }
            10% { opacity: 0.06; }
            90% { opacity: 0.06; }
            100% { transform: translateY(-20vh) rotate(360deg); opacity: 0; }
        }

        /* Header */
        .header {
            background: linear-gradient(135deg, var(--deep-teal) 0%, var(--ocean-blue) 100%);
            color: white;
            padding: 16px 0;
            position: sticky;
            top: 0;
            z-index: 100;
            box-shadow: 0 4px 20px rgba(30,58,95,0.3);
            backdrop-filter: blur(10px);
        }

        .container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 0 24px;
            position: relative;
            z-index: 1;
        }

        .nav {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 22px;
            font-weight: 700;
        }

        .logo-icon {
            width: 40px;
            height: 40px;
            background: linear-gradient(135deg, var(--recycling-teal), var(--eco-green));
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 2px 10px rgba(26,188,156,0.4);
        }

        .nav-links {
            display: flex;
            gap: 8px;
            align-items: center;
        }

        .nav-links a {
            color: rgba(255,255,255,0.9);
            text-decoration: none;
            padding: 8px 16px;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.3s;
            position: relative;
        }

        .nav-links a:hover {
            background: rgba(255,255,255,0.15);
            color: white;
            transform: translateY(-1px);
        }

        .nav-links a.active {
            background: rgba(255,255,255,0.2);
            color: white;
        }

        .logout-btn {
            background: linear-gradient(135deg, var(--coral), var(--soft-coral));
            color: white;
            padding: 8px 18px;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
            font-size: 13px;
            transition: all 0.3s;
            box-shadow: 0 2px 8px rgba(231,76,60,0.3);
        }

        .logout-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(231,76,60,0.4);
        }

        /* Main */
        .main-content {
            padding: 30px 0 60px;
            position: relative;
            z-index: 1;
        }

        /* Welcome Banner */
        .welcome-banner {
            background: linear-gradient(135deg, rgba(26,188,156,0.15) 0%, rgba(46,204,113,0.15) 100%);
            border: 1px solid rgba(26,188,156,0.3);
            border-radius: 16px;
            padding: 24px 30px;
            margin-bottom: 30px;
            display: flex;
            align-items: center;
            gap: 20px;
            backdrop-filter: blur(8px);
        }

        .welcome-icon {
            font-size: 48px;
            animation: bounce 2s ease infinite;
        }

        @keyframes bounce {
            0%, 100% { transform: translateY(0); }
            50% { transform: translateY(-8px); }
        }

        .welcome-text h2 {
            font-size: 24px;
            color: var(--ocean-blue);
            margin-bottom: 4px;
        }

        .welcome-text p {
            color: #5a6c7d;
            font-size: 15px;
        }

        /* Stats Grid */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
            gap: 24px;
            margin-bottom: 30px;
        }

        .stat-card {
            background: var(--card-bg);
            border-radius: 20px;
            padding: 28px 24px;
            text-align: center;
            transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            border: 1px solid var(--glass-border);
            backdrop-filter: blur(12px);
            box-shadow: 0 8px 32px rgba(30,58,95,0.08);
            position: relative;
            overflow: hidden;
        }

        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            border-radius: 20px 20px 0 0;
        }

        .stat-card:hover {
            transform: translateY(-8px) scale(1.02);
            box-shadow: 0 16px 48px rgba(30,58,95,0.15);
        }

        .stat-card.success::before { background: linear-gradient(90deg, var(--eco-green), #27ae60); }
        .stat-card.warning::before { background: linear-gradient(90deg, #f39c12, #e67e22); }
        .stat-card.danger::before  { background: linear-gradient(90deg, var(--coral), #c0392b); }
        .stat-card.info::before    { background: linear-gradient(90deg, var(--recycling-teal), #16a085); }

        .stat-icon {
            font-size: 42px;
            margin-bottom: 12px;
            display: block;
        }

        .stat-number {
            font-size: 40px;
            font-weight: 800;
            margin-bottom: 6px;
            background: linear-gradient(135deg, var(--ocean-blue), var(--recycling-teal));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .stat-card.danger .stat-number {
            background: linear-gradient(135deg, var(--coral), var(--soft-coral));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .stat-card.warning .stat-number {
            background: linear-gradient(135deg, #f39c12, #e67e22);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .stat-card.success .stat-number {
            background: linear-gradient(135deg, var(--eco-green), #27ae60);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .stat-label {
            color: #7f8c8d;
            font-size: 13px;
            text-transform: uppercase;
            letter-spacing: 1.5px;
            font-weight: 600;
        }

        .stat-meta {
            margin-top: 10px;
            font-size: 13px;
            color: #95a5a6;
        }

        /* Circular Progress */
        .circle-progress {
            width: 120px;
            height: 120px;
            margin: 0 auto 12px;
            position: relative;
        }

        .circle-progress svg {
            transform: rotate(-90deg);
        }

        .circle-bg {
            fill: none;
            stroke: #ecf0f1;
            stroke-width: 8;
        }

        .circle-fill {
            fill: none;
            stroke-width: 8;
            stroke-linecap: round;
            transition: stroke-dashoffset 1.5s ease-out;
        }

        .circle-text {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            text-align: center;
        }

        .circle-number {
            font-size: 28px;
            font-weight: 800;
            color: var(--ocean-blue);
        }

        .circle-label {
            font-size: 11px;
            color: #95a5a6;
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
            border-radius: 20px;
            border: 1px solid var(--glass-border);
            backdrop-filter: blur(12px);
            box-shadow: 0 8px 32px rgba(30,58,95,0.08);
            overflow: hidden;
            transition: transform 0.3s;
        }

        .card:hover {
            transform: translateY(-3px);
        }

        .card-header {
            padding: 22px 24px 16px;
            display: flex;
            align-items: center;
            gap: 12px;
            border-bottom: 1px solid rgba(236,240,241,0.8);
        }

        .card-header-icon {
            width: 36px;
            height: 36px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
        }

        .card-header h3 {
            font-size: 17px;
            color: var(--ocean-blue);
            font-weight: 700;
        }

        .card-body {
            padding: 20px 24px 24px;
        }

        /* Usage List */
        .usage-list {
            list-style: none;
        }

        .usage-item {
            padding: 16px;
            border-radius: 12px;
            margin-bottom: 10px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: rgba(240,247,255,0.6);
            border: 1px solid rgba(224,240,255,0.5);
            transition: all 0.3s;
        }

        .usage-item:hover {
            background: rgba(224,240,255,0.8);
            transform: translateX(4px);
        }

        .usage-icon {
            font-size: 28px;
            margin-right: 12px;
        }

        .usage-info {
            flex: 1;
        }

        .usage-date {
            font-weight: 700;
            color: var(--ocean-blue);
            font-size: 14px;
        }

        .usage-detail {
            font-size: 12px;
            color: #7f8c8d;
            margin-top: 2px;
        }

        .usage-count {
            background: linear-gradient(135deg, var(--recycling-teal), var(--eco-green));
            color: white;
            padding: 6px 14px;
            border-radius: 20px;
            font-size: 13px;
            font-weight: 700;
            box-shadow: 0 2px 8px rgba(26,188,156,0.3);
        }

        /* Alert List */
        .alert-list {
            list-style: none;
        }

        .alert-item {
            padding: 14px 16px;
            border-radius: 12px;
            margin-bottom: 10px;
            background: rgba(255,243,205,0.5);
            border-left: 4px solid #f39c12;
            display: flex;
            gap: 12px;
            align-items: flex-start;
            transition: all 0.3s;
        }

        .alert-item:hover {
            transform: translateX(4px);
        }

        .alert-item.danger {
            background: rgba(253,242,242,0.6);
            border-left-color: var(--coral);
        }

        .alert-item.success {
            background: rgba(232,245,233,0.6);
            border-left-color: var(--eco-green);
        }

        .alert-icon {
            font-size: 22px;
            flex-shrink: 0;
        }

        .alert-content {
            flex: 1;
        }

        .alert-message {
            font-size: 14px;
            color: #2c3e50;
            margin-bottom: 4px;
            font-weight: 500;
        }

        .alert-time {
            font-size: 12px;
            color: #95a5a6;
        }

        /* Buttons */
        .btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 12px 24px;
            background: linear-gradient(135deg, var(--recycling-teal), var(--eco-green));
            color: white;
            text-decoration: none;
            border-radius: 12px;
            font-weight: 700;
            font-size: 14px;
            transition: all 0.3s;
            border: none;
            cursor: pointer;
            box-shadow: 0 4px 15px rgba(26,188,156,0.3);
        }

        .btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 25px rgba(26,188,156,0.4);
        }

        .btn-secondary {
            background: linear-gradient(135deg, var(--ocean-blue), #34495e);
            box-shadow: 0 4px 15px rgba(30,58,95,0.3);
        }

        .btn-secondary:hover {
            box-shadow: 0 8px 25px rgba(30,58,95,0.4);
        }

        .btn-coral {
            background: linear-gradient(135deg, var(--coral), var(--soft-coral));
            box-shadow: 0 4px 15px rgba(231,76,60,0.3);
        }

        .btn-coral:hover {
            box-shadow: 0 8px 25px rgba(231,76,60,0.4);
        }

        /* Progress Bar */
        .progress-bar {
            width: 100%;
            height: 10px;
            background-color: #ecf0f1;
            border-radius: 10px;
            overflow: hidden;
            margin: 12px 0 8px;
        }

        .progress-fill {
            height: 100%;
            background: linear-gradient(90deg, var(--recycling-teal), var(--eco-green));
            border-radius: 10px;
            transition: width 1s ease-out;
        }

        .progress-fill.warning {
            background: linear-gradient(90deg, #f39c12, #e67e22);
        }

        .progress-fill.danger {
            background: linear-gradient(90deg, var(--coral), var(--soft-coral));
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 40px 20px;
            color: #95a5a6;
        }

        .empty-state-icon {
            font-size: 56px;
            margin-bottom: 16px;
            display: block;
            animation: pulse 2s ease infinite;
        }

        @keyframes pulse {
            0%, 100% { transform: scale(1); opacity: 0.8; }
            50% { transform: scale(1.1); opacity: 1; }
        }

        /* Chart Cards */
        .chart-card {
            margin-bottom: 24px;
        }

        .chart-container {
            padding: 20px;
        }

        /* Quick Actions */
        .quick-actions {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 16px;
            margin-top: 24px;
        }

        .action-btn {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 10px;
            padding: 24px;
            background: var(--card-bg);
            border-radius: 20px;
            border: 1px solid var(--glass-border);
            text-decoration: none;
            color: var(--ocean-blue);
            font-weight: 700;
            font-size: 15px;
            transition: all 0.4s;
            backdrop-filter: blur(12px);
            box-shadow: 0 8px 32px rgba(30,58,95,0.08);
        }

        .action-btn .action-icon {
            font-size: 40px;
        }

        .action-btn:hover {
            transform: translateY(-6px);
            box-shadow: 0 16px 48px rgba(30,58,95,0.15);
        }

        .action-btn.blue:hover { border-color: var(--recycling-teal); }
        .action-btn.green:hover { border-color: var(--eco-green); }
        .action-btn.coral:hover { border-color: var(--coral); }

        /* Footer */
        .dashboard-footer {
            text-align: center;
            padding: 40px 20px 20px;
            margin-top: 20px;
            position: relative;
        }

        .wave-svg {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            overflow: hidden;
            line-height: 0;
        }

        .wave-svg svg {
            display: block;
            width: calc(100% + 2px);
            height: 60px;
        }

        .footer-text {
            color: var(--ocean-blue);
            font-size: 15px;
            font-weight: 500;
            opacity: 0.8;
            padding-top: 50px;
        }

        /* Responsive */
        @media (max-width: 768px) {
            .content-grid { grid-template-columns: 1fr; }
            .stats-grid { grid-template-columns: 1fr; }
            .quick-actions { grid-template-columns: 1fr; }
            .nav { flex-direction: column; gap: 12px; }
            .nav-links { flex-wrap: wrap; justify-content: center; }
            .welcome-banner { flex-direction: column; text-align: center; }
        }
    </style>
</head>
<body>
    <!-- Floating Background -->
    <div class="floating-bg">
        <div class="float-item float-bottle">🍶</div>
        <div class="float-item float-leaf">🌿</div>
        <div class="float-item float-recycle">♻️</div>
        <div class="float-item float-bag">🛍️</div>
        <div class="float-item float-leaf2">🍃</div>
        <div class="float-item float-bottle2">🧴</div>
    </div>

    <header class="header">
        <div class="container">
            <nav class="nav">
                <div class="logo">
                    <div class="logo-icon">♻️</div>
                    <span>EcoTrack Plastic Monitor</span>
                </div>
                <div class="nav-links">
                    <a href="dashboard" class="active">Dashboard</a>
                    <a href="usage">Record Usage</a>
                    <a href="waste">Waste Collection</a>
                    <a href="reports">Reports</a>
                    <a href="suggestions">Suggestions</a>
                    <a href="alerts">Alerts ${unreadAlertCount > 0 ? '(' + unreadAlertCount + ')' : ''}</a>
                    <a href="settings">Settings</a>
                    <a href="logout" class="logout-btn">Logout</a>
                </div>
            </nav>
        </div>
    </header>

    <main class="main-content">
        <div class="container">
            <!-- Welcome Banner -->
            <div class="welcome-banner">
                <div class="welcome-icon">🌍</div>
                <div class="welcome-text">
                    <h2>Welcome back, ${user.fullName}!</h2>
                    <p>Every small step counts. Let's track and reduce plastic waste together for a greener planet.</p>
                </div>
            </div>

            <!-- Stats Grid with Circular Progress -->
            <div class="stats-grid">
                <div class="stat-card ${dailyCardClass}">
                    <span class="stat-icon">🍶</span>
                    <div class="circle-progress">
                        <svg width="120" height="120" viewBox="0 0 120 120">
                            <circle class="circle-bg" cx="60" cy="60" r="52"/>
                            <circle class="circle-fill" id="dailyCircle"
                                    cx="60" cy="60" r="52"
                                    stroke="${dailyStrokeColor}"
                                    stroke-dasharray="326.73"
                                    stroke-dashoffset="326.73"
                                    data-percent="${usageWidth}"/>
                        </svg>
                        <div class="circle-text">
                            <div class="circle-number" id="dailyCounter">0</div>
                            <div class="circle-label">of ${dailyLimit}</div>
                        </div>
                    </div>
                    <div class="stat-label">Today's Plastic Usage</div>
                    <div class="stat-meta">${dailyRemaining} items remaining</div>
                </div>

                <div class="stat-card info">
                    <span class="stat-icon">📊</span>
                    <div class="stat-number" id="weeklyCounter">0</div>
                    <div class="stat-label">This Week</div>
                    <div class="stat-meta">Avg <fmt:formatNumber value="${weeklyAvg}" maxFractionDigits="1"/> per day</div>
                </div>

                <div class="stat-card info">
                    <span class="stat-icon">🗓️</span>
                    <div class="stat-number" id="monthlyCounter">0</div>
                    <div class="stat-label">This Month</div>
                    <div class="stat-meta">Avg <fmt:formatNumber value="${monthlyAvg}" maxFractionDigits="1"/> per day</div>
                </div>

                <div class="stat-card success">
                    <span class="stat-icon">🎯</span>
                    <div class="stat-number">${dailyLimit}</div>
                    <div class="stat-label">Daily Limit</div>
                    <div class="stat-meta">Set your goal in Settings</div>
                </div>
            </div>

            <!-- Charts Row -->
            <div class="content-grid">
                <div class="card chart-card">
                    <div class="card-header">
                        <div class="card-header-icon" style="background: linear-gradient(135deg, #e0f7fa, #b2ebf2);">📈</div>
                        <h3>7-Day Usage Trend</h3>
                    </div>
                    <div class="chart-container">
                        <canvas id="usageChart" height="120"></canvas>
                    </div>
                </div>

                <div class="card chart-card">
                    <div class="card-header">
                        <div class="card-header-icon" style="background: linear-gradient(135deg, #e8f5e9, #c8e6c9);">🍩</div>
                        <h3>Category Breakdown</h3>
                    </div>
                    <div class="chart-container" style="display:flex; justify-content:center;">
                        <canvas id="categoryChart" style="max-width:320px; max-height:320px;"></canvas>
                    </div>
                </div>
            </div>

            <!-- Content Grid: Recent Usage & Alerts -->
            <div class="content-grid">
                <div class="card">
                    <div class="card-header">
                        <div class="card-header-icon" style="background: linear-gradient(135deg, #fff3e0, #ffe0b2);">📝</div>
                        <h3>Recent Usage Activity</h3>
                    </div>
                    <div class="card-body">
                        <c:choose>
                            <c:when test="${empty recentUsage}">
                                <div class="empty-state">
                                    <div class="empty-state-icon">📊</div>
                                    <p>No usage data recorded yet.</p>
                                    <a href="usage" class="btn">Record Your First Usage</a>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <ul class="usage-list">
                                    <c:forEach var="usage" items="${recentUsage}">
                                        <li class="usage-item">
                                            <span class="usage-icon">🧴</span>
                                            <div class="usage-info">
                                                <div class="usage-date">
                                                    <fmt:formatDate value="${usage.usageDate}" pattern="MMM dd, yyyy"/>
                                                </div>
                                                <div class="usage-detail">
                                                    🍶 ${usage.plasticBottles}  |  🛍️ ${usage.plasticBags}  |  📦 ${usage.plasticCovers}  |  🔹 ${usage.otherPlasticItems}
                                                </div>
                                            </div>
                                            <span class="usage-count">${usage.totalItems} items</span>
                                        </li>
                                    </c:forEach>
                                </ul>
                                <div style="text-align: center; margin-top: 20px;">
                                    <a href="usage" class="btn">Record New Usage</a>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <div class="card">
                    <div class="card-header">
                        <div class="card-header-icon" style="background: linear-gradient(135deg, #fce4ec, #f8bbd9);">🔔</div>
                        <h3>Recent Alerts</h3>
                    </div>
                    <div class="card-body">
                        <c:choose>
                            <c:when test="${empty recentAlerts}">
                                <div class="empty-state">
                                    <div class="empty-state-icon">✨</div>
                                    <p>All clear! No alerts right now.</p>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <ul class="alert-list">
                                    <c:forEach var="alert" items="${recentAlerts}">
                                        <li class="alert-item ${alert.alertType == 'DAILY_LIMIT_EXCEEDED' ? 'danger' : alert.alertType == 'ACHIEVEMENT' ? 'success' : ''}">
                                            <span class="alert-icon">
                                                ${alert.alertType == 'DAILY_LIMIT_EXCEEDED' ? '⚠️' : alert.alertType == 'ACHIEVEMENT' ? '🏆' : '🔔'}
                                            </span>
                                            <div class="alert-content">
                                                <div class="alert-message">${alert.message}</div>
                                                <div class="alert-time">
                                                    <fmt:formatDate value="${alert.createdAt}" pattern="MMM dd, HH:mm"/>
                                                </div>
                                            </div>
                                        </li>
                                    </c:forEach>
                                </ul>
                                <div style="text-align: center; margin-top: 16px;">
                                    <a href="alerts" class="btn btn-secondary">View All Alerts</a>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>

            <!-- Quick Actions -->
            <div class="quick-actions">
                <a href="usage" class="action-btn blue">
                    <span class="action-icon">📝</span>
                    <span>Record Daily Usage</span>
                </a>
                <a href="waste" class="action-btn green">
                    <span class="action-icon">🚛</span>
                    <span>Schedule Waste Pickup</span>
                </a>
                <a href="reports" class="action-btn coral">
                    <span class="action-icon">📊</span>
                    <span>View Full Reports</span>
                </a>
                <a href="suggestions" class="action-btn blue">
                    <span class="action-icon">💡</span>
                    <span>Get Reduction Tips</span>
                </a>
            </div>
        </div>
    </main>

    <!-- Footer with Wave -->
    <footer class="dashboard-footer">
        <div class="wave-svg">
            <svg viewBox="0 0 1200 120" preserveAspectRatio="none">
                <path d="M0,0V46.29c47.79,22.2,103.59,32.17,158,28,70.36-5.37,136.33-33.31,206.8-37.5C438.64,32.43,512.34,53.67,583,72.05c69.27,18,138.3,24.88,209.4,13.08,36.15-6,69.85-17.84,104.45-29.34C989.49,25,1113-14.29,1200,52.47V0Z" opacity=".15" fill="#1abc9c"></path>
                <path d="M0,0V15.81C13,36.92,27.64,56.86,47.69,72.05,99.41,111.27,165,111,224.58,91.58c31.15-10.15,60.09-26.07,89.67-39.8,40.92-19,84.73-46,130.83-49.67,36.26-2.85,70.9,9.42,98.6,31.56,31.77,25.39,62.32,62,103.63,73,40.44,10.79,81.35-6.69,119.13-24.28s75.16-39,116.92-43.05c59.73-5.85,113.28,22.88,168.9,38.84,30.2,8.66,59,6.17,87.09-7.5,22.43-10.89,48-26.93,60.65-49.24V0Z" opacity=".2" fill="#1e3a5f"></path>
            </svg>
        </div>
        <div class="footer-text">
            🌍 Together we can reduce plastic waste, one item at a time 🌱
        </div>
    </footer>

    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script>
        // Animated Counters
        function animateCounter(id, target, duration = 1500) {
            const el = document.getElementById(id);
            if (!el) return;
            const start = 0;
            const startTime = performance.now();
            function update(currentTime) {
                const elapsed = currentTime - startTime;
                const progress = Math.min(elapsed / duration, 1);
                const easeOut = 1 - Math.pow(1 - progress, 3);
                el.textContent = Math.floor(start + (target - start) * easeOut);
                if (progress < 1) requestAnimationFrame(update);
            }
            requestAnimationFrame(update);
        }

        // Animate numbers on load
        document.addEventListener('DOMContentLoaded', function() {
            animateCounter('dailyCounter', ${dailyTotal});
            animateCounter('weeklyCounter', ${weeklyTotal});
            animateCounter('monthlyCounter', ${monthlyTotal});

            // Animate circular progress
            const circle = document.getElementById('dailyCircle');
            if (circle) {
                const percent = parseFloat(circle.getAttribute('data-percent') || '0');
                const circumference = 2 * Math.PI * 52;
                const offset = circumference - (circumference * percent / 100);
                setTimeout(() => {
                    circle.style.strokeDashoffset = offset;
                }, 300);
            }
        });

        // Chart Data
        const chartData = [
            <c:forEach var="point" items="${chartData}" varStatus="status">
            {
                label: '${point.label}',
                totalItems: ${point.totalItems},
                bottles: ${point.bottles},
                bags: ${point.bags},
                covers: ${point.covers},
                other: ${point.other}
            }${!status.last ? ',' : ''}
            </c:forEach>
        ];

        // Area Chart - 7 Day Trend
        const ctx = document.getElementById('usageChart').getContext('2d');
        const gradientTotal = ctx.createLinearGradient(0, 0, 0, 300);
        gradientTotal.addColorStop(0, 'rgba(26, 188, 156, 0.25)');
        gradientTotal.addColorStop(1, 'rgba(26, 188, 156, 0.02)');

        new Chart(ctx, {
            type: 'line',
            data: {
                labels: chartData.map(d => d.label),
                datasets: [
                    {
                        label: 'Total Items',
                        data: chartData.map(d => d.totalItems),
                        borderColor: '#1abc9c',
                        backgroundColor: gradientTotal,
                        fill: true,
                        tension: 0.4,
                        pointBackgroundColor: '#1abc9c',
                        pointBorderColor: '#fff',
                        pointBorderWidth: 2,
                        pointRadius: 5,
                        pointHoverRadius: 7
                    },
                    {
                        label: 'Bottles',
                        data: chartData.map(d => d.bottles),
                        borderColor: '#1e3a5f',
                        backgroundColor: 'transparent',
                        fill: false,
                        tension: 0.4,
                        borderWidth: 2,
                        pointRadius: 3
                    },
                    {
                        label: 'Bags',
                        data: chartData.map(d => d.bags),
                        borderColor: '#2ecc71',
                        backgroundColor: 'transparent',
                        fill: false,
                        tension: 0.4,
                        borderWidth: 2,
                        pointRadius: 3
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        position: 'top',
                        labels: {
                            usePointStyle: true,
                            padding: 16,
                            font: { size: 12, family: 'Segoe UI' }
                        }
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        grid: { color: 'rgba(0,0,0,0.04)' },
                        ticks: { font: { family: 'Segoe UI' } }
                    },
                    x: {
                        grid: { display: false },
                        ticks: { font: { family: 'Segoe UI' } }
                    }
                },
                interaction: {
                    intersect: false,
                    mode: 'index'
                }
            }
        });

        // Doughnut Chart - Category Breakdown
        const catCtx = document.getElementById('categoryChart').getContext('2d');
        new Chart(catCtx, {
            type: 'doughnut',
            data: {
                labels: ['Bottles', 'Bags', 'Covers', 'Other'],
                datasets: [{
                    data: [
                        ${monthlyBottles},
                        ${monthlyBags},
                        ${monthlyCovers},
                        ${monthlyOther}
                    ],
                    backgroundColor: ['#1abc9c', '#2ecc71', '#f39c12', '#e74c3c'],
                    borderColor: '#fff',
                    borderWidth: 3,
                    hoverOffset: 8
                }]
            },
            options: {
                responsive: true,
                cutout: '65%',
                plugins: {
                    legend: {
                        position: 'bottom',
                        labels: {
                            usePointStyle: true,
                            padding: 16,
                            font: { size: 12, family: 'Segoe UI' }
                        }
                    }
                }
            }
        });
    </script>
</body>
</html>

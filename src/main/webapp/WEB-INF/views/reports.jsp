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
    <title>Usage Report - EcoTrace</title>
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

        table {
            width: 100%;
            border-collapse: collapse;
        }

        th {
            text-align: left;
            padding: 12px 16px;
            color: var(--text-muted);
            font-size: 12px;
            font-weight: 600;
            border-bottom: 1px solid var(--border-color);
            background: rgba(255, 255, 255, 0.05);
        }

        td {
            padding: 16px;
            font-size: 14px;
            font-weight: 500;
            border-bottom: 1px solid var(--border-color);
        }

        .status-badge {
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            display: inline-block;
        }

        .status-badge.pending { background: rgba(245, 158, 11, 0.15); color: #fcd34d; }
        .status-badge.evaluated { background: var(--success-light); color: var(--success-text); }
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
            <a href="usage" class="nav-item">
                <span>🍶</span> Record Usage
            </a>
            <a href="reports" class="nav-item active">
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
                    ${sessionScope.user.fullName.substring(0,1)}
                </div>
                <span style="font-size: 14px; font-weight: 500;">${sessionScope.user.fullName} ▾</span>
            </div>
        </header>

        <div class="page-container">
            <!-- Header -->
            <div class="page-header">
                <div class="page-title">
                    <h1>Usage Report 📊</h1>
                    <p>Review your historical plastic usage and admin evaluations.</p>
                </div>
            </div>

            <div class="card">
                <h3 class="card-title">📈 Usage Analytics</h3>
                <div id="chartsContainer" style="display: grid; grid-template-columns: 2fr 1fr; gap: 24px;">
                    <div style="height: 300px; position: relative; width: 100%;">
                        <canvas id="usageChart"></canvas>
                    </div>
                    <div style="height: 300px; position: relative; width: 100%;">
                        <canvas id="compositionChart"></canvas>
                    </div>
                </div>
                <div id="noDataMsg" style="display: none; color: var(--text-muted); text-align: center; padding: 40px;">
                    Not enough data to generate charts.
                </div>
            </div>
            
            <div class="card">
                <h3 class="card-title">My Usage History</h3>
                <table>
                    <thead>
                        <tr>
                            <th>Date</th>
                            <th>Total Items</th>
                            <th>Details</th>
                            <th>Calculated Weight (g)</th>
                            <th>Eco Score</th>
                            <th>Usage Status</th>
                            <th>Admin Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="usage" items="${usages}">
                            <tr>
                                <td><fmt:formatDate value="${usage.usageDate}" pattern="dd/MM/yyyy" /></td>
                                <td><strong>${usage.totalItems} Items</strong></td>
                                <td style="font-size: 13px; color: var(--text-muted);">
                                    <c:if test="${usage.plasticBottles > 0}">Bottles: ${usage.plasticBottles}<br></c:if>
                                    <c:if test="${usage.plasticBags > 0}">Bags: ${usage.plasticBags}<br></c:if>
                                    <c:if test="${usage.plasticCovers > 0}">Covers: ${usage.plasticCovers}<br></c:if>
                                    <c:if test="${usage.otherPlasticItems > 0}">Other: ${usage.otherPlasticItems}</c:if>
                                </td>
                                <td>
                                    <strong>${usage.totalWeightG} g</strong>
                                </td>
                                <td>
                                    <span style="font-weight: bold; color: ${usage.ecoScore >= 80 ? 'var(--success-text)' : (usage.ecoScore >= 50 ? '#f59e0b' : '#ef4444')};">
                                        ${usage.ecoScore} / 100
                                    </span>
                                </td>
                                <td>
                                    <span class="status-badge" style="background: ${usage.usageStatus == 'HIGH' ? '#fef2f2' : (usage.usageStatus == 'MODERATE' ? '#fffbeb' : '#f0fdf4')}; color: ${usage.usageStatus == 'HIGH' ? '#991b1b' : (usage.usageStatus == 'MODERATE' ? '#92400e' : '#166534')};">
                                        ${usage.usageStatus}
                                    </span>
                                </td>
                                <td>
                                    <span class="status-badge ${usage.status == 'PENDING' ? 'pending' : 'evaluated'}">
                                        ${usage.status}
                                    </span>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty usages}">
                            <tr>
                                <td colspan="5" style="text-align: center; padding: 40px; color: var(--text-muted);">
                                    You have no usage records yet. Head over to <strong>Record Usage</strong> to log your first items!
                                </td>
                            </tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </main>

    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script>
        const ctx = document.getElementById('usageChart').getContext('2d');
        const compCtx = document.getElementById('compositionChart').getContext('2d');
        
        const labels = [];
        const data = [];
        
        let totalBottles = 0;
        let totalBags = 0;
        let totalCovers = 0;
        let totalOther = 0;
        
        <c:forEach var="usage" items="${usages}">
            labels.unshift('<fmt:formatDate value="${usage.usageDate}" pattern="MMM dd" />');
            data.unshift(${usage.totalItems});
            totalBottles += ${usage.plasticBottles};
            totalBags += ${usage.plasticBags};
            totalCovers += ${usage.plasticCovers};
            totalOther += ${usage.otherPlasticItems};
        </c:forEach>
        
        if (labels.length === 0) {
            document.getElementById('chartsContainer').style.display = 'none';
            document.getElementById('noDataMsg').style.display = 'block';
        } else {
            // Vibrant colors for the bar chart
            const bgColors = [
                'rgba(239, 68, 68, 0.8)',   // Red
                'rgba(245, 158, 11, 0.8)',  // Orange
                'rgba(16, 185, 129, 0.8)',  // Green
                'rgba(59, 130, 246, 0.8)',  // Blue
                'rgba(139, 92, 246, 0.8)',  // Purple
                'rgba(236, 72, 153, 0.8)',  // Pink
                'rgba(14, 165, 233, 0.8)'   // Sky
            ];
            const borderColors = bgColors.map(color => color.replace('0.8', '1'));
            
            const pointBgColors = data.map((_, i) => bgColors[i % bgColors.length]);
            const pointBorderColors = data.map((_, i) => borderColors[i % borderColors.length]);

            // Bar Chart (Usage Over Time)
            new Chart(ctx, {
                type: 'bar',
                data: {
                    labels: labels,
                    datasets: [{
                        label: 'Total Plastic Items Used',
                        data: data,
                        backgroundColor: pointBgColors,
                        borderColor: pointBorderColors,
                        borderWidth: 1,
                        borderRadius: 6
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: {
                            beginAtZero: true,
                            grid: {
                                color: 'rgba(255, 255, 255, 0.1)'
                            },
                            ticks: {
                                color: '#94a3b8'
                            }
                        },
                        x: {
                            grid: {
                                display: false
                            },
                            ticks: {
                                color: '#94a3b8'
                            }
                        }
                    },
                    plugins: {
                        legend: {
                            labels: {
                                color: '#f8fafc'
                            }
                        }
                    }
                }
            });

            // Doughnut Chart (Overall Composition)
            new Chart(compCtx, {
                type: 'doughnut',
                data: {
                    labels: ['Bottles', 'Bags', 'Covers', 'Other'],
                    datasets: [{
                        data: [totalBottles, totalBags, totalCovers, totalOther],
                        backgroundColor: [
                            'rgba(59, 130, 246, 0.8)', // Blue
                            'rgba(16, 185, 129, 0.8)', // Green
                            'rgba(245, 158, 11, 0.8)', // Orange
                            'rgba(139, 92, 246, 0.8)'  // Purple
                        ],
                        borderColor: 'rgba(15, 23, 42, 1)',
                        borderWidth: 2,
                        hoverOffset: 4
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            position: 'bottom',
                            labels: {
                                color: '#f8fafc',
                                padding: 20
                            }
                        },
                        title: {
                            display: true,
                            text: 'Overall Plastic Composition',
                            color: '#94a3b8',
                            font: {
                                size: 14
                            }
                        }
                    }
                }
            });
        }
    </script>
</body>
</html>

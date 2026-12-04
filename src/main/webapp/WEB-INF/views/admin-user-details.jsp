<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>User Details - EcoTrace Admin</title>
    <style>
        :root {
            --primary: #10b981;
            --sidebar-bg: rgba(2, 44, 34, 0.95);
            --main-bg: #f8fafc;
            --text-dark: #1e293b;
            --text-muted: #64748b;
            --card-bg: #ffffff;
            --border: #e2e8f0;
            --danger: #ef4444;
            --warning: #f59e0b;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Inter', sans-serif; background: var(--main-bg); color: var(--text-dark); }
        .app-container { display: flex; min-height: 100vh; }
        .sidebar { width: 260px; background: var(--sidebar-bg); border-right: 1px solid rgba(255, 255, 255, 0.08); display: flex; flex-direction: column; position: fixed; height: 100vh; z-index: 100; }
        .sidebar-header { padding: 20px; border-bottom: 1px solid rgba(255, 255, 255, 0.08); }
        .logo { display: flex; align-items: center; gap: 12px; }
        .logo-icon { width: 40px; height: 40px; background: linear-gradient(135deg, var(--primary), #22c55e); border-radius: 10px; display: flex; align-items: center; justify-content: center; color: white; font-size: 20px; }
        .logo-text { font-weight: 700; font-size: 16px; color: #f8fafc; }
        .sidebar-nav { padding: 16px 12px; }
        .nav-item { display: flex; align-items: center; gap: 12px; padding: 12px 16px; border-radius: 10px; color: #94a3b8; text-decoration: none; font-size: 14px; margin-bottom: 4px; }
        .nav-item.active { background: var(--primary); color: white; }
        .main-content { flex: 1; margin-left: 260px; padding: 0; display: flex; flex-direction: column; }
        .top-navbar { height: 60px; background: #ffffff; border-bottom: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; padding: 0 24px; }
        .page-content { padding: 24px 32px; display: grid; grid-template-columns: 1.5fr 1fr; gap: 24px; }
        .header-section { grid-column: 1 / -1; }
        .header-section h1 { font-size: 22px; font-weight: 700; color: #022c22; }
        .back-link { font-size: 13px; color: var(--primary); text-decoration: none; margin-bottom: 10px; display: inline-block; font-weight: 600; }
        .card { background: var(--card-bg); border-radius: 16px; padding: 24px; border: 1px solid var(--border); box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
        .card-title { font-size: 16px; font-weight: 600; color: #022c22; margin-bottom: 16px; border-bottom: 1px solid var(--border); padding-bottom: 12px; }
        table { width: 100%; border-collapse: collapse; }
        th, td { padding: 12px 8px; text-align: left; font-size: 13px; border-bottom: 1px solid #f1f5f9; }
        th { color: var(--text-muted); font-weight: 500; }
        .btn { padding: 10px 16px; border-radius: 6px; font-size: 13px; font-weight: 600; cursor: pointer; border: none; color: white; width: 100%; margin-bottom: 12px; }
        .btn-sm { padding: 6px 12px; font-size: 12px; }
        .btn-success { background: var(--primary); }
        .btn-danger { background: var(--danger); }
        .btn-warning { background: var(--warning); }
        .btn-info { background: #3b82f6; }
        .alert-box { padding: 16px; background: #fef2f2; border: 1px solid #fecaca; color: #991b1b; border-radius: 8px; margin-bottom: 20px; font-weight: 600; font-size: 14px; }
        .form-group { margin-bottom: 16px; }
        select, input[type="number"], textarea { width: 100%; padding: 10px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 14px; }
        .badge { padding: 4px 8px; border-radius: 4px; font-size: 11px; font-weight: bold; }
        .badge-warning { background: #fef3c7; color: #92400e; }
        .badge-success { background: #dcfce7; color: #166534; }
    </style>
</head>
<body>
    <div class="app-container">
        <!-- Sidebar -->
        <aside class="sidebar">
            <div class="sidebar-header">
                <div class="logo">
                    <div class="logo-icon">♻️</div>
                    <div><div class="logo-text">EcoTrace Admin</div></div>
                </div>
            </div>
            <nav class="sidebar-nav">
                <a href="admin-dashboard" class="nav-item"><span class="nav-icon">📊</span><span>Dashboard</span></a>
                <a href="admin-users" class="nav-item active"><span class="nav-icon">👥</span><span>Users Management</span></a>
                <a href="admin-plastic-items" class="nav-item"><span class="nav-icon">🧴</span><span>Plastic Items</span></a>
                <a href="logout" class="nav-item"><span class="nav-icon">🚪</span><span>Logout</span></a>
            </nav>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <header class="top-navbar">
                <div style="font-size: 18px; font-weight: 600;">User Details: ${userDetails.fullName}</div>
            </header>

            <div class="page-content">
                <div class="header-section">
                    <a href="admin-dashboard" class="back-link">← Back to Users List</a>
                    <h1>${userDetails.fullName} (${userDetails.username})</h1>
                    <p>Email: ${userDetails.email} | Daily Limit: ${userDetails.dailyLimit} Items</p>
                </div>

                <div class="card" style="grid-column: 1 / -1;">
                    <h2 class="card-title">Detailed Usage Records</h2>
                    <c:if test="${not empty successMessage}">
                        <div style="padding: 10px; background: #dcfce7; color: #166534; margin-bottom: 16px; border-radius: 6px;">${successMessage}</div>
                        <% session.removeAttribute("successMessage"); %>
                    </c:if>
                    <c:if test="${not empty errorMessage}">
                        <div style="padding: 10px; background: #fee2e2; color: #b91c1c; margin-bottom: 16px; border-radius: 6px;">${errorMessage}</div>
                        <% session.removeAttribute("errorMessage"); %>
                    </c:if>

                    <table>
                        <thead>
                            <tr>
                                <th>Date</th>
                                <th>Detailed Breakdown</th>
                                <th>Total Usage</th>
                                <th>Eco Score</th>
                                <th>Usage Status</th>
                                <th>Admin Status</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="usage" items="${rawUsages}">
                                <tr>
                                    <td><fmt:formatDate value="${usage.usageDate}" pattern="dd/MM/yyyy" /></td>
                                    <td style="font-size: 13px; color: var(--text-dark); line-height: 1.5;">
                                        <c:forEach var="detail" items="${usage.detailedItems}">
                                            <div style="margin-bottom: 4px;">
                                                <strong>${detail.itemName}:</strong> ${detail.quantity} × <fmt:formatNumber value="${detail.weightCalculated / detail.quantity}" maxFractionDigits="1"/>g = <span style="font-weight: 700; color: var(--primary);">${detail.weightCalculated}g</span>
                                            </div>
                                        </c:forEach>
                                    </td>
                                    <td style="font-weight: 600;">
                                        <div style="font-size: 14px;">${usage.totalItems} Items</div>
                                        <div style="font-size: 14px; color: var(--danger); margin-top: 4px;">${usage.totalWeightG} g</div>
                                    </td>
                                    <td>
                                        <span style="font-weight: bold; color: ${usage.ecoScore >= 80 ? 'var(--success)' : (usage.ecoScore >= 50 ? 'var(--warning)' : 'var(--danger)')};">
                                            ${usage.ecoScore} / 100
                                        </span>
                                    </td>
                                    <td>
                                        <span class="badge" style="background: ${usage.usageStatus == 'HIGH' ? '#fef2f2' : (usage.usageStatus == 'MODERATE' ? '#fffbeb' : '#f0fdf4')}; color: ${usage.usageStatus == 'HIGH' ? '#991b1b' : (usage.usageStatus == 'MODERATE' ? '#92400e' : '#166534')}; padding: 6px 12px; font-size: 12px;">
                                            ${usage.usageStatus}
                                        </span>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${usage.status == 'PENDING'}">
                                                <form action="admin-user-details" method="post" style="display:inline; margin: 0;">
                                                    <input type="hidden" name="action" value="updateWeight">
                                                    <input type="hidden" name="userId" value="${userDetails.userId}">
                                                    <input type="hidden" name="usageId" value="${usage.usageId}">
                                                    <input type="hidden" name="status" value="EVALUATED">
                                                    <button type="submit" class="badge" style="background: #fef2f2; color: #ef4444; padding: 6px 12px; font-size: 12px; border: 1px solid #fca5a5; cursor: pointer; transition: all 0.2s;" onmouseover="this.style.background='#fee2e2'" onmouseout="this.style.background='#fef2f2'">
                                                        PENDING
                                                    </button>
                                                </form>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge" style="background: #f0fdf4; color: #22c55e; padding: 6px 12px; font-size: 12px; border: 1px solid #86efac;">
                                                    EVALUATED
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty rawUsages}">
                                <tr><td colspan="6" style="text-align:center; color: var(--text-muted);">No usage records found</td></tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>

                <!-- Admin Action Forms -->
                <div class="card" style="grid-column: 1 / -1; max-width: 600px;">
                    <h2 class="card-title">Admin Alerts & Warnings</h2>
                    
                    <c:if test="${limitExceeded}">
                        <div class="alert-box">
                            ⚠️ This user has recorded <strong>${todayTotal} Items</strong> today (Daily Limit: ${userDetails.dailyLimit} Items).
                        </div>
                    </c:if>

                    <form action="admin-user-details" method="post" style="margin-bottom: 24px;">
                        <input type="hidden" name="action" value="sendAlert">
                        <input type="hidden" name="userId" value="${userDetails.userId}">
                        <button type="submit" name="message" value="You have exceeded your daily plastic usage limit. Please reduce your usage immediately." class="btn btn-danger">🚨 Send "Limit Exceeded" Warning</button>
                    </form>

                    <form action="admin-user-details" method="post" style="margin-bottom: 24px; padding-bottom: 20px;">
                        <h3 style="font-size: 14px; margin-bottom: 12px; color: #475569;">Send Custom Message / Warning</h3>
                        <input type="hidden" name="action" value="sendAlert">
                        <input type="hidden" name="userId" value="${userDetails.userId}">
                        <div class="form-group">
                            <textarea name="message" rows="3" required style="width: 100%; padding: 10px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 14px; font-family: inherit; resize: vertical;" placeholder="Type your custom warning or message here..."></textarea>
                        </div>
                        <button type="submit" class="btn btn-warning" style="background: #8b5cf6;">✉️ Send Custom Message</button>
                    </form>
                </div>
            </div>
        </main>
    </div>
</body>
</html>

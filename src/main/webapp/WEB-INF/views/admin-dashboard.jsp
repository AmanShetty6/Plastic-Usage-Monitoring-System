<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - EcoTrace</title>
    <style>
        :root {
            --primary: #10b981;
            --primary-light: rgba(16, 185, 129, 0.15);
            --sidebar-bg: rgba(2, 44, 34, 0.95);
            --main-bg: #f8fafc;
            --text-dark: #1e293b;
            --text-muted: #64748b;
            --card-bg: #ffffff;
            --border: #e2e8f0;
            --success: #10b981;
            --warning: #f59e0b;
            --danger: #ef4444;
        }

        * { margin: 0; padding: 0; box-sizing: border-box; }

        body { font-family: 'Inter', system-ui, -apple-system, sans-serif; background: var(--main-bg); color: var(--text-dark); }
        .app-container { display: flex; min-height: 100vh; }

        /* Sidebar */
        .sidebar { width: 260px; background: var(--sidebar-bg); border-right: 1px solid rgba(255, 255, 255, 0.08); display: flex; flex-direction: column; position: fixed; height: 100vh; z-index: 100; }
        .sidebar-header { padding: 20px; border-bottom: 1px solid rgba(255, 255, 255, 0.08); }
        .logo { display: flex; align-items: center; gap: 12px; }
        .logo-icon { width: 40px; height: 40px; background: linear-gradient(135deg, var(--primary), #22c55e); border-radius: 10px; display: flex; align-items: center; justify-content: center; color: white; font-size: 20px; }
        .logo-text { font-weight: 700; font-size: 16px; color: #f8fafc; }
        .logo-subtext { font-size: 11px; color: #94a3b8; }
        .sidebar-nav { flex: 1; padding: 16px 12px; overflow-y: auto; }
        .nav-item { display: flex; align-items: center; gap: 12px; padding: 12px 16px; border-radius: 10px; color: #94a3b8; text-decoration: none; font-size: 14px; font-weight: 500; margin-bottom: 4px; transition: all 0.2s; }
        .nav-item:hover { background: var(--primary-light); color: var(--primary); }
        .nav-item.active { background: var(--primary); color: white; }
        .nav-icon { font-size: 18px; width: 24px; text-align: center; }

        /* Main Content */
        .main-content { flex: 1; margin-left: 260px; padding: 0; display: flex; flex-direction: column; }
        .top-navbar { height: 60px; background: #ffffff; border-bottom: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; padding: 0 24px; position: sticky; top: 0; z-index: 90; }
        .page-content { padding: 24px 32px; display: flex; flex-direction: column; gap: 24px; }
        .header-section h1 { font-size: 22px; font-weight: 700; color: #022c22; margin-bottom: 4px; }
        .header-section p { color: var(--text-muted); font-size: 14px; }

        /* Cards and Tables */
        .card { background: var(--card-bg); border-radius: 16px; padding: 24px; border: 1px solid var(--border); box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
        .card-title { font-size: 16px; font-weight: 600; color: #022c22; margin-bottom: 16px; display: flex; justify-content: space-between; align-items: center; }
        
        table { width: 100%; border-collapse: collapse; }
        th, td { padding: 14px 12px; text-align: left; font-size: 14px; border-bottom: 1px solid #f1f5f9; }
        th { color: var(--text-muted); font-weight: 600; font-size: 13px; text-transform: uppercase; }
        td { color: var(--text-dark); font-weight: 500; }
        tr:hover { background: #f8fafc; cursor: pointer; }
        
        .badge { padding: 4px 10px; border-radius: 12px; font-size: 11px; font-weight: 600; display: inline-block; }
        .badge-success { background: #dcfce7; color: #166534; }
        .badge-danger { background: #fef2f2; color: #991b1b; }
        
        .btn { padding: 8px 16px; border-radius: 6px; font-size: 13px; font-weight: 600; cursor: pointer; text-decoration: none; border: none; }
        .btn-primary { background: var(--primary); color: white; }
        .btn-primary:hover { background: #059669; }
        .btn-outline { background: white; border: 1px solid #cbd5e1; color: #475569; }

        .dashboard-grid { display: grid; grid-template-columns: 1fr; gap: 24px; }

        .user-row:hover { background: #f1f5f9; cursor: pointer; }
    </style>
</head>
<body>
    <div class="app-container">
        <!-- Sidebar -->
        <aside class="sidebar">
            <div class="sidebar-header">
                <div class="logo">
                    <div class="logo-icon">♻️</div>
                    <div><div class="logo-text">EcoTrace Admin</div><div class="logo-subtext">Admin Dashboard</div></div>
                </div>
            </div>
            <nav class="sidebar-nav">
                <a href="admin-dashboard" class="nav-item active"><span class="nav-icon">📊</span><span>Dashboard</span></a>
                <a href="admin-users" class="nav-item"><span class="nav-icon">👥</span><span>Users Management</span></a>
                <a href="admin-plastic-items" class="nav-item"><span class="nav-icon">🧴</span><span>Plastic Items</span></a>
                <a href="logout" class="nav-item"><span class="nav-icon">🚪</span><span>Logout</span></a>
            </nav>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <header class="top-navbar">
                <div style="font-size: 20px; font-weight: 600;">Admin Management</div>
            </header>

            <div class="page-content">
                <div class="header-section">
                    <h1>Registered Users</h1>
                    <p>Total logged in users: ${users.size()}</p>
                </div>

                <div class="dashboard-grid" style="grid-template-columns: repeat(4, 1fr); margin-bottom: 24px;">
                    <div class="card" style="text-align: center; padding: 20px 10px;">
                        <h3 style="font-size: 13px; color: var(--text-muted); margin-bottom: 8px; text-transform: uppercase; font-weight: 700;">Total Users</h3>
                        <div style="font-size: 28px; font-weight: 700; color: #022c22;">👥 ${users.size()}</div>
                    </div>
                    <div class="card" style="text-align: center; padding: 20px 10px;">
                        <h3 style="font-size: 13px; color: var(--text-muted); margin-bottom: 8px; text-transform: uppercase; font-weight: 700;">Today's Records</h3>
                        <div style="font-size: 28px; font-weight: 700; color: var(--primary);">📝 ${todaysRecords != null ? todaysRecords : '0'}</div>
                    </div>
                    <div class="card" style="text-align: center; padding: 20px 10px;">
                        <h3 style="font-size: 13px; color: var(--text-muted); margin-bottom: 8px; text-transform: uppercase; font-weight: 700;">High Usage Users</h3>
                        <div style="font-size: 28px; font-weight: 700; color: var(--danger);">🚨 ${highUsageUsersCount != null ? highUsageUsersCount : '0'}</div>
                    </div>
                    <div class="card" style="text-align: center; padding: 20px 10px;">
                        <h3 style="font-size: 13px; color: var(--text-muted); margin-bottom: 8px; text-transform: uppercase; font-weight: 700;">Total Alerts</h3>
                        <div style="font-size: 28px; font-weight: 700; color: var(--warning);">🔔 ${totalAlerts != null ? totalAlerts : '0'}</div>
                    </div>
                </div>

                <!-- Recent Usage Records -->
                <div class="card" style="margin-bottom: 24px;">
                    <h2 class="card-title">Recent Usage Records</h2>
                    <table>
                        <thead>
                            <tr>
                                <th>User</th>
                                <th>Total Items</th>
                                <th>Total Weight</th>
                                <th>Eco Score</th>
                                <th>Status</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="record" items="${recentUsageRecords}">
                                <tr>
                                    <td style="font-weight: 600;">${record.full_name}</td>
                                    <td>${record.total_items}</td>
                                    <td style="font-weight: 600;">${record.total_weight_g} g</td>
                                    <td>
                                        <span style="font-weight: bold; color: ${record.eco_score >= 80 ? 'var(--success)' : (record.eco_score >= 50 ? 'var(--warning)' : 'var(--danger)')};">
                                            ${record.eco_score}/100
                                        </span>
                                    </td>
                                    <td>
                                        <span class="badge" style="background: ${record.usage_status == 'HIGH' ? '#fef2f2' : (record.usage_status == 'MODERATE' ? '#fffbeb' : '#f0fdf4')}; color: ${record.usage_status == 'HIGH' ? '#991b1b' : (record.usage_status == 'MODERATE' ? '#92400e' : '#166534')}; padding: 6px 12px; font-size: 12px;">
                                            ${record.usage_status}
                                        </span>
                                    </td>
                                    <td><button class="btn btn-outline" onclick="window.location.href='admin-user-details?userId=${record.user_id}'">View</button></td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty recentUsageRecords}">
                                <tr><td colspan="6" style="text-align:center; color: var(--text-muted);">No recent records found.</td></tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>

                <div class="dashboard-grid" style="grid-template-columns: repeat(3, 1fr); margin-bottom: 24px; gap: 24px;">
                
                <!-- Top High Usage Users -->
                <div class="card">
                    <h2 class="card-title">Top 5 High Usage Users</h2>
                    <table>
                        <thead>
                            <tr>
                                <th>Name</th>
                                <th>Total Weight (High Usage)</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="u" items="${topHighUsageUsers}">
                                <tr>
                                    <td>${u.full_name}</td>
                                    <td style="color: var(--danger); font-weight: 600;">${u.total_weight} g</td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty topHighUsageUsers}">
                                <tr><td colspan="2" style="text-align:center; color: var(--text-muted);">No high usage recorded.</td></tr>
                            </c:if>
                        </tbody>
                    </table>
                    </table>
                </div>

                <!-- Most Used Plastic Item -->
                <div class="card">
                    <h2 class="card-title">Most Used Plastic Item</h2>
                    <div style="display: flex; flex-direction: column; align-items: center; justify-content: center; height: 100%;">
                        <div style="font-size: 64px; margin-bottom: 16px;">🏆</div>
                        <div style="font-size: 24px; font-weight: 700; color: var(--text-dark);">${mostUsedItem != null ? mostUsedItem : 'N/A'}</div>
                        <div style="color: var(--text-muted); margin-top: 8px; font-size: 14px;">Highest cumulative usage</div>
                    </div>
                </div>

                <!-- Admin Action -->
                <div class="card">
                    <h2 class="card-title">Admin Action</h2>
                    <form action="admin-action" method="post" style="display: flex; flex-direction: column; gap: 16px; margin-top: 16px;">
                        <input type="hidden" name="action" value="sendAwareness">
                        <div class="form-group">
                            <label style="font-size: 13px; font-weight: 600; color: var(--text-muted); margin-bottom: 8px; display: block;">Select User</label>
                            <select name="userId" class="form-control" required style="width: 100%; padding: 10px; border: 1px solid var(--border); border-radius: 6px;">
                                <option value="">-- Choose User --</option>
                                <c:forEach var="u" items="${users}">
                                    <option value="${u.userId}">${u.fullName} (${u.username})</option>
                                </c:forEach>
                            </select>
                        </div>
                        <button type="submit" class="btn btn-primary" style="width: 100%; padding: 12px; display: flex; align-items: center; justify-content: center; gap: 8px; font-size: 14px;">
                            <span>✉️</span> Send Awareness Message
                        </button>
                    </form>
                    <c:if test="${not empty sessionScope.successMessage}">
                        <div class="alert-success" style="margin-top: 16px; padding: 10px; font-size: 13px;">${sessionScope.successMessage}</div>
                        <c:remove var="successMessage" scope="session"/>
                    </c:if>
                    <c:if test="${not empty sessionScope.errorMessage}">
                        <div class="alert-error" style="margin-top: 16px; padding: 10px; font-size: 13px;">${sessionScope.errorMessage}</div>
                        <c:remove var="errorMessage" scope="session"/>
                    </c:if>
                </div>
                </div>

                <div class="dashboard-grid">


                    <!-- Unresolved Complaints -->
                    <div class="card">
                        <h2 class="card-title">Unresolved Problems</h2>
                        <table>
                            <thead>
                                <tr>
                                    <th>User</th>
                                    <th>Username</th>
                                    <th>Email</th>
                                    <th>Problem</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="comp" items="${unresolvedComplaints}">
                                    <tr>
                                        <td>${comp.full_name}</td>
                                        <td>${comp.username}</td>
                                        <td>${comp.email}</td>
                                        <td>${comp.complaint_text}</td>
                                        <td>
                                            <form action="admin-action" method="post" style="margin:0;">
                                                <input type="hidden" name="action" value="resolveComplaint">
                                                <input type="hidden" name="complaintId" value="${comp.complaint_id}">
                                                <button type="submit" class="btn btn-primary" style="padding: 4px 8px;">Resolve</button>
                                            </form>
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty unresolvedComplaints}">
                                    <tr><td colspan="5" style="text-align:center; color: var(--text-muted);">No open complaints!</td></tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </main>
    </div>
</body>
</html>

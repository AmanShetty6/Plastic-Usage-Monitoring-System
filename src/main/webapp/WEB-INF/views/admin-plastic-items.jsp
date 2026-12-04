<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Plastic Items Management - EcoTrace Admin</title>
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
        
        .badge { padding: 4px 10px; border-radius: 12px; font-size: 11px; font-weight: 600; display: inline-block; }
        .badge-success { background: #dcfce7; color: #166534; }
        .badge-danger { background: #fef2f2; color: #991b1b; }
        
        .btn { padding: 8px 16px; border-radius: 6px; font-size: 13px; font-weight: 600; cursor: pointer; text-decoration: none; border: none; display: inline-block; }
        .btn-primary { background: var(--primary); color: white; }
        .btn-primary:hover { background: #059669; }
        .btn-danger-outline { background: white; border: 1px solid var(--danger); color: var(--danger); }
        .btn-danger-outline:hover { background: #fef2f2; }

        .form-row { display: flex; gap: 16px; margin-bottom: 16px; align-items: flex-end; }
        .form-group { flex: 1; }
        .form-group label { display: block; font-size: 13px; font-weight: 600; margin-bottom: 6px; color: var(--text-dark); }
        .form-control { width: 100%; padding: 8px 12px; border: 1px solid var(--border); border-radius: 6px; font-size: 14px; }
        
        .alert-success { background: #dcfce7; color: #166534; padding: 12px 16px; border-radius: 8px; margin-bottom: 20px; font-weight: 500; font-size: 14px; }
        .alert-error { background: #fee2e2; color: #b91c1c; padding: 12px 16px; border-radius: 8px; margin-bottom: 20px; font-weight: 500; font-size: 14px; }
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
                <a href="admin-dashboard" class="nav-item"><span class="nav-icon">📊</span><span>Dashboard</span></a>
                <a href="admin-users" class="nav-item"><span class="nav-icon">👥</span><span>Users Management</span></a>
                <a href="admin-plastic-items" class="nav-item active"><span class="nav-icon">🧴</span><span>Plastic Items</span></a>
                <a href="logout" class="nav-item"><span class="nav-icon">🚪</span><span>Logout</span></a>
            </nav>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <header class="top-navbar">
                <div style="font-size: 20px; font-weight: 600;">Plastic Item Master</div>
            </header>

            <div class="page-content">
                <div class="header-section">
                    <h1>Manage Plastic Items</h1>
                    <p>Configure plastic item weights and daily limits for automatic user calculations.</p>
                </div>

                <c:if test="${not empty sessionScope.successMessage}">
                    <div class="alert-success">${sessionScope.successMessage}</div>
                    <c:remove var="successMessage" scope="session"/>
                </c:if>
                <c:if test="${not empty sessionScope.errorMessage}">
                    <div class="alert-error">${sessionScope.errorMessage}</div>
                    <c:remove var="errorMessage" scope="session"/>
                </c:if>

                <!-- Global Limit Form -->
                <div class="card" style="background: rgba(16, 185, 129, 0.05); border: 1px solid rgba(16, 185, 129, 0.2);">
                    <form action="admin-plastic-items" method="post" style="display: flex; align-items: center; justify-content: space-between;">
                        <input type="hidden" name="action" value="updateGlobalLimit">
                        <div style="display: flex; align-items: center; gap: 12px;">
                            <span style="font-size: 20px;">📄</span>
                            <label style="font-weight: 600; font-size: 15px; color: var(--text-dark);">Overall Daily Plastic Weight Limit</label>
                        </div>
                        <div style="display: flex; align-items: center; gap: 16px;">
                            <input type="number" step="0.1" name="globalLimit" class="form-control" value="${globalLimit}" required style="width: 120px; font-weight: 600;">
                            <span style="color: var(--text-muted); font-size: 14px; margin-left: -8px;">grams</span>
                            <button type="submit" class="btn btn-primary">Update</button>
                        </div>
                    </form>
                </div>

                <!-- Add New Item Form -->
                <div class="card">
                    <h2 class="card-title">➕ Add New Plastic Item</h2>
                    <form action="admin-plastic-items" method="post">
                        <input type="hidden" name="action" value="add">
                        <div class="form-row">
                            <div class="form-group">
                                <label>Item Name</label>
                                <input type="text" name="itemName" class="form-control" placeholder="e.g. Plastic Straw" required>
                            </div>
                            <div class="form-group">
                                <label>Weight Per Item (grams)</label>
                                <input type="number" step="0.1" name="weightPerItem" class="form-control" placeholder="e.g. 1.5" required>
                            </div>
                            <div class="form-group">
                                <label>Daily Quantity Limit</label>
                                <input type="number" name="dailyLimit" class="form-control" placeholder="e.g. 10" required>
                            </div>
                            <div class="form-group" style="flex: 0 0 auto;">
                                <button type="submit" class="btn btn-primary" style="height: 38px;">Save Item</button>
                            </div>
                        </div>
                    </form>
                </div>

                <!-- Existing Items List -->
                <div class="card">
                    <h2 class="card-title">Current Plastic Items</h2>
                    <table>
                        <thead>
                            <tr>
                                <th>Item Name</th>
                                <th>Weight (grams)</th>
                                <th>Daily Limit</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="item" items="${items}">
                                <tr>
                                    <form action="admin-plastic-items" method="post">
                                        <input type="hidden" name="action" value="update">
                                        <input type="hidden" name="itemId" value="${item.itemId}">
                                        
                                        <td>
                                            <input type="text" name="itemName" value="${item.itemName}" class="form-control" required>
                                        </td>
                                        <td>
                                            <input type="number" step="0.1" name="weightPerItem" value="${item.weightPerItem}" class="form-control" required style="width: 100px;">
                                        </td>
                                        <td>
                                            <input type="number" name="dailyLimit" value="${item.dailyLimit}" class="form-control" required style="width: 100px;">
                                        </td>
                                        <td>
                                            <select name="status" class="form-control" style="width: 100px;">
                                                <option value="ACTIVE" ${item.status == 'ACTIVE' ? 'selected' : ''}>Active</option>
                                                <option value="INACTIVE" ${item.status == 'INACTIVE' ? 'selected' : ''}>Inactive</option>
                                            </select>
                                        </td>
                                        <td style="display: flex; gap: 8px;">
                                            <button type="submit" class="btn btn-primary">Update</button>
                                        </td>
                                    </form>
                                    <td>
                                        <form action="admin-plastic-items" method="post" onsubmit="return confirm('Are you sure you want to delete this item?');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="itemId" value="${item.itemId}">
                                            <button type="submit" class="btn btn-danger-outline">Delete</button>
                                        </form>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty items}">
                                <tr><td colspan="6" style="text-align:center;">No plastic items configured.</td></tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </main>
    </div>
</body>
</html>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>User Management - EcoTrace Admin</title>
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
        .card-title { font-size: 16px; font-weight: 600; color: #022c22; margin-bottom: 16px; }
        
        table { width: 100%; border-collapse: collapse; }
        th, td { padding: 14px 12px; text-align: left; font-size: 14px; border-bottom: 1px solid #f1f5f9; }
        th { color: var(--text-muted); font-weight: 600; font-size: 13px; text-transform: uppercase; }
        td { color: var(--text-dark); font-weight: 500; }
        
        .badge { padding: 4px 10px; border-radius: 12px; font-size: 11px; font-weight: 600; display: inline-block; }
        .user-row { cursor: pointer; transition: background 0.2s; }
        .user-row:hover { background: #f8fafc; }
        
        .btn { padding: 8px 16px; border-radius: 6px; font-size: 13px; font-weight: 600; cursor: pointer; text-decoration: none; border: none; display: inline-block; }
        .btn-outline { background: white; border: 1px solid var(--border); color: var(--text-dark); }
        .btn-outline:hover { background: #f1f5f9; }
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
                <a href="admin-users" class="nav-item active"><span class="nav-icon">👥</span><span>Users Management</span></a>
                <a href="admin-plastic-items" class="nav-item"><span class="nav-icon">🧴</span><span>Plastic Items</span></a>
                <a href="logout" class="nav-item"><span class="nav-icon">🚪</span><span>Logout</span></a>
            </nav>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <header class="top-navbar">
                <div style="font-size: 20px; font-weight: 600;">Users Management</div>
            </header>

            <div class="page-content">
                <div class="header-section">
                    <h1>Registered Users</h1>
                    <p>Total logged in users: ${users.size()}</p>
                </div>

                <div class="card">
                    <h2 class="card-title">User Accounts</h2>
                    <table>
                        <thead>
                            <tr>
                                <th>Name</th>
                                <th>Username</th>
                                <th>Email</th>
                                <th>Total Logins</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="user" items="${users}">
                                <tr onclick="window.location.href='admin-user-details?userId=${user.userId}'" class="user-row">
                                    <td>${user.fullName}</td>
                                    <td>${user.username}</td>
                                    <td>${user.email}</td>
                                    <td><span class="badge" style="background: var(--primary-light); color: var(--primary); padding: 4px 8px; border-radius: 4px; font-weight: 600; font-size: 12px;">${user.loginCount}</span></td>
                                    <td><button class="btn btn-outline" onclick="event.stopPropagation(); window.location.href='admin-user-details?userId=${user.userId}'">View</button></td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </main>
    </div>
</body>
</html>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register - EcoTrace</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap');

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Plus Jakarta Sans', sans-serif;
            min-height: 100vh;
            background: linear-gradient(135deg, #022c22 0%, #064e3b 50%, #0f172a 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
            color: #f8fafc;
        }

        .auth-card {
            width: 100%;
            max-width: 950px;
            min-height: 600px;
            background: rgba(15, 23, 42, 0.45);
            backdrop-filter: blur(20px);
            -webkit-backdrop-filter: blur(20px);
            border: 1px solid rgba(255, 255, 255, 0.08);
            border-radius: 24px;
            overflow: hidden;
            display: flex;
            box-shadow: 0 25px 50px rgba(2, 44, 34, 0.35);
            animation: cardEntrance 0.6s cubic-bezier(0.16, 1, 0.3, 1) both;
        }

        @keyframes cardEntrance {
            from { transform: translateY(20px); opacity: 0; }
            to { transform: translateY(0); opacity: 1; }
        }

        /* Left Side: Visual Panel */
        .visual-side {
            width: 40%;
            position: relative;
            background-color: #022c22;
            overflow: hidden;
            display: flex;
            flex-direction: column;
            justify-content: flex-end;
            padding: 40px;
        }

        .side-img {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
            opacity: 0.7;
            filter: contrast(1.1) brightness(0.85);
            transition: transform 6s ease-out;
        }

        .auth-card:hover .side-img {
            transform: scale(1.05);
        }

        .side-overlay {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(180deg, rgba(2, 44, 34, 0.2) 0%, rgba(2, 44, 34, 0.9) 100%);
            pointer-events: none;
        }

        .side-text {
            position: relative;
            z-index: 10;
        }

        .side-text h3 {
            font-size: 1.5rem;
            font-weight: 800;
            margin-bottom: 8px;
            background: linear-gradient(135deg, #ffffff 40%, #34d399 100%);
            -webkit-background-clip: text;
            background-clip: text;
            color: transparent;
        }

        .side-text p {
            font-size: 0.88rem;
            color: #cbd5e1;
            line-height: 1.45;
            opacity: 0.9;
        }

        /* Right Side: Form Panel */
        .form-side {
            width: 60%;
            padding: 45px;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        .form-header {
            margin-bottom: 24px;
        }

        .form-header h2 {
            font-size: 1.8rem;
            font-weight: 800;
            margin-bottom: 6px;
            color: #ffffff;
            letter-spacing: -0.5px;
        }

        .form-header p {
            color: #94a3b8;
            font-size: 0.9rem;
        }

        .form-row {
            display: flex;
            gap: 16px;
        }

        .form-group {
            margin-bottom: 16px;
            flex: 1;
        }

        .form-group.full-width {
            flex: none;
            width: 100%;
        }

        .form-group label {
            display: block;
            margin-bottom: 6px;
            color: #cbd5e1;
            font-size: 0.85rem;
            font-weight: 600;
        }

        .form-group input {
            width: 100%;
            padding: 12px 14px;
            background: rgba(255, 255, 255, 0.03);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 12px;
            color: #ffffff;
            font-size: 0.92rem;
            font-family: inherit;
            transition: all 0.25s ease;
        }

        .form-group input:focus {
            outline: none;
            background: rgba(255, 255, 255, 0.05);
            border-color: #10b981;
            box-shadow: 0 0 0 4px rgba(16, 185, 129, 0.25);
        }

        .help-text {
            font-size: 0.75rem;
            color: #64748b;
            margin-top: 4px;
        }

        .btn {
            width: 100%;
            padding: 14px;
            background: linear-gradient(135deg, #10b981 0%, #059669 100%);
            color: white;
            border: none;
            border-radius: 12px;
            font-size: 1rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.3s cubic-bezier(0.16, 1, 0.3, 1);
            box-shadow: 0 8px 20px rgba(5, 150, 105, 0.2);
            margin-top: 10px;
        }

        .btn:hover {
            transform: translateY(-1.5px);
            box-shadow: 0 12px 25px rgba(5, 150, 105, 0.35);
            filter: brightness(1.1);
        }

        /* Alerts */
        .alert {
            padding: 14px;
            margin-bottom: 20px;
            border-radius: 12px;
            font-size: 0.9rem;
            font-weight: 600;
            line-height: 1.4;
        }

        .alert-error {
            background: rgba(239, 68, 68, 0.15);
            color: #fca5a5;
            border: 1px solid rgba(239, 68, 68, 0.25);
        }

        /* Links */
        .login-link {
            text-align: center;
            margin-top: 20px;
            font-size: 0.88rem;
            color: #94a3b8;
        }

        .login-link a {
            color: #34d399;
            text-decoration: none;
            font-weight: 700;
            transition: color 0.2s;
        }

        .login-link a:hover {
            color: #10b981;
            text-decoration: underline;
        }

        /* Responsive Design */
        @media (max-width: 768px) {
            .auth-card {
                flex-direction: column;
                min-height: auto;
            }
            .visual-side {
                width: 100%;
                height: 150px;
                padding: 24px;
            }
            .form-side {
                width: 100%;
                padding: 30px 24px;
            }
            .form-row {
                flex-direction: column;
                gap: 0;
            }
        }
    </style>
</head>
<body>
    <div class="auth-card">
        <!-- Left Visual Side -->
        <div class="visual-side">
            <div class="side-overlay"></div>
            <img src="images/sidebar_register.png" alt="Recycling bin and bottles" class="side-img">
            <div class="side-text">
                <h3>Start Your Journey</h3>
                <p>Register to monitor daily plastic items, complete green challenges, and watch your virtual tree grow.</p>
            </div>
        </div>

        <!-- Right Form Side -->
        <div class="form-side">
            <div class="form-header">
                <h2>Create Account</h2>
                <p>Sign up to join our eco-friendly community portal</p>
            </div>

            <c:if test="${not empty error}">
                <div class="alert alert-error">
                    ${error}
                </div>
            </c:if>

            <form action="register" method="post">
                <div class="form-row">
                    <div class="form-group">
                        <label for="fullName">Full Name</label>
                        <input type="text" id="fullName" name="fullName" placeholder="e.g. Jane Doe" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="username">Username</label>
                        <input type="text" id="username" name="username" placeholder="e.g. jane15" required>
                    </div>
                </div>

                <div class="form-group full-width">
                    <label for="email">Email Address</label>
                    <input type="email" id="email" name="email" placeholder="jane@example.com" required>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label for="password">Password</label>
                        <input type="password" id="password" name="password" placeholder="••••••••" required>
                        <div class="help-text">Min. 6 characters</div>
                    </div>
                    
                    <div class="form-group">
                        <label for="confirmPassword">Confirm Password</label>
                        <input type="password" id="confirmPassword" name="confirmPassword" placeholder="••••••••" required>
                    </div>
                </div>

                <div class="form-group full-width">
                    <label for="dailyLimit">Daily Plastic Target Limit</label>
                    <input type="number" id="dailyLimit" name="dailyLimit" min="1" max="100" value="10" required>
                    <div class="help-text">Limit of disposable plastic items per day (1-100)</div>
                </div>

                <button type="submit" class="btn">Register Account</button>
            </form>

            <div class="login-link">
                Already have an account? <a href="login">Login here</a>
            </div>
        </div>
    </div>
</body>
</html>

package com.plastic.servlet;

import com.plastic.dao.UserDAO;
import com.plastic.model.User;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

public class AdminLoginServlet extends HttpServlet {
    private static final Logger logger = LoggerFactory.getLogger(AdminLoginServlet.class);
    private UserDAO userDAO;
    private static final String ADMIN_PASSWORD = System.getenv("PLASTIC_ADMIN_PASSWORD");

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/admin-login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        if (username == null || password == null || username.trim().isEmpty() || password.trim().isEmpty()) {
            request.setAttribute("error", "Admin username and password are required");
            request.getRequestDispatcher("/WEB-INF/views/admin-login.jsp").forward(request, response);
            return;
        }

        String u = username.trim();
        if (!"admin".equalsIgnoreCase(u)) {
            request.setAttribute("error", "Only admin account can login here");
            request.getRequestDispatcher("/WEB-INF/views/admin-login.jsp").forward(request, response);
            return;
        }

        
        // Environment-based admin fallback (used when database authentication is unavailable)
boolean isValidAdmin = ADMIN_PASSWORD != null
        && !ADMIN_PASSWORD.isEmpty()
        && ADMIN_PASSWORD.equals(password);
        
        if (!isValidAdmin && !userDAO.authenticateUser(u, password)) {
            request.setAttribute("error", "Invalid admin username or password");
            request.getRequestDispatcher("/WEB-INF/views/admin-login.jsp").forward(request, response);
            return;
        }

        User user = userDAO.getUserByUsername(u).orElse(null);
        // Create admin user if not in DB
        if (user == null && isValidAdmin) {
            user = new User();
            user.setUsername("admin");
            user.setUserId(1);
            user.setActive(true);
            user.setDailyLimit(20);
            user.setEmail("admin@plastic.com");
            user.setFullName("Administrator");
        }
        if (user == null || !user.isActive()) {
            request.setAttribute("error", "Admin account is not active");
            request.getRequestDispatcher("/WEB-INF/views/admin-login.jsp").forward(request, response);
            return;
        }

        userDAO.updateLastLogin(user.getUserId());
        HttpSession session = request.getSession();
        session.setAttribute("user", user);
        session.setAttribute("userId", user.getUserId());
        session.setAttribute("isAdmin", true);
        session.setMaxInactiveInterval(30 * 60);

        logger.info("Admin logged in successfully");
        response.sendRedirect("admin-dashboard");
    }
}


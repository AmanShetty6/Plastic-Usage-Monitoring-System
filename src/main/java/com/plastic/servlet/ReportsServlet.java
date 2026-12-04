package com.plastic.servlet;

import com.plastic.database.PlasticUsageDAO;
import com.plastic.model.User;
import com.plastic.model.PlasticUsage;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

public class ReportsServlet extends HttpServlet {
    private PlasticUsageDAO plasticUsageDAO;

    @Override
    public void init() throws ServletException {
        plasticUsageDAO = new PlasticUsageDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login");
            return;
        }

        User user = (User) session.getAttribute("user");

        // Fetch all usages for the user
        List<PlasticUsage> usages = plasticUsageDAO.getRecentUsageByUserId(user.getUserId(), 100);
        request.setAttribute("usages", usages);

        request.getRequestDispatcher("/WEB-INF/views/reports.jsp").forward(request, response);
    }
}

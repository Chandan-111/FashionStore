package com.fashionstore.controller.auth;

import com.fashionstore.dao.UserDAO;
import com.fashionstore.daoimpl.UserDAOImpl;
import com.fashionstore.model.User;
import com.fashionstore.util.SessionUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/views/auth/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        // Trim inputs
        email = (email != null) ? email.trim() : "";
        password = (password != null) ? password.trim() : "";

        // Preserve email for UX
        request.setAttribute("email", email);

        // Basic validation
        if (email.isEmpty() || password.isEmpty()) {
            request.setAttribute("error", "Invalid email or password");
            request.getRequestDispatcher("/views/auth/login.jsp").forward(request, response);
            return;
        }

        // Fetch user and verify via DAO
        User user = userDAO.loginUser(email, password);

        if (user != null) {
            // Session Fixation Prevention
            HttpSession oldSession = request.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }

            // Create fresh session
            HttpSession newSession = request.getSession(true);
            newSession.setMaxInactiveInterval(30 * 60); // Defense in depth

            // Sanitize user object before storing
            user.setPassword(null);

            // Store in session using centralized constant
            newSession.setAttribute(SessionUtil.LOGGED_IN_USER, user);

            // Redirect based on role
            if ("ADMIN".equals(user.getRole())) {
                response.sendRedirect(request.getContextPath() + "/admin/products");
            } else {
                response.sendRedirect(request.getContextPath() + "/home");
            }
        } else {
            // Generic error message to prevent account enumeration
            request.setAttribute("error", "Invalid email or password");
            request.getRequestDispatcher("/views/auth/login.jsp").forward(request, response);
        }
    }
}

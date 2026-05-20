package com.fashionstore.controller.user;

import com.fashionstore.model.User;
import com.fashionstore.util.SessionUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/user/profile")
public class ProfileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute(SessionUtil.LOGGED_IN_USER) == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        User user = (User) session.getAttribute(SessionUtil.LOGGED_IN_USER);
        request.setAttribute("user", user);
        request.getRequestDispatcher("/views/user/profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute(SessionUtil.LOGGED_IN_USER) == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // Profile update is a future enhancement — redirect back with info
        session.setAttribute("profileInfo", "Profile editing coming soon.");
        response.sendRedirect(request.getContextPath() + "/user/profile");
    }
}

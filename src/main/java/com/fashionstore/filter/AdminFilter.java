package com.fashionstore.filter;

import com.fashionstore.model.User;
import com.fashionstore.util.SessionUtil;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebFilter(urlPatterns = {"/admin/*"})
public class AdminFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        // Prevent browser caching of admin resources
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        HttpSession session = request.getSession(false);

        if (session != null) {
            User user = (User) session.getAttribute(SessionUtil.LOGGED_IN_USER);

            // Trust only the server-side session object role
            if (user != null && "ADMIN".equals(user.getRole())) {
                chain.doFilter(request, response);
                return;
            }
        }

        // Redirect to login if unauthenticated or unauthorized
        response.sendRedirect(request.getContextPath() + "/login");
    }
}

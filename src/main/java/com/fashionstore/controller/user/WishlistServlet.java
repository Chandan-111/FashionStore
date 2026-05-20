package com.fashionstore.controller.user;

import com.fashionstore.dao.WishlistDAO;
import com.fashionstore.daoimpl.WishlistDAOImpl;
import com.fashionstore.model.User;
import com.fashionstore.util.SessionUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/wishlist")
public class WishlistServlet extends HttpServlet {
    private final WishlistDAO wishlistDAO = new WishlistDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(SessionUtil.LOGGED_IN_USER) : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        request.setAttribute("wishlistProducts", wishlistDAO.getWishlistByUserId(user.getId()));
        request.getRequestDispatcher("/views/user/wishlist.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(SessionUtil.LOGGED_IN_USER) : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");
        String productIdParam = request.getParameter("productId");
        
        if (action == null || productIdParam == null) {
            response.sendRedirect(request.getContextPath() + "/wishlist");
            return;
        }

        try {
            long productId = Long.parseLong(productIdParam);
            
            if ("add".equals(action)) {
                wishlistDAO.addToWishlist(user.getId(), productId);
                request.getSession().setAttribute("success", "Item added to your wishlist.");
            } else if ("remove".equals(action)) {
                wishlistDAO.removeFromWishlist(user.getId(), productId);
                request.getSession().setAttribute("success", "Item removed from wishlist.");
            }
            
            // Check if it's an AJAX request (from app.js)
            String contentType = request.getContentType();
            if (contentType != null && contentType.startsWith("application/x-www-form-urlencoded")) {
                response.setStatus(HttpServletResponse.SC_OK);
                response.getWriter().write("success");
                return;
            }

            // Redirect back to wherever they came from if referer exists, else go to wishlist
            String referer = request.getHeader("Referer");
            if (referer != null && !referer.contains("login") && !referer.contains("register")) {
                response.sendRedirect(referer);
            } else {
                response.sendRedirect(request.getContextPath() + "/wishlist");
            }
            
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/wishlist");
        }
    }
}

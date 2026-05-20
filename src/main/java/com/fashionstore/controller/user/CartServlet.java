package com.fashionstore.controller.user;

import com.fashionstore.dao.CartDAO;
import com.fashionstore.daoimpl.CartDAOImpl;
import com.fashionstore.model.Cart;
import com.fashionstore.model.User;
import com.fashionstore.util.SessionUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/cart")
public class CartServlet extends HttpServlet {

    private final CartDAO cartDAO = new CartDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute(SessionUtil.LOGGED_IN_USER) == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        User user = (User) session.getAttribute(SessionUtil.LOGGED_IN_USER);

        // Flash message handling
        String sessionError = (String) session.getAttribute("cartError");
        if (sessionError != null) {
            request.setAttribute("error", sessionError);
            session.removeAttribute("cartError");
        }

        List<Cart> cartItems = cartDAO.getCartByUserId(user.getId());
        
        // Calculate Grand Total in Servlet (Clean MVC Separation)
        double grandTotal = 0;
        for (Cart item : cartItems) {
            grandTotal += item.getItemTotal();
        }

        request.setAttribute("cartItems", cartItems);
        request.setAttribute("grandTotal", grandTotal);

        request.getRequestDispatcher("/views/user/cart.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute(SessionUtil.LOGGED_IN_USER) == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        User user = (User) session.getAttribute(SessionUtil.LOGGED_IN_USER);

        String action = request.getParameter("action");

        try {
            if ("add".equals(action)) {
                long variantId = Long.parseLong(request.getParameter("variantId"));
                int quantity = Integer.parseInt(request.getParameter("quantity"));
                
                if (quantity >= 1) {
                    boolean success = cartDAO.addToCart(user.getId(), variantId, quantity);
                    if (!success) {
                        session.setAttribute("cartError", "Failed to add item. Exceeds stock or variant is inactive.");
                    }
                } else {
                    session.setAttribute("cartError", "Invalid quantity requested.");
                }
            } else if ("update".equals(action)) {
                long cartId = Long.parseLong(request.getParameter("cartId"));
                int quantity = Integer.parseInt(request.getParameter("quantity"));
                
                boolean success = cartDAO.updateQuantity(cartId, user.getId(), quantity);
                if (!success && quantity > 0) { // If quantity was <= 0, it removes the item natively (UX Option B)
                    session.setAttribute("cartError", "Failed to update quantity. Ensure requested quantity does not exceed stock.");
                }
            } else if ("remove".equals(action)) {
                long cartId = Long.parseLong(request.getParameter("cartId"));
                cartDAO.removeCartItem(cartId, user.getId());
            }
        } catch (NumberFormatException e) {
            // Log natively, prevent application crashing from tampered form POST data
            session.setAttribute("cartError", "Invalid input format detected.");
        }

        // Enforce PRG Pattern post-mutation
        response.sendRedirect(request.getContextPath() + "/cart");
    }
}

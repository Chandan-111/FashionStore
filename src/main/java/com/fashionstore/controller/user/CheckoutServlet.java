package com.fashionstore.controller.user;

import com.fashionstore.dao.CartDAO;
import com.fashionstore.dao.OrderDAO;
import com.fashionstore.daoimpl.CartDAOImpl;
import com.fashionstore.daoimpl.OrderDAOImpl;
import com.fashionstore.model.Cart;
import com.fashionstore.model.User;
import com.fashionstore.util.SessionUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/checkout")
public class CheckoutServlet extends HttpServlet {

    private final CartDAO cartDAO = new CartDAOImpl();
    private final OrderDAO orderDAO = new OrderDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        User user = (User) session.getAttribute(SessionUtil.LOGGED_IN_USER);

        List<Cart> cartItems = cartDAO.getCartByUserId(user.getId());
        
        // Prevent accessing checkout with empty cart
        if (cartItems.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/cart");
            return;
        }

        double grandTotal = 0;
        for (Cart item : cartItems) {
            grandTotal += item.getItemTotal();
        }

        request.setAttribute("cartItems", cartItems);
        request.setAttribute("grandTotal", grandTotal);

        request.getRequestDispatcher("/views/user/checkout.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (User) session.getAttribute(SessionUtil.LOGGED_IN_USER);

        // Read structured address fields
        String fullName     = trim(request.getParameter("fullName"));
        String email        = trim(request.getParameter("email"));
        String phone        = trim(request.getParameter("phone"));
        String addressLine1 = trim(request.getParameter("addressLine1"));
        String addressLine2 = trim(request.getParameter("addressLine2")); // optional
        String city         = trim(request.getParameter("city"));
        String state        = trim(request.getParameter("state"));
        String postalCode   = trim(request.getParameter("postalCode"));
        String country      = trim(request.getParameter("country"));

        // Validate required fields
        if (fullName.isEmpty() || email.isEmpty() || phone.isEmpty()
                || addressLine1.isEmpty() || city.isEmpty()
                || state.isEmpty() || postalCode.isEmpty() || country.isEmpty()) {
            request.setAttribute("error", "Please fill in all required fields before placing your order.");
            doGet(request, response);
            return;
        }

        // Assemble a clean formatted address string for storage
        StringBuilder sb = new StringBuilder();
        sb.append(fullName).append("\n");
        sb.append(email).append("  |  ").append(phone).append("\n");
        sb.append(addressLine1).append("\n");
        if (!addressLine2.isEmpty()) {
            sb.append(addressLine2).append("\n");
        }
        sb.append(city).append(", ").append(state).append(" – ").append(postalCode).append("\n");
        sb.append(country);
        String shippingAddress = sb.toString();

        // ONE SINGLE METHOD CALL executing the entire Transaction Boundary safely
        boolean success = orderDAO.placeOrderTransaction(user.getId(), shippingAddress);

        if (success) {
            // Complete the PRG pattern with a reassuring confirmation endpoint
            response.sendRedirect(request.getContextPath() + "/order-confirmation");
        } else {
            // Cart change mid-checkout, stock depletion, or inactive variants gracefully fail here
            session.setAttribute("cartError", "Checkout failed. Some items may be out of stock or no longer available. Please review your cart.");
            response.sendRedirect(request.getContextPath() + "/cart");
        }
    }

    /** Null-safe trim helper. */
    private static String trim(String s) {
        return s != null ? s.trim() : "";
    }
}

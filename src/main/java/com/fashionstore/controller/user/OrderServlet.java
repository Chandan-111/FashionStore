package com.fashionstore.controller.user;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.ServletException;
import java.io.IOException;

/**
 * Redirect stub — superseded by UserOrdersServlet at /orders.
 * Kept to prevent 404 if any old link hits /user/orders directly.
 */
@WebServlet("/user/orders")
public class OrderServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/orders");
    }
}

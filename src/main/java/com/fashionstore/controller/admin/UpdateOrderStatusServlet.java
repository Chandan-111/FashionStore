package com.fashionstore.controller.admin;

import com.fashionstore.dao.OrderDAO;
import com.fashionstore.daoimpl.OrderDAOImpl;
import com.fashionstore.model.User;
import com.fashionstore.util.SessionUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/admin/update-order-status")
public class UpdateOrderStatusServlet extends HttpServlet {
    private final OrderDAO orderDAO = new OrderDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // STRICTLY POST ONLY
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "GET method is not supported.");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        User admin = (User) session.getAttribute(SessionUtil.LOGGED_IN_USER);

        String orderIdParam = request.getParameter("orderId");
        String newStatus = request.getParameter("newStatus");
        String notes = request.getParameter("notes");

        if (orderIdParam == null || newStatus == null || notes == null || notes.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/orders");
            return;
        }

        try {
            long orderId = Long.parseLong(orderIdParam);
            
            boolean success = orderDAO.updateOrderStatus(orderId, newStatus, notes.trim(), admin.getId());
            
            if (success) {
                // Successful PRG
                response.sendRedirect(request.getContextPath() + "/admin/order-details?id=" + orderId);
            } else {
                // Flash generic safe error message
                request.getSession().setAttribute("error", "Failed to update order status. Invalid transition or system error.");
                response.sendRedirect(request.getContextPath() + "/admin/order-details?id=" + orderId);
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/orders");
        }
    }
}

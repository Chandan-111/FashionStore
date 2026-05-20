package com.fashionstore.controller.user;

import com.fashionstore.dao.OrderDAO;
import com.fashionstore.daoimpl.OrderDAOImpl;
import com.fashionstore.model.Order;
import com.fashionstore.model.User;
import com.fashionstore.util.SessionUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/order-details")
public class UserOrderDetailsServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        User user = (User) session.getAttribute(SessionUtil.LOGGED_IN_USER);

        String idParam = request.getParameter("id");
        if (idParam == null || idParam.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/orders");
            return;
        }

        try {
            long orderId = Long.parseLong(idParam);
            
            // STRICT OWNERSHIP CHECK: Fetches solely if order belongs to the logged-in user
            Order order = orderDAO.getOrderByIdAndUserId(orderId, user.getId());
            
            if (order == null) {
                // Someone attempted ID guessing or cross-user URL tampering
                response.sendRedirect(request.getContextPath() + "/orders");
                return;
            }

            request.setAttribute("order", order);
            request.getRequestDispatcher("/views/user/order-details.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/orders");
        }
    }
}

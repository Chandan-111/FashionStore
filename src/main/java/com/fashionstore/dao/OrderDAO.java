package com.fashionstore.dao;

import com.fashionstore.model.Order;
import com.fashionstore.model.OrderStatusHistory;
import java.util.List;

public interface OrderDAO {
    boolean placeOrderTransaction(long userId, String shippingAddress);
    
    // User Methods
    List<Order> getOrdersByUserId(long userId);
    Order getOrderByIdAndUserId(long orderId, long userId);

    // Admin Methods
    List<Order> getAllOrders(); // Summary list
    Order getOrderById(long orderId); // Full Details
    List<OrderStatusHistory> getStatusHistoryByOrderId(long orderId);
    boolean updateOrderStatus(long orderId, String newStatus, String notes, long adminId);
}

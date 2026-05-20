package com.fashionstore.daoimpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import com.fashionstore.dao.OrderDAO;
import com.fashionstore.model.Order;
import com.fashionstore.model.OrderItem;
import com.fashionstore.model.OrderStatusHistory;
import com.fashionstore.model.User;
import com.fashionstore.util.DBConnection;
import com.fashionstore.util.OrderStatus;

public class OrderDAOImpl implements OrderDAO {

    private static class CartSnapshotDTO {
        long variantId;
        int quantity;
        double price;
        int stock;
        boolean isActive;
        String productName;
        String sizeName;
        String colorName;
    }

    @Override
    public boolean placeOrderTransaction(long userId, String shippingAddress) {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); 

            String cartSql = """
                    SELECT 
                        c.quantity, 
                        v.id AS variant_id, v.price, v.stock,
                        p.name AS product_name, p.is_active,
                        s.name AS size_name,
                        col.name AS color_name
                    FROM cart c
                    JOIN product_variants v ON c.product_variant_id = v.id
                    JOIN products p ON v.product_id = p.id
                    JOIN sizes s ON v.size_id = s.id
                    JOIN colors col ON v.color_id = col.id
                    WHERE c.user_id = ?
                    """;

            List<CartSnapshotDTO> items = new ArrayList<>();
            double totalAmount = 0;

            try (PreparedStatement psCart = conn.prepareStatement(cartSql)) {
                psCart.setLong(1, userId);
                try (ResultSet rsCart = psCart.executeQuery()) {
                    while (rsCart.next()) {
                        CartSnapshotDTO item = new CartSnapshotDTO();
                        item.variantId = rsCart.getLong("variant_id");
                        item.quantity = rsCart.getInt("quantity");
                        item.price = rsCart.getDouble("price");
                        item.stock = rsCart.getInt("stock");
                        item.isActive = rsCart.getBoolean("is_active");
                        item.productName = rsCart.getString("product_name");
                        item.sizeName = rsCart.getString("size_name");
                        item.colorName = rsCart.getString("color_name");
                        
                        items.add(item);
                        totalAmount += (item.price * item.quantity);
                    }
                }
            }

            if (items.isEmpty()) {
                conn.rollback();
                return false; 
            }

            String lockSql = "SELECT stock FROM product_variants WHERE id = ? FOR UPDATE";
            try (PreparedStatement psLock = conn.prepareStatement(lockSql)) {
                for (CartSnapshotDTO item : items) {
                    if (!item.isActive) {
                        conn.rollback();
                        return false; 
                    }

                    psLock.setLong(1, item.variantId);
                    try (ResultSet rsLock = psLock.executeQuery()) {
                        if (rsLock.next()) {
                            int currentStock = rsLock.getInt("stock");
                            if (currentStock < item.quantity) {
                                conn.rollback();
                                return false; 
                            }
                        } else {
                            conn.rollback();
                            return false; 
                        }
                    }
                }
            }

            String datePrefix = new java.text.SimpleDateFormat("yyyyMMdd").format(new java.util.Date());
            String orderNumber = "ORD-" + datePrefix + "-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();
            long orderId = -1;
            
            // Replaced PENDING with PLACED
            String orderSql = "INSERT INTO orders (order_number, user_id, total_amount, shipping_address, status) VALUES (?, ?, ?, ?, ?)";
            try (PreparedStatement psOrder = conn.prepareStatement(orderSql, Statement.RETURN_GENERATED_KEYS)) {
                psOrder.setString(1, orderNumber);
                psOrder.setLong(2, userId);
                psOrder.setDouble(3, totalAmount);
                psOrder.setString(4, shippingAddress);
                psOrder.setString(5, OrderStatus.PLACED);
                psOrder.executeUpdate();

                try (ResultSet rsKeys = psOrder.getGeneratedKeys()) {
                    if (rsKeys.next()) {
                        orderId = rsKeys.getLong(1);
                    } else {
                        conn.rollback();
                        return false; 
                    }
                }
            }

            String itemSql = "INSERT INTO order_items (order_id, product_variant_id, quantity, price_at_purchase, product_name, size_name, color_name) VALUES (?, ?, ?, ?, ?, ?, ?)";
            String stockSql = "UPDATE product_variants SET stock = stock - ? WHERE id = ?";
            
            try (
                    PreparedStatement psItem = conn.prepareStatement(itemSql);
                    PreparedStatement psStock = conn.prepareStatement(stockSql)
            ) {
                for (CartSnapshotDTO item : items) {
                    psItem.setLong(1, orderId);
                    psItem.setLong(2, item.variantId);
                    psItem.setInt(3, item.quantity);
                    psItem.setDouble(4, item.price);
                    psItem.setString(5, item.productName);
                    psItem.setString(6, item.sizeName);
                    psItem.setString(7, item.colorName);
                    psItem.addBatch();

                    psStock.setInt(1, item.quantity);
                    psStock.setLong(2, item.variantId);
                    psStock.addBatch();
                }
                psItem.executeBatch();
                psStock.executeBatch();
            }

            // Record initial history
            String historySql = "INSERT INTO order_status_history (order_id, status, notes, changed_by_admin_id) VALUES (?, ?, ?, NULL)";
            try (PreparedStatement psHistory = conn.prepareStatement(historySql)) {
                psHistory.setLong(1, orderId);
                psHistory.setString(2, OrderStatus.PLACED);
                psHistory.setString(3, "Order created during checkout");
                psHistory.executeUpdate();
            }

            String clearCartSql = "DELETE FROM cart WHERE user_id = ?";
            try (PreparedStatement psClear = conn.prepareStatement(clearCartSql)) {
                psClear.setLong(1, userId);
                psClear.executeUpdate();
            }

            conn.commit();
            return true;

        } catch (Exception e) {
            e.printStackTrace();
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
            return false;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ex) { ex.printStackTrace(); }
            }
        }
    }

    @Override
    public List<Order> getOrdersByUserId(long userId) {
        List<Order> orders = new ArrayList<>();
        String sql = "SELECT id, order_number, total_amount, status, created_at FROM orders WHERE user_id = ? ORDER BY created_at DESC";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order order = new Order();
                    order.setId(rs.getLong("id"));
                    order.setOrderNumber(rs.getString("order_number"));
                    order.setTotalAmount(rs.getDouble("total_amount"));
                    order.setStatus(rs.getString("status"));
                    order.setCreatedAt(rs.getTimestamp("created_at"));
                    orders.add(order);
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return orders;
    }

    @Override
    public Order getOrderByIdAndUserId(long orderId, long userId) {
        Order order = null;
        String sql = """
                SELECT 
                    o.id AS order_id, o.order_number, o.total_amount, o.shipping_address, o.status, o.created_at,
                    i.id AS item_id, i.quantity, i.price_at_purchase, i.product_name, i.size_name, i.color_name
                FROM orders o
                JOIN order_items i ON o.id = i.order_id
                WHERE o.id = ? AND o.user_id = ?
                """;

        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, orderId);
            ps.setLong(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                List<OrderItem> items = new ArrayList<>();
                while (rs.next()) {
                    if (order == null) {
                        order = new Order();
                        order.setId(rs.getLong("order_id"));
                        order.setOrderNumber(rs.getString("order_number"));
                        order.setTotalAmount(rs.getDouble("total_amount"));
                        order.setShippingAddress(rs.getString("shipping_address"));
                        order.setStatus(rs.getString("status"));
                        order.setCreatedAt(rs.getTimestamp("created_at"));
                        order.setOrderItems(items);
                    }
                    OrderItem item = new OrderItem();
                    item.setId(rs.getLong("item_id"));
                    item.setQuantity(rs.getInt("quantity"));
                    item.setPriceAtPurchase(rs.getDouble("price_at_purchase"));
                    item.setProductName(rs.getString("product_name"));
                    item.setSizeName(rs.getString("size_name"));
                    item.setColorName(rs.getString("color_name"));
                    items.add(item);
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return order;
    }

    // =====================================
    // ADMIN METHODS
    // =====================================

    @Override
    public List<Order> getAllOrders() {
        List<Order> orders = new ArrayList<>();
        String sql = "SELECT id, order_number, total_amount, status, created_at FROM orders ORDER BY created_at DESC";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order order = new Order();
                    order.setId(rs.getLong("id"));
                    order.setOrderNumber(rs.getString("order_number"));
                    order.setTotalAmount(rs.getDouble("total_amount"));
                    order.setStatus(rs.getString("status"));
                    order.setCreatedAt(rs.getTimestamp("created_at"));
                    orders.add(order);
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return orders;
    }

    @Override
    public Order getOrderById(long orderId) {
        Order order = null;
        String sql = """
                SELECT 
                    o.id AS order_id, o.order_number, o.total_amount, o.shipping_address, o.status, o.created_at, o.user_id,
                    u.email AS user_email,
                    i.id AS item_id, i.quantity, i.price_at_purchase, i.product_name, i.size_name, i.color_name
                FROM orders o
                JOIN users u ON o.user_id = u.id
                JOIN order_items i ON o.id = i.order_id
                WHERE o.id = ?
                """;

        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                List<OrderItem> items = new ArrayList<>();
                while (rs.next()) {
                    if (order == null) {
                        order = new Order();
                        order.setId(rs.getLong("order_id"));
                        order.setOrderNumber(rs.getString("order_number"));
                        order.setTotalAmount(rs.getDouble("total_amount"));
                        order.setShippingAddress(rs.getString("shipping_address"));
                        order.setStatus(rs.getString("status"));
                        order.setCreatedAt(rs.getTimestamp("created_at"));
                        
                        User u = new User();
                        u.setId(rs.getLong("user_id"));
                        u.setEmail(rs.getString("user_email"));
                        order.setUser(u);
                        
                        order.setOrderItems(items);
                    }
                    OrderItem item = new OrderItem();
                    item.setId(rs.getLong("item_id"));
                    item.setQuantity(rs.getInt("quantity"));
                    item.setPriceAtPurchase(rs.getDouble("price_at_purchase"));
                    item.setProductName(rs.getString("product_name"));
                    item.setSizeName(rs.getString("size_name"));
                    item.setColorName(rs.getString("color_name"));
                    items.add(item);
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return order;
    }

    @Override
    public List<OrderStatusHistory> getStatusHistoryByOrderId(long orderId) {
        List<OrderStatusHistory> historyList = new ArrayList<>();
        String sql = """
                SELECT 
                    h.id, h.status, h.notes, h.created_at,
                    u.id AS admin_id, u.email AS admin_email
                FROM order_status_history h
                LEFT JOIN users u ON h.changed_by_admin_id = u.id
                WHERE h.order_id = ?
                ORDER BY h.created_at ASC
                """;
        
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderStatusHistory h = new OrderStatusHistory();
                    h.setId(rs.getLong("id"));
                    h.setStatus(rs.getString("status"));
                    h.setNotes(rs.getString("notes"));
                    h.setCreatedAt(rs.getTimestamp("created_at"));
                    
                    long adminId = rs.getLong("admin_id");
                    if (!rs.wasNull()) {
                        User admin = new User();
                        admin.setId(adminId);
                        admin.setEmail(rs.getString("admin_email"));
                        h.setChangedBy(admin);
                    }
                    historyList.add(h);
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return historyList;
    }

    @Override
    public boolean updateOrderStatus(long orderId, String newStatus, String notes, long adminId) {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); 

            // Verify current status to enforce state machine directly inside the transaction
            String selectSql = "SELECT status FROM orders WHERE id = ? FOR UPDATE";
            String currentStatus = null;
            try (PreparedStatement psSelect = conn.prepareStatement(selectSql)) {
                psSelect.setLong(1, orderId);
                try (ResultSet rs = psSelect.executeQuery()) {
                    if (rs.next()) {
                        currentStatus = rs.getString("status");
                    } else {
                        conn.rollback();
                        return false;
                    }
                }
            }

            if (!OrderStatus.isValidTransition(currentStatus, newStatus)) {
                conn.rollback();
                return false;
            }

            // Update Status
            String updateSql = "UPDATE orders SET status = ? WHERE id = ?";
            try (PreparedStatement psUpdate = conn.prepareStatement(updateSql)) {
                psUpdate.setString(1, newStatus);
                psUpdate.setLong(2, orderId);
                psUpdate.executeUpdate();
            }

            // Insert Immutable Audit Log
            String historySql = "INSERT INTO order_status_history (order_id, status, notes, changed_by_admin_id) VALUES (?, ?, ?, ?)";
            try (PreparedStatement psHistory = conn.prepareStatement(historySql)) {
                psHistory.setLong(1, orderId);
                psHistory.setString(2, newStatus);
                psHistory.setString(3, notes);
                psHistory.setLong(4, adminId);
                psHistory.executeUpdate();
            }

            conn.commit();
            return true;
            
        } catch (Exception e) {
            e.printStackTrace();
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
            return false;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ex) { ex.printStackTrace(); }
            }
        }
    }
}

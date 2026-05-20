package com.fashionstore.daoimpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import com.fashionstore.dao.CartDAO;
import com.fashionstore.model.Cart;
import com.fashionstore.model.Color;
import com.fashionstore.model.Product;
import com.fashionstore.model.ProductVariant;
import com.fashionstore.model.Size;
import com.fashionstore.model.User;
import com.fashionstore.util.DBConnection;

public class CartDAOImpl implements CartDAO {

    // Helper: Gets stock if variant exists AND product is active. Returns -1 if invalid.
    private int getVariantStockIfActive(Connection conn, long variantId) throws SQLException {
        String sql = """
                SELECT v.stock 
                FROM product_variants v
                JOIN products p ON v.product_id = p.id
                WHERE v.id = ? AND p.is_active = true
                """;
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, variantId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("stock");
                }
            }
        }
        return -1;
    }

    // Helper: Gets existing cart quantity for a user and variant. Returns 0 if none.
    private int getExistingCartQuantity(Connection conn, long userId, long variantId) throws SQLException {
        String sql = "SELECT quantity FROM cart WHERE user_id = ? AND product_variant_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId);
            ps.setLong(2, variantId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("quantity");
                }
            }
        }
        return 0;
    }

    // Helper: Gets variant stock associated with a specific cart item to validate updates.
    private int getCartItemStockIfActive(Connection conn, long cartId, long userId) throws SQLException {
        String sql = """
                SELECT v.stock
                FROM cart c
                JOIN product_variants v ON c.product_variant_id = v.id
                JOIN products p ON v.product_id = p.id
                WHERE c.id = ? AND c.user_id = ? AND p.is_active = true
                """;
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, cartId);
            ps.setLong(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("stock");
                }
            }
        }
        return -1;
    }

    @Override
    public List<Cart> getCartByUserId(long userId) {
        List<Cart> cartItems = new ArrayList<>();
        String sql = """
                SELECT 
                    c.id AS cart_id, c.quantity,
                    v.id AS variant_id, v.price, v.stock,
                    p.id AS product_id, p.name AS product_name, p.thumbnail_url, p.brand,
                    s.id AS size_id, s.name AS size_name,
                    col.id AS color_id, col.name AS color_name, col.hex_code
                FROM cart c
                JOIN product_variants v ON c.product_variant_id = v.id
                JOIN products p ON v.product_id = p.id
                JOIN sizes s ON v.size_id = s.id
                JOIN colors col ON v.color_id = col.id
                WHERE c.user_id = ?
                  AND p.is_active = true
                """;

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)
        ) {
            ps.setLong(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Cart cart = new Cart();
                    cart.setId(rs.getLong("cart_id"));
                    cart.setQuantity(rs.getInt("quantity"));

                    User u = new User();
                    u.setId(userId);
                    cart.setUser(u);

                    Product product = new Product();
                    product.setId(rs.getLong("product_id"));
                    product.setName(rs.getString("product_name"));
                    product.setThumbnailUrl(rs.getString("thumbnail_url"));
                    product.setBrand(rs.getString("brand"));

                    Size size = new Size();
                    size.setId(rs.getLong("size_id"));
                    size.setName(rs.getString("size_name"));

                    Color color = new Color();
                    color.setId(rs.getLong("color_id"));
                    color.setName(rs.getString("color_name"));
                    color.setHexCode(rs.getString("hex_code"));

                    ProductVariant variant = new ProductVariant();
                    variant.setId(rs.getLong("variant_id"));
                    variant.setPrice(rs.getDouble("price"));
                    variant.setStock(rs.getInt("stock"));
                    variant.setProduct(product);
                    variant.setSize(size);
                    variant.setColor(color);

                    cart.setProductVariant(variant);
                    cartItems.add(cart);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return cartItems;
    }

    @Override
    public boolean addToCart(long userId, long variantId, int quantity) {
        if (quantity < 1) return false;

        try (Connection conn = DBConnection.getConnection()) {
            int stock = getVariantStockIfActive(conn, variantId);
            if (stock < 0) return false; // Inactive or doesn't exist

            int existingQty = getExistingCartQuantity(conn, userId, variantId);
            int newQty = existingQty + quantity;

            if (newQty > stock) return false; // Exceeds advisory stock

            if (existingQty > 0) {
                // UPDATE if variant is already in cart
                String sql = "UPDATE cart SET quantity = ? WHERE user_id = ? AND product_variant_id = ?";
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setInt(1, newQty);
                    ps.setLong(2, userId);
                    ps.setLong(3, variantId);
                    return ps.executeUpdate() > 0;
                }
            } else {
                // INSERT new row
                String sql = "INSERT INTO cart (user_id, product_variant_id, quantity) VALUES (?, ?, ?)";
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setLong(1, userId);
                    ps.setLong(2, variantId);
                    ps.setInt(3, quantity);
                    return ps.executeUpdate() > 0;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public boolean updateQuantity(long cartId, long userId, int newQuantity) {
        // Option B UX: If quantity falls to 0 or below, remove the item entirely
        if (newQuantity <= 0) {
            return removeCartItem(cartId, userId);
        }

        try (Connection conn = DBConnection.getConnection()) {
            int stock = getCartItemStockIfActive(conn, cartId, userId);
            if (stock < 0) return false; // Inactive or unauthorized (ownership mismatch)

            if (newQuantity > stock) return false;

            // Strict ownership filter during update
            String sql = "UPDATE cart SET quantity = ? WHERE id = ? AND user_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, newQuantity);
                ps.setLong(2, cartId);
                ps.setLong(3, userId);
                return ps.executeUpdate() > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public boolean removeCartItem(long cartId, long userId) {
        // ALWAYS use user_id to prevent horizontal privilege escalation
        String sql = "DELETE FROM cart WHERE id = ? AND user_id = ?";
        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)
        ) {
            ps.setLong(1, cartId);
            ps.setLong(2, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public boolean clearCart(long userId) {
        String sql = "DELETE FROM cart WHERE user_id = ?";
        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)
        ) {
            ps.setLong(1, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
}

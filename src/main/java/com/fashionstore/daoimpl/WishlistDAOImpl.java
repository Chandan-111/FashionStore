package com.fashionstore.daoimpl;

import com.fashionstore.dao.WishlistDAO;
import com.fashionstore.model.Category;
import com.fashionstore.model.Product;
import com.fashionstore.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class WishlistDAOImpl implements WishlistDAO {

    @Override
    public boolean addToWishlist(long userId, long productId) {
        String sql = "INSERT IGNORE INTO wishlists (user_id, product_id) VALUES (?, ?)";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId);
            ps.setLong(2, productId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }

    @Override
    public boolean removeFromWishlist(long userId, long productId) {
        String sql = "DELETE FROM wishlists WHERE user_id = ? AND product_id = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId);
            ps.setLong(2, productId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }

    @Override
    public List<Product> getWishlistByUserId(long userId) {
        List<Product> products = new ArrayList<>();
        // Enforce product visibility rules strictly during retrieval:
        // is_active = true AND at least one active stocked variant exists
        String sql = """
            SELECT p.id, p.name, p.slug, p.description, p.brand, p.thumbnail_url, p.average_rating, p.review_count, p.is_active, p.created_at, p.updated_at, c.id AS category_id, c.name AS category_name,
            (SELECT MIN(price) FROM product_variants v2 WHERE v2.product_id = p.id AND v2.is_active = true AND v2.stock > 0) AS min_price
            FROM wishlists w
            JOIN products p ON w.product_id = p.id
            LEFT JOIN categories c ON p.category_id = c.id
            WHERE w.user_id = ?
              AND p.is_active = true
              AND EXISTS (SELECT 1 FROM product_variants v WHERE v.product_id = p.id AND v.is_active = true AND v.stock > 0)
            ORDER BY w.created_at DESC
        """;
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Product p = new Product();
                    p.setId(rs.getLong("id"));
                    p.setName(rs.getString("name"));
                    p.setSlug(rs.getString("slug"));
                    p.setDescription(rs.getString("description"));
                    p.setBrand(rs.getString("brand"));
                    p.setThumbnailUrl(rs.getString("thumbnail_url"));
                    p.setAverageRating(rs.getDouble("average_rating"));
                    p.setReviewCount(rs.getInt("review_count"));
                    p.setActive(rs.getBoolean("is_active"));
                    p.setCreatedAt(rs.getTimestamp("created_at"));
                    p.setUpdatedAt(rs.getTimestamp("updated_at"));
                    p.setMinPrice(rs.getDouble("min_price"));

                    Category c = new Category();
                    c.setId(rs.getLong("category_id"));
                    c.setName(rs.getString("category_name"));
                    p.setCategory(c);
                    products.add(p);
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return products;
    }

    @Override
    public boolean exists(long userId, long productId) {
        String sql = "SELECT 1 FROM wishlists WHERE user_id = ? AND product_id = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId);
            ps.setLong(2, productId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }
}

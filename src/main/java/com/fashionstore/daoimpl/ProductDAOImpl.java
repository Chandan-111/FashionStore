package com.fashionstore.daoimpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.fashionstore.dao.ProductDAO;
import com.fashionstore.model.Category;
import com.fashionstore.model.Product;
import com.fashionstore.util.DBConnection;

public class ProductDAOImpl implements ProductDAO {

    @Override
    public List<Product> getAllProducts() {
        List<Product> products = new ArrayList<>();
        String sql = """
                SELECT p.id, p.name, p.slug, p.description, p.brand, p.thumbnail_url, p.average_rating, p.review_count, p.is_active, p.created_at, p.updated_at, c.id AS category_id, c.name AS category_name
                FROM products p
                LEFT JOIN categories c ON p.category_id = c.id
                WHERE p.is_active = true
                """;
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                products.add(mapProduct(rs));
            }
        } catch (Exception e) { e.printStackTrace(); }
        return products;
    }

    @Override
    public List<Product> getAllAdminProducts() {
        List<Product> products = new ArrayList<>();
        String sql = """
                SELECT p.id, p.name, p.slug, p.description, p.brand, p.thumbnail_url, p.average_rating, p.review_count, p.is_active, p.created_at, p.updated_at, c.id AS category_id, c.name AS category_name
                FROM products p
                LEFT JOIN categories c ON p.category_id = c.id
                ORDER BY p.created_at DESC
                """;
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                products.add(mapProduct(rs));
            }
        } catch (Exception e) { e.printStackTrace(); }
        return products;
    }

    @Override
    public Product getProductById(long id) {
        String sql = """
                SELECT p.id, p.name, p.slug, p.description, p.brand, p.thumbnail_url, p.average_rating, p.review_count, p.is_active, p.created_at, p.updated_at, c.id AS category_id, c.name AS category_name
                FROM products p
                LEFT JOIN categories c ON p.category_id = c.id
                WHERE p.id = ?
                """;
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapProduct(rs);
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }

    @Override
    public Product getProductBySlug(String slug) {
        String sql = """
                SELECT p.id, p.name, p.slug, p.description, p.brand, p.thumbnail_url, p.average_rating, p.review_count, p.is_active, p.created_at, p.updated_at, c.id AS category_id, c.name AS category_name
                FROM products p
                LEFT JOIN categories c ON p.category_id = c.id
                WHERE p.slug = ? AND p.is_active = true
                """;
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, slug);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapProduct(rs);
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }

    private void buildDiscoveryFilters(StringBuilder sql, List<Object> params, String keyword, Long categoryId, Long sizeId, Long colorId) {
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (p.name LIKE ? OR p.description LIKE ? OR p.brand LIKE ?) ");
            String likeParam = "%" + keyword.trim() + "%";
            params.add(likeParam);
            params.add(likeParam);
            params.add(likeParam);
        }
        if (categoryId != null && categoryId > 0) {
            sql.append(" AND p.category_id = ? ");
            params.add(categoryId);
        }
        
        // Variant Invariant EXISTS (Must have at least one active, in-stock variant)
        sql.append(" AND EXISTS (SELECT 1 FROM product_variants v WHERE v.product_id = p.id AND v.is_active = true AND v.stock > 0 ");
        if (sizeId != null && sizeId > 0) {
            sql.append(" AND v.size_id = ? ");
            params.add(sizeId);
        }
        if (colorId != null && colorId > 0) {
            sql.append(" AND v.color_id = ? ");
            params.add(colorId);
        }
        sql.append(") ");
    }

    @Override
    public List<Product> getDiscoveredProducts(String keyword, Long categoryId, Long sizeId, Long colorId, String sort, int limit, int offset) {
        List<Product> products = new ArrayList<>();
        StringBuilder sql = new StringBuilder("""
            SELECT p.id, p.name, p.slug, p.description, p.brand, p.thumbnail_url, p.average_rating, p.review_count, p.is_active, p.created_at, p.updated_at, c.id AS category_id, c.name AS category_name,
            (SELECT MIN(price) FROM product_variants v2 WHERE v2.product_id = p.id AND v2.is_active = true AND v2.stock > 0) AS min_price
            FROM products p
            LEFT JOIN categories c ON p.category_id = c.id
            WHERE p.is_active = true
        """);
        List<Object> params = new ArrayList<>();
        buildDiscoveryFilters(sql, params, keyword, categoryId, sizeId, colorId);

        // Deterministic Secondary Sort
        if ("priceAsc".equals(sort)) {
            sql.append(" ORDER BY min_price ASC, p.id DESC ");
        } else if ("priceDesc".equals(sort)) {
            sql.append(" ORDER BY min_price DESC, p.id DESC ");
        } else {
            sql.append(" ORDER BY p.created_at DESC, p.id DESC ");
        }

        sql.append(" LIMIT ? OFFSET ? ");
        params.add(limit);
        params.add(offset);

        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Product p = mapProduct(rs);
                    p.setMinPrice(rs.getDouble("min_price")); // Extended projection
                    products.add(p);
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return products;
    }

    @Override
    public int getTotalDiscoveredProductsCount(String keyword, Long categoryId, Long sizeId, Long colorId) {
        StringBuilder sql = new StringBuilder("""
            SELECT COUNT(p.id) 
            FROM products p
            WHERE p.is_active = true
        """);
        List<Object> params = new ArrayList<>();
        buildDiscoveryFilters(sql, params, keyword, categoryId, sizeId, colorId);

        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return 0;
    }

    @Override
    public boolean addProduct(Product product) {
        String baseSlug = product.getName().toLowerCase().replaceAll("[^a-z0-9]+", "-");
        // A minimal uniqueness append could be added here if needed, but for V1 we rely on DB constraint or exact naming
        String sql = "INSERT INTO products (name, slug, description, brand, category_id, is_active) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, product.getName());
            ps.setString(2, baseSlug);
            ps.setString(3, product.getDescription());
            ps.setString(4, product.getBrand());
            ps.setLong(5, product.getCategory().getId());
            ps.setBoolean(6, product.isActive());
            
            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        product.setId(rs.getLong(1));
                    }
                }
                return true;
            }
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }

    @Override
    public boolean updateProduct(Product product) {
        // Explicitly DOES NOT update the slug to protect historical SEO and links
        String sql = "UPDATE products SET name = ?, description = ?, brand = ?, category_id = ?, is_active = ?, updated_at = NOW() WHERE id = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, product.getName());
            ps.setString(2, product.getDescription());
            ps.setString(3, product.getBrand());
            ps.setLong(4, product.getCategory().getId());
            ps.setBoolean(5, product.isActive());
            ps.setLong(6, product.getId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }

    @Override
    public boolean updateProductThumbnail(long productId, String thumbnailRelativePath) {
        String sql = "UPDATE products SET thumbnail_url = ?, updated_at = NOW() WHERE id = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, thumbnailRelativePath);
            ps.setLong(2, productId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }

    @Override
    public boolean deleteProduct(long id) {
        // Soft deactivate pattern instead of true deletion
        String sql = "UPDATE products SET is_active = false, updated_at = NOW() WHERE id = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }

    private Product mapProduct(ResultSet rs) throws Exception {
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

        Category c = new Category();
        c.setId(rs.getLong("category_id"));
        c.setName(rs.getString("category_name"));
        p.setCategory(c);
        return p;
    }
}

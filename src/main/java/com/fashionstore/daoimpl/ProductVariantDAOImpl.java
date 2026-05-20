package com.fashionstore.daoimpl;

import com.fashionstore.dao.ProductVariantDAO;
import com.fashionstore.model.Color;
import com.fashionstore.model.Product;
import com.fashionstore.model.ProductVariant;
import com.fashionstore.model.Size;
import com.fashionstore.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class ProductVariantDAOImpl implements ProductVariantDAO {

    @Override
    public List<ProductVariant> getVariantsByProductId(long productId) {
        List<ProductVariant> variants = new ArrayList<>();
        // N+1 safe join for admin panel
        String sql = """
                SELECT 
                    v.id, v.sku, v.price, v.stock, v.reserved_stock, v.is_active,
                    s.id AS size_id, s.name AS size_name,
                    c.id AS color_id, c.name AS color_name, c.hex_code
                FROM product_variants v
                JOIN sizes s ON v.size_id = s.id
                JOIN colors c ON v.color_id = c.id
                WHERE v.product_id = ?
                ORDER BY v.id ASC
                """;

        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ProductVariant v = new ProductVariant();
                    v.setId(rs.getLong("id"));
                    v.setSku(rs.getString("sku"));
                    v.setPrice(rs.getDouble("price"));
                    v.setStock(rs.getInt("stock"));
                    v.setReservedStock(rs.getInt("reserved_stock"));
                    v.setActive(rs.getBoolean("is_active"));

                    Size size = new Size();
                    size.setId(rs.getLong("size_id"));
                    size.setName(rs.getString("size_name"));
                    v.setSize(size);

                    Color color = new Color();
                    color.setId(rs.getLong("color_id"));
                    color.setName(rs.getString("color_name"));
                    color.setHexCode(rs.getString("hex_code"));
                    v.setColor(color);
                    
                    variants.add(v);
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return variants;
    }

    @Override
    public ProductVariant getVariantById(long variantId) {
        String sql = "SELECT * FROM product_variants WHERE id = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, variantId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    ProductVariant v = new ProductVariant();
                    v.setId(rs.getLong("id"));
                    v.setSku(rs.getString("sku"));
                    v.setPrice(rs.getDouble("price"));
                    v.setStock(rs.getInt("stock"));
                    Product p = new Product();
                    p.setId(rs.getLong("product_id"));
                    v.setProduct(p);
                    return v;
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }

    @Override
    public boolean existsBySku(String sku) {
        String sql = "SELECT 1 FROM product_variants WHERE sku = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, sku);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }

    @Override
    public boolean existsByCombination(long productId, long sizeId, long colorId) {
        String sql = "SELECT 1 FROM product_variants WHERE product_id = ? AND size_id = ? AND color_id = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, productId);
            ps.setLong(2, sizeId);
            ps.setLong(3, colorId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }

    @Override
    public boolean addVariant(ProductVariant variant) {
        String sql = "INSERT INTO product_variants (product_id, size_id, color_id, price, stock, sku, is_active) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, variant.getProduct().getId());
            ps.setLong(2, variant.getSize().getId());
            ps.setLong(3, variant.getColor().getId());
            ps.setDouble(4, variant.getPrice());
            ps.setInt(5, variant.getStock());
            ps.setString(6, variant.getSku());
            ps.setBoolean(7, variant.isActive());
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }

    @Override
    public boolean updateVariantStockAndPrice(long variantId, int newStock, double newPrice) {
        String sql = "UPDATE product_variants SET stock = ?, price = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, newStock);
            ps.setDouble(2, newPrice);
            ps.setLong(3, variantId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }
}

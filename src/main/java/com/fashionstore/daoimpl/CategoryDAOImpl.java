package com.fashionstore.daoimpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.fashionstore.dao.CategoryDAO;
import com.fashionstore.model.Category;
import com.fashionstore.util.DBConnection;

public class CategoryDAOImpl implements CategoryDAO {

    @Override
    public List<Category> getAllCategories() {
        List<Category> categories = new ArrayList<>();
        // ORDER BY name ensures alphabetical display in all dropdowns
        String sql = "SELECT id, name, parent_id FROM categories ORDER BY name ASC";

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()
        ) {
            while (rs.next()) {
                Category category = new Category();
                category.setId(rs.getLong("id"));
                category.setName(rs.getString("name"));
                long parentId = rs.getLong("parent_id");
                if (!rs.wasNull()) {
                    category.setParentId(parentId);
                }
                categories.add(category);
            }
            System.out.println("[CategoryDAO] getAllCategories() returned " + categories.size() + " rows.");
        } catch (Exception e) {
            System.err.println("[CategoryDAO] ERROR in getAllCategories(): " + e.getMessage());
            e.printStackTrace();
        }

        return categories;
    }

    @Override
    public Category getCategoryById(long id) {
        Category category = null;
        String sql = "SELECT * FROM categories WHERE id = ?";

        try (
                Connection conn = DBConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql)
        ) {
            ps.setLong(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    category = new Category();
                    category.setId(rs.getLong("id"));
                    category.setName(rs.getString("name"));
                    long parentId = rs.getLong("parent_id");
                    if (!rs.wasNull()) {
                        category.setParentId(parentId);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return category;
    }
}

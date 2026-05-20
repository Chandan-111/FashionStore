package com.fashionstore.daoimpl;

import com.fashionstore.dao.SizeDAO;
import com.fashionstore.model.Size;
import com.fashionstore.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class SizeDAOImpl implements SizeDAO {

    @Override
    public List<Size> getAllSizes() {
        List<Size> sizes = new ArrayList<>();
        String sql = "SELECT id, name FROM sizes ORDER BY id ASC";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Size s = new Size();
                s.setId(rs.getLong("id"));
                s.setName(rs.getString("name"));
                sizes.add(s);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return sizes;
    }
}

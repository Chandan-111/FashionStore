package com.fashionstore.daoimpl;

import com.fashionstore.dao.ColorDAO;
import com.fashionstore.model.Color;
import com.fashionstore.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class ColorDAOImpl implements ColorDAO {

    @Override
    public List<Color> getAllColors() {
        List<Color> colors = new ArrayList<>();
        String sql = "SELECT id, name, hex_code FROM colors ORDER BY id ASC";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Color c = new Color();
                c.setId(rs.getLong("id"));
                c.setName(rs.getString("name"));
                c.setHexCode(rs.getString("hex_code"));
                colors.add(c);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return colors;
    }
}

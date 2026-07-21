package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import model.DiscountCode;

public class DiscountCodeDAO {

    public DiscountCode findByCode(String code) {
        if (code == null || code.trim().isEmpty()) {
            return null;
        }
        String sql = "SELECT * FROM DiscountCodes WHERE code = ? AND active = 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, code.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    DiscountCode dc = new DiscountCode();
                    dc.setCode(rs.getString("code"));
                    dc.setPercentDiscount(rs.getInt("percent_discount"));
                    dc.setMaxDiscount(rs.getBigDecimal("max_discount"));
                    dc.setActive(rs.getBoolean("active"));
                    return dc;
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi DiscountCodeDAO.findByCode: " + e.getMessage());
        }
        return null;
    }
}

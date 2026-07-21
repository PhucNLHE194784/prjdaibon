package dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Product;

public class ProductDAO {

    /**
     * Tìm kiếm và lọc sản phẩm nâng cao (TGDD Style)
     */
    public List<Product> findAll(String keyword, Integer categoryId, BigDecimal minPrice, BigDecimal maxPrice, 
                                 String ram, String rom, String os, String sort) {
        List<Product> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT p.*, c.name AS category_name, ");
        sql.append(" (SELECT AVG(CAST(rating AS FLOAT)) FROM Reviews WHERE product_id = p.product_id) AS avg_rating ");
        sql.append("FROM Products p ");
        sql.append("LEFT JOIN Categories c ON p.category_id = c.category_id ");
        sql.append("WHERE 1=1 ");

        List<Object> params = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (p.name LIKE ? OR p.description LIKE ? OR c.name LIKE ?) ");
            params.add("%" + keyword.trim() + "%");
            params.add("%" + keyword.trim() + "%");
            params.add("%" + keyword.trim() + "%");
        }
        if (categoryId != null) {
            sql.append("AND p.category_id = ? ");
            params.add(categoryId);
        }
        if (minPrice != null) {
            sql.append("AND p.price >= ? ");
            params.add(minPrice);
        }
        if (maxPrice != null) {
            sql.append("AND p.price <= ? ");
            params.add(maxPrice);
        }
        if (ram != null && !ram.trim().isEmpty()) {
            sql.append("AND p.ram LIKE ? ");
            params.add("%" + ram.trim() + "%");
        }
        if (rom != null && !rom.trim().isEmpty()) {
            sql.append("AND p.rom LIKE ? ");
            params.add("%" + rom.trim() + "%");
        }
        if (os != null && !os.trim().isEmpty()) {
            sql.append("AND p.os LIKE ? ");
            params.add("%" + os.trim() + "%");
        }

        // Sắp xếp
        if (sort != null) {
            if ("price_asc".equalsIgnoreCase(sort)) {
                sql.append("ORDER BY p.price ASC");
            } else if ("price_desc".equalsIgnoreCase(sort)) {
                sql.append("ORDER BY p.price DESC");
            } else if ("name_asc".equalsIgnoreCase(sort)) {
                sql.append("ORDER BY p.name ASC");
            } else {
                sql.append("ORDER BY p.created_at DESC");
            }
        } else {
            sql.append("ORDER BY p.created_at DESC");
        }

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi ProductDAO.findAll: " + e.getMessage());
            throw new RuntimeException("Lỗi database khi thêm sản phẩm: " + e.getMessage(), e);
        }
        return list;
    }

    // Keep compatibility signature
    public List<Product> findAll(String keyword, Integer categoryId, BigDecimal minPrice, BigDecimal maxPrice) {
        return findAll(keyword, categoryId, minPrice, maxPrice, null, null, null, null);
    }

    public Product findById(int id) {
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT p.*, c.name AS category_name, ");
        sql.append(" (SELECT AVG(CAST(rating AS FLOAT)) FROM Reviews WHERE product_id = p.product_id) AS avg_rating ");
        sql.append("FROM Products p ");
        sql.append("LEFT JOIN Categories c ON p.category_id = c.category_id ");
        sql.append("WHERE p.product_id = ? ");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi ProductDAO.findById: " + e.getMessage());
        }
        return null;
    }

    public List<Product> findTop8Featured() {
        List<Product> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT TOP 8 p.*, c.name AS category_name, ");
        sql.append(" (SELECT AVG(CAST(rating AS FLOAT)) FROM Reviews WHERE product_id = p.product_id) AS avg_rating ");
        sql.append("FROM Products p ");
        sql.append("LEFT JOIN Categories c ON p.category_id = c.category_id ");
        sql.append("ORDER BY p.created_at DESC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString());
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("Lỗi ProductDAO.findTop8Featured: " + e.getMessage());
        }
        return list;
    }

    public List<Product> findRandom5(int excludeProductId) {
        List<Product> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT TOP 5 p.*, c.name AS category_name, ");
        sql.append(" (SELECT AVG(CAST(rating AS FLOAT)) FROM Reviews WHERE product_id = p.product_id) AS avg_rating ");
        sql.append("FROM Products p ");
        sql.append("LEFT JOIN Categories c ON p.category_id = c.category_id ");
        sql.append("WHERE p.product_id != ? ");
        sql.append("ORDER BY NEWID()");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            ps.setInt(1, excludeProductId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi ProductDAO.findRandom5: " + e.getMessage());
        }
        return list;
    }

    public void add(Product product) {
        String sql = "INSERT INTO Products (name, price, description, image_url, category_id, "
                   + "screen_size, os, rear_camera, front_camera, cpu, ram, rom, battery) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, product.getName());
            ps.setBigDecimal(2, product.getPrice());
            ps.setString(3, product.getDescription());
            ps.setString(4, product.getImageUrl());
            if (product.getCategoryId() == null) {
                ps.setNull(5, java.sql.Types.INTEGER);
            } else {
                ps.setInt(5, product.getCategoryId());
            }
            ps.setString(6, product.getScreenSize());
            ps.setString(7, product.getOs());
            ps.setString(8, product.getRearCamera());
            ps.setString(9, product.getFrontCamera());
            ps.setString(10, product.getCpu());
            ps.setString(11, product.getRam());
            ps.setString(12, product.getRom());
            ps.setString(13, product.getBattery());
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("Lỗi ProductDAO.add: " + e.getMessage());
            throw new RuntimeException("Lỗi database khi thêm sản phẩm: " + e.getMessage(), e);
        }
    }

    public void update(Product product) {
        String sql = "UPDATE Products SET name = ?, price = ?, description = ?, image_url = ?, category_id = ?, "
                   + "screen_size = ?, os = ?, rear_camera = ?, front_camera = ?, cpu = ?, ram = ?, rom = ?, battery = ? "
                   + "WHERE product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, product.getName());
            ps.setBigDecimal(2, product.getPrice());
            ps.setString(3, product.getDescription());
            ps.setString(4, product.getImageUrl());
            if (product.getCategoryId() == null) {
                ps.setNull(5, java.sql.Types.INTEGER);
            } else {
                ps.setInt(5, product.getCategoryId());
            }
            ps.setString(6, product.getScreenSize());
            ps.setString(7, product.getOs());
            ps.setString(8, product.getRearCamera());
            ps.setString(9, product.getFrontCamera());
            ps.setString(10, product.getCpu());
            ps.setString(11, product.getRam());
            ps.setString(12, product.getRom());
            ps.setString(13, product.getBattery());
            ps.setInt(14, product.getProductId());
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("Lỗi ProductDAO.update: " + e.getMessage());
            throw new RuntimeException("Lỗi database khi cập nhật sản phẩm: " + e.getMessage(), e);
        }
    }

    public void delete(int productId) {
        String sql = "DELETE FROM Products WHERE product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("Lỗi ProductDAO.delete: " + e.getMessage());
        }
    }

    private Product mapRow(ResultSet rs) throws SQLException {
        Product p = new Product();
        p.setProductId(rs.getInt("product_id"));
        p.setName(rs.getString("name"));
        p.setPrice(rs.getBigDecimal("price"));
        p.setDescription(rs.getString("description"));
        p.setImageUrl(rs.getString("image_url"));
        int catId = rs.getInt("category_id");
        if (rs.wasNull()) {
            p.setCategoryId(null);
        } else {
            p.setCategoryId(catId);
        }
        p.setCreatedAt(rs.getTimestamp("created_at"));
        p.setCategoryName(rs.getString("category_name"));
        
        double avg = rs.getDouble("avg_rating");
        if (!rs.wasNull()) {
            p.setAverageRating(avg);
        }
        
        // Map specs fields
        p.setScreenSize(rs.getString("screen_size"));
        p.setOs(rs.getString("os"));
        p.setRearCamera(rs.getString("rear_camera"));
        p.setFrontCamera(rs.getString("front_camera"));
        p.setCpu(rs.getString("cpu"));
        p.setRam(rs.getString("ram"));
        p.setRom(rs.getString("rom"));
        p.setBattery(rs.getString("battery"));
        
        return p;
    }

    public List<Product> searchTop5(String keyword) {
        List<Product> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT TOP 5 p.*, c.name AS category_name, ");
        sql.append(" (SELECT AVG(CAST(rating AS FLOAT)) FROM Reviews WHERE product_id = p.product_id) AS avg_rating ");
        sql.append("FROM Products p ");
        sql.append("LEFT JOIN Categories c ON p.category_id = c.category_id ");
        sql.append("WHERE p.name LIKE ? ");
        sql.append("ORDER BY p.price DESC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            ps.setString(1, "%" + keyword.trim() + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi ProductDAO.searchTop5: " + e.getMessage());
        }
        return list;
    }
}

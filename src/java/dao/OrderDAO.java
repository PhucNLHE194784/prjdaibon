package dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Order;
import model.OrderDetail;
import model.Product;

public class OrderDAO {

    /**
     * Kiểm tra xem người dùng đã mua sản phẩm chưa thông qua bảng OrderDetails
     */
    public boolean hasUserPurchasedProduct(int userId, int productId) {
        String sql = "SELECT COUNT(*) FROM Orders o " +
                     "JOIN OrderDetails od ON o.order_id = od.order_id " +
                     "WHERE o.user_id = ? AND od.product_id = ? AND o.status = N'Đã hoàn thành'";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            ps.setInt(2, productId);
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi OrderDAO.hasUserPurchasedProduct: " + e.getMessage());
        }
        return false;
    }

    /**
     * Tạo đơn hàng mới an toàn bằng SQL Transaction (Mô hình nhiều sản phẩm)
     */
    public boolean createOrder(Order order, List<model.CartItem> cartItems) {
        Connection conn = null;
        PreparedStatement psOrder = null;
        PreparedStatement psDetail = null;
        ResultSet rsKeys = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Bắt đầu Transaction

            String sqlOrder = "INSERT INTO Orders (user_id, customer_name, customer_phone, customer_address, "
                            + "payment_method, discount_code, discount_amount, total_price, status) "
                            + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
            psOrder = conn.prepareStatement(sqlOrder, PreparedStatement.RETURN_GENERATED_KEYS);
            psOrder.setInt(1, order.getUserId());
            psOrder.setString(2, order.getCustomerName());
            psOrder.setString(3, order.getCustomerPhone());
            psOrder.setString(4, order.getCustomerAddress());
            psOrder.setString(5, order.getPaymentMethod());
            psOrder.setString(6, order.getDiscountCode());
            psOrder.setBigDecimal(7, order.getDiscountAmount());
            psOrder.setBigDecimal(8, order.getTotalPrice());
            psOrder.setString(9, order.getStatus());

            int affectedRows = psOrder.executeUpdate();
            if (affectedRows == 0) {
                conn.rollback();
                return false;
            }

            rsKeys = psOrder.getGeneratedKeys();
            int orderId = 0;
            if (rsKeys.next()) {
                orderId = rsKeys.getInt(1);
            } else {
                conn.rollback();
                return false;
            }

            String sqlDetail = "INSERT INTO OrderDetails (order_id, product_id, quantity, price) VALUES (?, ?, ?, ?)";
            psDetail = conn.prepareStatement(sqlDetail);

            for (model.CartItem item : cartItems) {
                psDetail.setInt(1, orderId);
                psDetail.setInt(2, item.getProduct().getProductId());
                psDetail.setInt(3, item.getQuantity());
                psDetail.setBigDecimal(4, item.getProduct().getPrice());
                psDetail.addBatch();
            }

            psDetail.executeBatch();
            conn.commit(); // Thành công thì Commit
            return true;
        } catch (SQLException e) {
            System.err.println("Lỗi OrderDAO.createOrder: " + e.getMessage());
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    System.err.println("Lỗi rollback: " + ex.getMessage());
                }
            }
            return false;
        } finally {
            try { if (rsKeys != null) rsKeys.close(); } catch (Exception e) {}
            try { if (psOrder != null) psOrder.close(); } catch (Exception e) {}
            try { if (psDetail != null) psDetail.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
    }

    /**
     * Backward compatibility wrapper
     */
    public boolean addOrderWithStatus(int userId, int productId, int quantity, BigDecimal totalPrice, String status) {
        Order order = new Order();
        order.setUserId(userId);
        order.setCustomerName("Khách Hàng");
        order.setCustomerPhone("N/A");
        order.setCustomerAddress("N/A");
        order.setPaymentMethod("COD");
        order.setTotalPrice(totalPrice);
        order.setStatus(status);
        order.setDiscountAmount(BigDecimal.ZERO);
        
        Product p = new ProductDAO().findById(productId);
        if (p == null) return false;
        List<model.CartItem> items = new ArrayList<>();
        items.add(new model.CartItem(p, quantity));
        return createOrder(order, items);
    }

    public boolean addOrder(int userId, int productId, int quantity, BigDecimal totalPrice) {
        return addOrderWithStatus(userId, productId, quantity, totalPrice, "Đã hoàn thành");
    }

    /**
     * Lấy chi tiết các sản phẩm trong một đơn hàng
     */
    public List<OrderDetail> findDetailsByOrderId(int orderId) {
        List<OrderDetail> list = new ArrayList<>();
        String sql = "SELECT od.*, p.name AS product_name, p.image_url AS product_image " +
                     "FROM OrderDetails od " +
                     "JOIN Products p ON od.product_id = p.product_id " +
                     "WHERE od.order_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderDetail od = new OrderDetail();
                    od.setDetailId(rs.getInt("detail_id"));
                    od.setOrderId(rs.getInt("order_id"));
                    od.setProductId(rs.getInt("product_id"));
                    od.setQuantity(rs.getInt("quantity"));
                    od.setPrice(rs.getBigDecimal("price"));
                    od.setProductName(rs.getString("product_name"));
                    od.setProductImageUrl(rs.getString("product_image"));
                    list.add(od);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi OrderDAO.findDetailsByOrderId: " + e.getMessage());
        }
        return list;
    }

    /**
     * Lấy danh sách đơn hàng của một người dùng cụ thể kèm danh sách chi tiết
     */
    public List<Order> findByUserId(int userId) {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT o.*, u.username FROM Orders o " +
                     "JOIN Users u ON o.user_id = u.user_id " +
                     "WHERE o.user_id = ? " +
                     "ORDER BY o.order_date DESC";
                     
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order o = mapRow(rs);
                    o.setOrderDetails(findDetailsByOrderId(o.getOrderId()));
                    list.add(o);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi OrderDAO.findByUserId: " + e.getMessage());
        }
        return list;
    }

    /**
     * Lấy danh sách tất cả đơn hàng kèm chi tiết
     */
    public List<Order> findAll() {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT o.*, u.username FROM Orders o " +
                     "JOIN Users u ON o.user_id = u.user_id " +
                     "ORDER BY o.order_date DESC";
                     
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
             
            while (rs.next()) {
                Order o = mapRow(rs);
                o.setOrderDetails(findDetailsByOrderId(o.getOrderId()));
                list.add(o);
            }
        } catch (SQLException e) {
            System.err.println("Lỗi OrderDAO.findAll: " + e.getMessage());
        }
        return list;
    }

    public List<Order> findAllFiltered(String startDate, String endDate) {
        List<Order> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT o.*, u.username FROM Orders o ");
        sql.append("JOIN Users u ON o.user_id = u.user_id ");
        sql.append("WHERE 1=1 ");
        
        List<Object> params = new ArrayList<>();
        
        if (startDate != null && !startDate.trim().isEmpty()) {
            sql.append("AND o.order_date >= ? ");
            params.add(startDate + " 00:00:00");
        }
        if (endDate != null && !endDate.trim().isEmpty()) {
            sql.append("AND o.order_date <= ? ");
            params.add(endDate + " 23:59:59");
        }
        
        sql.append("ORDER BY o.order_date DESC");
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
             
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order o = mapRow(rs);
                    o.setOrderDetails(findDetailsByOrderId(o.getOrderId()));
                    list.add(o);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi OrderDAO.findAllFiltered: " + e.getMessage());
        }
        return list;
    }

    public boolean updateStatus(int orderId, String status) {
        String sql = "UPDATE Orders SET status = ? WHERE order_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, orderId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Lỗi OrderDAO.updateStatus: " + e.getMessage());
            return false;
        }
    }

    public boolean delete(int orderId) {
        String sql = "DELETE FROM Orders WHERE order_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Lỗi OrderDAO.delete: " + e.getMessage());
            return false;
        }
    }

    private Order mapRow(ResultSet rs) throws SQLException {
        Order o = new Order();
        o.setOrderId(rs.getInt("order_id"));
        o.setUserId(rs.getInt("user_id"));
        o.setCustomerName(rs.getString("customer_name"));
        o.setCustomerPhone(rs.getString("customer_phone"));
        o.setCustomerAddress(rs.getString("customer_address"));
        o.setPaymentMethod(rs.getString("payment_method"));
        o.setDiscountCode(rs.getString("discount_code"));
        o.setDiscountAmount(rs.getBigDecimal("discount_amount"));
        o.setTotalPrice(rs.getBigDecimal("total_price"));
        o.setOrderDate(rs.getTimestamp("order_date"));
        o.setStatus(rs.getString("status"));
        o.setUsername(rs.getString("username"));
        return o;
    }

    // --- THỐNG KÊ (DASHBOARD STATS) ---

    public BigDecimal getTotalRevenue() {
        String sql = "SELECT SUM(total_price) FROM Orders WHERE status = N'Đã hoàn thành'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                BigDecimal sum = rs.getBigDecimal(1);
                return sum != null ? sum : BigDecimal.ZERO;
            }
        } catch (SQLException e) {
            System.err.println("Lỗi getTotalRevenue: " + e.getMessage());
        }
        return BigDecimal.ZERO;
    }

    public int getTotalOrdersCount() {
        String sql = "SELECT COUNT(*) FROM Orders";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("Lỗi getTotalOrdersCount: " + e.getMessage());
        }
        return 0;
    }

    public int getTotalUsersCount() {
        String sql = "SELECT COUNT(*) FROM Users WHERE role = 'USER'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("Lỗi getTotalUsersCount: " + e.getMessage());
        }
        return 0;
    }

    public int getTotalProductsCount() {
        String sql = "SELECT COUNT(*) FROM Products";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("Lỗi getTotalProductsCount: " + e.getMessage());
        }
        return 0;
    }

    public List<Object[]> getMonthlyRevenueLast6Months() {
        List<Object[]> list = new ArrayList<>();
        String sql = "SELECT TOP 6 YEAR(order_date) AS yr, MONTH(order_date) AS mth, SUM(total_price) AS rev " +
                     "FROM Orders " +
                     "WHERE status = N'Đã hoàn thành' " +
                     "GROUP BY YEAR(order_date), MONTH(order_date) " +
                     "ORDER BY yr DESC, mth DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String label = "T" + rs.getInt("mth") + "/" + rs.getInt("yr");
                BigDecimal rev = rs.getBigDecimal("rev");
                list.add(new Object[]{label, rev != null ? rev : BigDecimal.ZERO});
            }
        } catch (SQLException e) {
            System.err.println("Lỗi getMonthlyRevenueLast6Months: " + e.getMessage());
        }
        // Sắp xếp lại từ cũ đến mới (chronological order)
        java.util.Collections.reverse(list);
        return list;
    }
}

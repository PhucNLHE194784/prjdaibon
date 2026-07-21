package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Review;

public class ReviewDAO {

    public List<Review> findByProductId(int productId) {
        List<Review> list = new ArrayList<>();
        String sql = "SELECT r.*, u.username, u.role "
                + "FROM Reviews r "
                + "JOIN Users u ON r.user_id = u.user_id "
                + "WHERE r.product_id = ? "
                + "ORDER BY r.created_at ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Review r = new Review();
                    r.setReviewId(rs.getInt("review_id"));
                    r.setUserId(rs.getInt("user_id"));
                    r.setProductId(rs.getInt("product_id"));
                    r.setRating(rs.getInt("rating"));
                    r.setComment(rs.getString("comment"));
                    int parentId = rs.getInt("parent_review_id");
                    if (rs.wasNull()) {
                        r.setParentReviewId(null);
                    } else {
                        r.setParentReviewId(parentId);
                    }
                    r.setLikeCount(rs.getInt("like_count"));
                    r.setCreatedAt(rs.getTimestamp("created_at"));
                    r.setImageUrl(rs.getString("image_url"));
                    r.setUsername(rs.getString("username"));
                    r.setUserRole(rs.getString("role"));
                    list.add(r);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi ReviewDAO.findByProductId: " + e.getMessage());
        }
        return list;
    }

    // Đếm số reviews gốc (không tính replies)
    public int countRootByProductId(int productId) {
        String sql = "SELECT COUNT(*) FROM Reviews WHERE product_id = ? AND parent_review_id IS NULL";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi ReviewDAO.countRootByProductId: " + e.getMessage());
        }
        return 0;
    }

    // Lấy reviews gốc với phân trang (chỉ lấy root reviews, không lấy replies)
    public List<Review> findRootByProductIdWithPagination(int productId, int page, int pageSize) {
        List<Review> list = new ArrayList<>();
        int offset = (page - 1) * pageSize;
        String sql = "SELECT r.*, u.username, u.role "
                + "FROM Reviews r "
                + "JOIN Users u ON r.user_id = u.user_id "
                + "WHERE r.product_id = ? AND r.parent_review_id IS NULL "
                + "ORDER BY r.created_at DESC "
                + "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            ps.setInt(2, offset);
            ps.setInt(3, pageSize);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Review r = new Review();
                    r.setReviewId(rs.getInt("review_id"));
                    r.setUserId(rs.getInt("user_id"));
                    r.setProductId(rs.getInt("product_id"));
                    r.setRating(rs.getInt("rating"));
                    r.setComment(rs.getString("comment"));
                    r.setParentReviewId(null);
                    r.setLikeCount(rs.getInt("like_count"));
                    r.setCreatedAt(rs.getTimestamp("created_at"));
                    r.setImageUrl(rs.getString("image_url"));
                    r.setUsername(rs.getString("username"));
                    r.setUserRole(rs.getString("role"));
                    list.add(r);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi ReviewDAO.findRootByProductIdWithPagination: " + e.getMessage());
        }
        return list;
    }

    public void addReview(int userId, int productId, int rating, String comment, Integer parentReviewId, String imageUrl) {
        String sql = "INSERT INTO Reviews (user_id, product_id, rating, comment, parent_review_id, image_url) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, productId);
            ps.setInt(3, rating);
            ps.setString(4, comment);
            if (parentReviewId == null) {
                ps.setNull(5, java.sql.Types.INTEGER);
            } else {
                ps.setInt(5, parentReviewId);
            }
            ps.setString(6, imageUrl);
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("Lỗi ReviewDAO.addReview: " + e.getMessage());
        }
    }

    public void increaseLike(int reviewId) {
        String sql = "UPDATE Reviews SET like_count = like_count + 1 WHERE review_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, reviewId);
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("Lỗi ReviewDAO.increaseLike: " + e.getMessage());
        }
    }

    public List<Review> findAll() {
        List<Review> list = new ArrayList<>();
        String sql = "SELECT r.*, u.username, u.role, p.name AS product_name "
                + "FROM Reviews r "
                + "JOIN Users u ON r.user_id = u.user_id "
                + "LEFT JOIN Products p ON r.product_id = p.product_id "
                + "ORDER BY r.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Review r = new Review();
                    r.setReviewId(rs.getInt("review_id"));
                    r.setUserId(rs.getInt("user_id"));
                    r.setProductId(rs.getInt("product_id"));
                    r.setRating(rs.getInt("rating"));
                    r.setComment(rs.getString("comment"));
                    int parentId = rs.getInt("parent_review_id");
                    if (rs.wasNull()) {
                        r.setParentReviewId(null);
                    } else {
                        r.setParentReviewId(parentId);
                    }
                    r.setLikeCount(rs.getInt("like_count"));
                    r.setCreatedAt(rs.getTimestamp("created_at"));
                    r.setImageUrl(rs.getString("image_url"));
                    r.setUsername(rs.getString("username"));
                    r.setUserRole(rs.getString("role"));
                    r.setProductName(rs.getString("product_name"));
                    list.add(r);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi ReviewDAO.findAll: " + e.getMessage());
        }
        return list;
    }

    public List<Review> findAllRootOnly() {
        List<Review> list = new ArrayList<>();
        String sql = "SELECT r.*, u.username, u.role, p.name AS product_name, "
                + "(SELECT COUNT(*) FROM Reviews r2 WHERE r2.parent_review_id = r.review_id) AS reply_count, "
                + "CASE WHEN EXISTS ("
                + "    SELECT 1 FROM Reviews r4 "
                + "    JOIN Users u4 ON r4.user_id = u4.user_id "
                + "    WHERE (r4.parent_review_id = r.review_id "
                + "           OR r4.parent_review_id IN (SELECT r5.review_id FROM Reviews r5 WHERE r5.parent_review_id = r.review_id) "
                + "           OR r4.parent_review_id IN (SELECT r6.review_id FROM Reviews r6 WHERE r6.parent_review_id IN (SELECT r7.review_id FROM Reviews r7 WHERE r7.parent_review_id = r.review_id))) "
                + "    AND u4.role = 'ADMIN'"
                + ") AND EXISTS ("
                + "    SELECT 1 FROM Reviews r3 "
                + "    JOIN Users u3 ON r3.user_id = u3.user_id "
                + "    WHERE (r3.parent_review_id = r.review_id "
                + "           OR r3.parent_review_id IN (SELECT r5.review_id FROM Reviews r5 WHERE r5.parent_review_id = r.review_id) "
                + "           OR r3.parent_review_id IN (SELECT r6.review_id FROM Reviews r6 WHERE r6.parent_review_id IN (SELECT r7.review_id FROM Reviews r7 WHERE r7.parent_review_id = r.review_id))) "
                + "    AND u3.role != 'ADMIN' "
                + "    AND r3.created_at > ("
                + "        SELECT MAX(r4.created_at) FROM Reviews r4 "
                + "        JOIN Users u4 ON r4.user_id = u4.user_id "
                + "        WHERE (r4.parent_review_id = r.review_id "
                + "               OR r4.parent_review_id IN (SELECT r5.review_id FROM Reviews r5 WHERE r5.parent_review_id = r.review_id) "
                + "               OR r4.parent_review_id IN (SELECT r6.review_id FROM Reviews r6 WHERE r6.parent_review_id IN (SELECT r7.review_id FROM Reviews r7 WHERE r7.parent_review_id = r.review_id))) "
                + "        AND u4.role = 'ADMIN'"
                + "    )"
                + ") THEN 1 ELSE 0 END AS has_new_reply "
                + "FROM Reviews r "
                + "JOIN Users u ON r.user_id = u.user_id "
                + "LEFT JOIN Products p ON r.product_id = p.product_id "
                + "WHERE r.parent_review_id IS NULL "
                + "ORDER BY r.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Review r = new Review();
                    r.setReviewId(rs.getInt("review_id"));
                    r.setUserId(rs.getInt("user_id"));
                    r.setProductId(rs.getInt("product_id"));
                    r.setRating(rs.getInt("rating"));
                    r.setComment(rs.getString("comment"));
                    r.setParentReviewId(null);
                    r.setLikeCount(rs.getInt("like_count"));
                    r.setCreatedAt(rs.getTimestamp("created_at"));
                    r.setImageUrl(rs.getString("image_url"));
                    r.setUsername(rs.getString("username"));
                    r.setUserRole(rs.getString("role"));
                    r.setProductName(rs.getString("product_name"));
                    r.setReplyCount(rs.getInt("reply_count"));
                    r.setHasNewReply(rs.getInt("has_new_reply") == 1);
                    list.add(r);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi ReviewDAO.findAllRootOnly: " + e.getMessage());
        }
        return list;
    }

    public List<Review> findAllRootOnlyFiltered(Integer productId) {
        List<Review> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT r.*, u.username, u.role, p.name AS product_name, ");
        sql.append("(SELECT COUNT(*) FROM Reviews r2 WHERE r2.parent_review_id = r.review_id) AS reply_count, ");
        sql.append("CASE WHEN EXISTS (");
        sql.append("    SELECT 1 FROM Reviews r4 ");
        sql.append("    JOIN Users u4 ON r4.user_id = u4.user_id ");
        sql.append("    WHERE (r4.parent_review_id = r.review_id ");
        sql.append("           OR r4.parent_review_id IN (SELECT r5.review_id FROM Reviews r5 WHERE r5.parent_review_id = r.review_id) ");
        sql.append("           OR r4.parent_review_id IN (SELECT r6.review_id FROM Reviews r6 WHERE r6.parent_review_id IN (SELECT r7.review_id FROM Reviews r7 WHERE r7.parent_review_id = r.review_id))) ");
        sql.append("    AND u4.role = 'ADMIN'");
        sql.append(") AND EXISTS (");
        sql.append("    SELECT 1 FROM Reviews r3 ");
        sql.append("    JOIN Users u3 ON r3.user_id = u3.user_id ");
        sql.append("    WHERE (r3.parent_review_id = r.review_id ");
        sql.append("           OR r3.parent_review_id IN (SELECT r5.review_id FROM Reviews r5 WHERE r5.parent_review_id = r.review_id) ");
        sql.append("           OR r3.parent_review_id IN (SELECT r6.review_id FROM Reviews r6 WHERE r6.parent_review_id IN (SELECT r7.review_id FROM Reviews r7 WHERE r7.parent_review_id = r.review_id))) ");
        sql.append("    AND u3.role != 'ADMIN' ");
        sql.append("    AND r3.created_at > (");
        sql.append("        SELECT MAX(r4.created_at) FROM Reviews r4 ");
        sql.append("        JOIN Users u4 ON r4.user_id = u4.user_id ");
        sql.append("        WHERE (r4.parent_review_id = r.review_id ");
        sql.append("               OR r4.parent_review_id IN (SELECT r5.review_id FROM Reviews r5 WHERE r5.parent_review_id = r.review_id) ");
        sql.append("               OR r4.parent_review_id IN (SELECT r6.review_id FROM Reviews r6 WHERE r6.parent_review_id IN (SELECT r7.review_id FROM Reviews r7 WHERE r7.parent_review_id = r.review_id))) ");
        sql.append("        AND u4.role = 'ADMIN'");
        sql.append("    )");
        sql.append(") THEN 1 ELSE 0 END AS has_new_reply ");
        sql.append("FROM Reviews r ");
        sql.append("JOIN Users u ON r.user_id = u.user_id ");
        sql.append("LEFT JOIN Products p ON r.product_id = p.product_id ");
        sql.append("WHERE r.parent_review_id IS NULL ");
        if (productId != null) {
            sql.append("AND r.product_id = ? ");
        }
        sql.append("ORDER BY r.created_at DESC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            if (productId != null) {
                ps.setInt(1, productId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Review r = new Review();
                    r.setReviewId(rs.getInt("review_id"));
                    r.setUserId(rs.getInt("user_id"));
                    r.setProductId(rs.getInt("product_id"));
                    r.setRating(rs.getInt("rating"));
                    r.setComment(rs.getString("comment"));
                    r.setParentReviewId(null);
                    r.setLikeCount(rs.getInt("like_count"));
                    r.setCreatedAt(rs.getTimestamp("created_at"));
                    r.setImageUrl(rs.getString("image_url"));
                    r.setUsername(rs.getString("username"));
                    r.setUserRole(rs.getString("role"));
                    r.setProductName(rs.getString("product_name"));
                    r.setReplyCount(rs.getInt("reply_count"));
                    r.setHasNewReply(rs.getInt("has_new_reply") == 1);
                    list.add(r);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi ReviewDAO.findAllRootOnlyFiltered: " + e.getMessage());
        }
        return list;
    }

    public Review findById(int reviewId) {
        String sql = "SELECT r.*, u.username, u.role, p.name AS product_name "
                + "FROM Reviews r "
                + "JOIN Users u ON r.user_id = u.user_id "
                + "LEFT JOIN Products p ON r.product_id = p.product_id "
                + "WHERE r.review_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, reviewId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Review r = new Review();
                    r.setReviewId(rs.getInt("review_id"));
                    r.setUserId(rs.getInt("user_id"));
                    r.setProductId(rs.getInt("product_id"));
                    r.setRating(rs.getInt("rating"));
                    r.setComment(rs.getString("comment"));
                    int parentId = rs.getInt("parent_review_id");
                    if (rs.wasNull()) {
                        r.setParentReviewId(null);
                    } else {
                        r.setParentReviewId(parentId);
                    }
                    r.setLikeCount(rs.getInt("like_count"));
                    r.setCreatedAt(rs.getTimestamp("created_at"));
                    r.setImageUrl(rs.getString("image_url"));
                    r.setUsername(rs.getString("username"));
                    r.setUserRole(rs.getString("role"));
                    r.setProductName(rs.getString("product_name"));
                    return r;
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi ReviewDAO.findById: " + e.getMessage());
        }
        return null;
    }

    public List<Review> findRepliesByReviewId(int reviewId) {
        List<Review> list = new ArrayList<>();
        // Tìm tất cả replies lồng nhau (nested replies) của review gốc
        
        String sql = "WITH ReplyTree AS ("
                + "    SELECT r.review_id, r.parent_review_id, r.user_id, r.product_id, r.rating, "
                + "           r.comment, r.like_count, r.created_at, 0 AS level "
                + "    FROM Reviews r "
                + "    WHERE r.parent_review_id = ? "
                + "    UNION ALL "
                + "    SELECT r.review_id, r.parent_review_id, r.user_id, r.product_id, r.rating, "
                + "           r.comment, r.like_count, r.created_at, rt.level + 1 "
                + "    FROM Reviews r "
                + "    INNER JOIN ReplyTree rt ON r.parent_review_id = rt.review_id "
                + ") "
                + "SELECT rt.*, u.username, u.role "
                + "FROM ReplyTree rt "
                + "JOIN Users u ON rt.user_id = u.user_id "
                + "ORDER BY rt.created_at ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, reviewId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Review r = new Review();
                    r.setReviewId(rs.getInt("review_id"));
                    r.setUserId(rs.getInt("user_id"));
                    r.setProductId(rs.getInt("product_id"));
                    r.setRating(rs.getInt("rating"));
                    r.setComment(rs.getString("comment"));
                    int parentId = rs.getInt("parent_review_id");
                    if (rs.wasNull()) {
                        r.setParentReviewId(null);
                    } else {
                        r.setParentReviewId(parentId);
                    }
                    r.setLikeCount(rs.getInt("like_count"));
                    r.setCreatedAt(rs.getTimestamp("created_at"));
                    r.setImageUrl(rs.getString("image_url"));
                    r.setUsername(rs.getString("username"));
                    r.setUserRole(rs.getString("role"));
                    list.add(r);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi ReviewDAO.findRepliesByReviewId: " + e.getMessage());
        }
        return list;
    }

    /**
     * Xóa review theo ID (xóa cả replies nhờ CASCADE trong DB nếu có,
     * hoặc xóa thủ công toàn bộ replies trước).
     */
    public boolean deleteById(int reviewId) {
        // Xóa toàn bộ replies của review này trước (dùng CTE recursive nếu muốn,
        // ở đây đơn giản xóa theo parent_review_id đệ quy bằng 2 lần delete)
        String sqlDeleteReplies = "WITH ReplyTree AS ("
                + "  SELECT review_id FROM Reviews WHERE parent_review_id = ?"
                + "  UNION ALL"
                + "  SELECT r.review_id FROM Reviews r"
                + "  INNER JOIN ReplyTree rt ON r.parent_review_id = rt.review_id"
                + ")"
                + "DELETE FROM Reviews WHERE review_id IN (SELECT review_id FROM ReplyTree)";
        String sqlDeleteSelf = "DELETE FROM Reviews WHERE review_id = ?";
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps1 = conn.prepareStatement(sqlDeleteReplies)) {
                ps1.setInt(1, reviewId);
                ps1.executeUpdate();
            }
            try (PreparedStatement ps2 = conn.prepareStatement(sqlDeleteSelf)) {
                ps2.setInt(1, reviewId);
                return ps2.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            System.err.println("Lỗi ReviewDAO.deleteById: " + e.getMessage());
            return false;
        }
    }
}



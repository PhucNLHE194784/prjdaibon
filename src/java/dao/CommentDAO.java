package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Comment;

public class CommentDAO {

    public List<Comment> findByProductId(int productId) {
        List<Comment> list = new ArrayList<>();
        String sql = "SELECT c.*, u.username, u.role "
                + "FROM Comments c "
                + "JOIN Users u ON c.user_id = u.user_id "
                + "WHERE c.product_id = ? "
                + "ORDER BY c.created_at ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Comment c = new Comment();
                    c.setCommentId(rs.getInt("comment_id"));
                    c.setUserId(rs.getInt("user_id"));
                    c.setProductId(rs.getInt("product_id"));
                    c.setContent(rs.getString("content"));
                    int parentId = rs.getInt("parent_comment_id");
                    if (rs.wasNull()) {
                        c.setParentCommentId(null);
                    } else {
                        c.setParentCommentId(parentId);
                    }
                    c.setLikeCount(rs.getInt("like_count"));
                    c.setCreatedAt(rs.getTimestamp("created_at"));
                    c.setUsername(rs.getString("username"));
                    c.setUserRole(rs.getString("role"));
                    list.add(c);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi CommentDAO.findByProductId: " + e.getMessage());
        }
        return list;
    }

    // Đếm số comments gốc (không tính replies)
    public int countRootByProductId(int productId) {
        String sql = "SELECT COUNT(*) FROM Comments WHERE product_id = ? AND parent_comment_id IS NULL";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi CommentDAO.countRootByProductId: " + e.getMessage());
        }
        return 0;
    }

    // Lấy comments gốc với phân trang (chỉ lấy root comments, không lấy replies)
    public List<Comment> findRootByProductIdWithPagination(int productId, int page, int pageSize) {
        List<Comment> list = new ArrayList<>();
        int offset = (page - 1) * pageSize;
        String sql = "SELECT c.*, u.username, u.role "
                + "FROM Comments c "
                + "JOIN Users u ON c.user_id = u.user_id "
                + "WHERE c.product_id = ? AND c.parent_comment_id IS NULL "
                + "ORDER BY c.created_at DESC "
                + "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            ps.setInt(2, offset);
            ps.setInt(3, pageSize);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Comment c = new Comment();
                    c.setCommentId(rs.getInt("comment_id"));
                    c.setUserId(rs.getInt("user_id"));
                    c.setProductId(rs.getInt("product_id"));
                    c.setContent(rs.getString("content"));
                    c.setParentCommentId(null);
                    c.setLikeCount(rs.getInt("like_count"));
                    c.setCreatedAt(rs.getTimestamp("created_at"));
                    c.setUsername(rs.getString("username"));
                    c.setUserRole(rs.getString("role"));
                    list.add(c);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi CommentDAO.findRootByProductIdWithPagination: " + e.getMessage());
        }
        return list;
    }

    public void addComment(int userId, int productId, String content, Integer parentCommentId) {
        String sql = "INSERT INTO Comments (user_id, product_id, parent_comment_id, content) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, productId);
            if (parentCommentId == null) {
                ps.setNull(3, java.sql.Types.INTEGER);
            } else {
                ps.setInt(3, parentCommentId);
            }
            ps.setString(4, content);
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("Lỗi CommentDAO.addComment: " + e.getMessage());
        }
    }

    public void increaseLike(int commentId) {
        String sql = "UPDATE Comments SET like_count = like_count + 1 WHERE comment_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, commentId);
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("Lỗi CommentDAO.increaseLike: " + e.getMessage());
        }
    }

    public List<Comment> findAllRootOnly() {
        List<Comment> list = new ArrayList<>();
        String sql = "SELECT c.*, u.username, u.role, p.name AS product_name, "
                + "(SELECT COUNT(*) FROM Comments c2 WHERE c2.parent_comment_id = c.comment_id) AS reply_count, "
                + "CASE WHEN EXISTS ("
                + "    SELECT 1 FROM Comments c4 "
                + "    JOIN Users u4 ON c4.user_id = u4.user_id "
                + "    WHERE (c4.parent_comment_id = c.comment_id "
                + "           OR c4.parent_comment_id IN (SELECT c5.comment_id FROM Comments c5 WHERE c5.parent_comment_id = c.comment_id) "
                + "           OR c4.parent_comment_id IN (SELECT c6.comment_id FROM Comments c6 WHERE c6.parent_comment_id IN (SELECT c7.comment_id FROM Comments c7 WHERE c7.parent_comment_id = c.comment_id))) "
                + "    AND u4.role = 'ADMIN'"
                + ") AND EXISTS ("
                + "    SELECT 1 FROM Comments c3 "
                + "    JOIN Users u3 ON c3.user_id = u3.user_id "
                + "    WHERE (c3.parent_comment_id = c.comment_id "
                + "           OR c3.parent_comment_id IN (SELECT c5.comment_id FROM Comments c5 WHERE c5.parent_comment_id = c.comment_id) "
                + "           OR c3.parent_comment_id IN (SELECT c6.comment_id FROM Comments c6 WHERE c6.parent_comment_id IN (SELECT c7.comment_id FROM Comments c7 WHERE c7.parent_comment_id = c.comment_id))) "
                + "    AND u3.role != 'ADMIN' "
                + "    AND c3.created_at > ("
                + "        SELECT MAX(c4.created_at) FROM Comments c4 "
                + "        JOIN Users u4 ON c4.user_id = u4.user_id "
                + "        WHERE (c4.parent_comment_id = c.comment_id "
                + "               OR c4.parent_comment_id IN (SELECT c5.comment_id FROM Comments c5 WHERE c5.parent_comment_id = c.comment_id) "
                + "               OR c4.parent_comment_id IN (SELECT c6.comment_id FROM Comments c6 WHERE c6.parent_comment_id IN (SELECT c7.comment_id FROM Comments c7 WHERE c7.parent_comment_id = c.comment_id))) "
                + "        AND u4.role = 'ADMIN'"
                + "    )"
                + ") THEN 1 ELSE 0 END AS has_new_reply "
                + "FROM Comments c "
                + "JOIN Users u ON c.user_id = u.user_id "
                + "LEFT JOIN Products p ON c.product_id = p.product_id "
                + "WHERE c.parent_comment_id IS NULL "
                + "ORDER BY c.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Comment c = new Comment();
                    c.setCommentId(rs.getInt("comment_id"));
                    c.setUserId(rs.getInt("user_id"));
                    c.setProductId(rs.getInt("product_id"));
                    c.setContent(rs.getString("content"));
                    c.setParentCommentId(null);
                    c.setLikeCount(rs.getInt("like_count"));
                    c.setCreatedAt(rs.getTimestamp("created_at"));
                    c.setUsername(rs.getString("username"));
                    c.setUserRole(rs.getString("role"));
                    c.setProductName(rs.getString("product_name"));
                    c.setReplyCount(rs.getInt("reply_count"));
                    c.setHasNewReply(rs.getInt("has_new_reply") == 1);
                    list.add(c);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi CommentDAO.findAllRootOnly: " + e.getMessage());
        }
        return list;
    }

    public List<Comment> findAllRootOnlyFiltered(Integer productId) {
        List<Comment> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT c.*, u.username, u.role, p.name AS product_name, ");
        sql.append("(SELECT COUNT(*) FROM Comments c2 WHERE c2.parent_comment_id = c.comment_id) AS reply_count, ");
        sql.append("CASE WHEN EXISTS (");
        sql.append("    SELECT 1 FROM Comments c4 ");
        sql.append("    JOIN Users u4 ON c4.user_id = u4.user_id ");
        sql.append("    WHERE (c4.parent_comment_id = c.comment_id ");
        sql.append("           OR c4.parent_comment_id IN (SELECT c5.comment_id FROM Comments c5 WHERE c5.parent_comment_id = c.comment_id) ");
        sql.append("           OR c4.parent_comment_id IN (SELECT c6.comment_id FROM Comments c6 WHERE c6.parent_comment_id IN (SELECT c7.comment_id FROM Comments c7 WHERE c7.parent_comment_id = c.comment_id))) ");
        sql.append("    AND u4.role = 'ADMIN'");
        sql.append(") AND EXISTS (");
        sql.append("    SELECT 1 FROM Comments c3 ");
        sql.append("    JOIN Users u3 ON c3.user_id = u3.user_id ");
        sql.append("    WHERE (c3.parent_comment_id = c.comment_id ");
        sql.append("           OR c3.parent_comment_id IN (SELECT c5.comment_id FROM Comments c5 WHERE c5.parent_comment_id = c.comment_id) ");
        sql.append("           OR c3.parent_comment_id IN (SELECT c6.comment_id FROM Comments c6 WHERE c6.parent_comment_id IN (SELECT c7.comment_id FROM Comments c7 WHERE c7.parent_comment_id = c.comment_id))) ");
        sql.append("    AND u3.role != 'ADMIN' ");
        sql.append("    AND c3.created_at > (");
        sql.append("        SELECT MAX(c4.created_at) FROM Comments c4 ");
        sql.append("        JOIN Users u4 ON c4.user_id = u4.user_id ");
        sql.append("        WHERE (c4.parent_comment_id = c.comment_id ");
        sql.append("               OR c4.parent_comment_id IN (SELECT c5.comment_id FROM Comments c5 WHERE c5.parent_comment_id = c.comment_id) ");
        sql.append("               OR c4.parent_comment_id IN (SELECT c6.comment_id FROM Comments c6 WHERE c6.parent_comment_id IN (SELECT c7.comment_id FROM Comments c7 WHERE c7.parent_comment_id = c.comment_id))) ");
        sql.append("        AND u4.role = 'ADMIN'");
        sql.append("    )");
        sql.append(") THEN 1 ELSE 0 END AS has_new_reply ");
        sql.append("FROM Comments c ");
        sql.append("JOIN Users u ON c.user_id = u.user_id ");
        sql.append("LEFT JOIN Products p ON c.product_id = p.product_id ");
        sql.append("WHERE c.parent_comment_id IS NULL ");
        if (productId != null) {
            sql.append("AND c.product_id = ? ");
        }
        sql.append("ORDER BY c.created_at DESC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            if (productId != null) {
                ps.setInt(1, productId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Comment c = new Comment();
                    c.setCommentId(rs.getInt("comment_id"));
                    c.setUserId(rs.getInt("user_id"));
                    c.setProductId(rs.getInt("product_id"));
                    c.setContent(rs.getString("content"));
                    c.setParentCommentId(null);
                    c.setLikeCount(rs.getInt("like_count"));
                    c.setCreatedAt(rs.getTimestamp("created_at"));
                    c.setUsername(rs.getString("username"));
                    c.setUserRole(rs.getString("role"));
                    c.setProductName(rs.getString("product_name"));
                    c.setReplyCount(rs.getInt("reply_count"));
                    c.setHasNewReply(rs.getInt("has_new_reply") == 1);
                    list.add(c);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi CommentDAO.findAllRootOnlyFiltered: " + e.getMessage());
        }
        return list;
    }

    public Comment findById(int commentId) {
        String sql = "SELECT c.*, u.username, u.role, p.name AS product_name "
                + "FROM Comments c "
                + "JOIN Users u ON c.user_id = u.user_id "
                + "LEFT JOIN Products p ON c.product_id = p.product_id "
                + "WHERE c.comment_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, commentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Comment c = new Comment();
                    c.setCommentId(rs.getInt("comment_id"));
                    c.setUserId(rs.getInt("user_id"));
                    c.setProductId(rs.getInt("product_id"));
                    c.setContent(rs.getString("content"));
                    int parentId = rs.getInt("parent_comment_id");
                    if (rs.wasNull()) {
                        c.setParentCommentId(null);
                    } else {
                        c.setParentCommentId(parentId);
                    }
                    c.setLikeCount(rs.getInt("like_count"));
                    c.setCreatedAt(rs.getTimestamp("created_at"));
                    c.setUsername(rs.getString("username"));
                    c.setUserRole(rs.getString("role"));
                    c.setProductName(rs.getString("product_name"));
                    return c;
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi CommentDAO.findById: " + e.getMessage());
        }
        return null;
    }

    public List<Comment> findRepliesByCommentId(int commentId) {
        List<Comment> list = new ArrayList<>();
        // Tìm tất cả replies lồng nhau (nested replies) của comment gốc
        // Sử dụng recursive CTE để tìm tất cả con cháu
        String sql = "WITH ReplyTree AS ("
                + "    SELECT c.comment_id, c.parent_comment_id, c.user_id, c.product_id, "
                + "           c.content, c.like_count, c.created_at, 0 AS level "
                + "    FROM Comments c "
                + "    WHERE c.parent_comment_id = ? "
                + "    UNION ALL "
                + "    SELECT c.comment_id, c.parent_comment_id, c.user_id, c.product_id, "
                + "           c.content, c.like_count, c.created_at, rt.level + 1 "
                + "    FROM Comments c "
                + "    INNER JOIN ReplyTree rt ON c.parent_comment_id = rt.comment_id "
                + ") "
                + "SELECT rt.*, u.username, u.role "
                + "FROM ReplyTree rt "
                + "JOIN Users u ON rt.user_id = u.user_id "
                + "ORDER BY rt.created_at ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, commentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Comment c = new Comment();
                    c.setCommentId(rs.getInt("comment_id"));
                    c.setUserId(rs.getInt("user_id"));
                    c.setProductId(rs.getInt("product_id"));
                    c.setContent(rs.getString("content"));
                    int parentId = rs.getInt("parent_comment_id");
                    if (rs.wasNull()) {
                        c.setParentCommentId(null);
                    } else {
                        c.setParentCommentId(parentId);
                    }
                    c.setLikeCount(rs.getInt("like_count"));
                    c.setCreatedAt(rs.getTimestamp("created_at"));
                    c.setUsername(rs.getString("username"));
                    c.setUserRole(rs.getString("role"));
                    list.add(c);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi CommentDAO.findRepliesByCommentId: " + e.getMessage());
        }
        return list;
    }

    /**
     * Xóa bình luận theo ID (xóa cả replies nhờ đệ quy).
     */
    public boolean deleteById(int commentId) {
        String sqlDeleteReplies = "WITH ReplyTree AS ("
                + "  SELECT comment_id FROM Comments WHERE parent_comment_id = ?"
                + "  UNION ALL"
                + "  SELECT c.comment_id FROM Comments c"
                + "  INNER JOIN ReplyTree rt ON c.parent_comment_id = rt.comment_id"
                + ")"
                + "DELETE FROM Comments WHERE comment_id IN (SELECT comment_id FROM ReplyTree)";
        String sqlDeleteSelf = "DELETE FROM Comments WHERE comment_id = ?";
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps1 = conn.prepareStatement(sqlDeleteReplies)) {
                ps1.setInt(1, commentId);
                ps1.executeUpdate();
            }
            try (PreparedStatement ps2 = conn.prepareStatement(sqlDeleteSelf)) {
                ps2.setInt(1, commentId);
                return ps2.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            System.err.println("Lỗi CommentDAO.deleteById: " + e.getMessage());
            return false;
        }
    }
}




package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Message;
import model.User;

public class MessageDAO {

    public boolean add(Message msg) {
        String sql = "INSERT INTO Messages (sender_id, receiver_id, content) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, msg.getSenderId());
            ps.setInt(2, msg.getReceiverId());
            ps.setString(3, msg.getContent());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Lỗi MessageDAO.add: " + e.getMessage());
            return false;
        }
    }

    public List<Message> getChatHistory(int userId1, int userId2) {
        List<Message> list = new ArrayList<>();
        String sql = "SELECT m.*, u1.username AS sender_name, u2.username AS receiver_name " +
                     "FROM Messages m " +
                     "JOIN Users u1 ON m.sender_id = u1.user_id " +
                     "JOIN Users u2 ON m.receiver_id = u2.user_id " +
                     "WHERE (m.sender_id = ? AND m.receiver_id = ?) OR (m.sender_id = ? AND m.receiver_id = ?) " +
                     "ORDER BY m.created_at ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId1);
            ps.setInt(2, userId2);
            ps.setInt(3, userId2);
            ps.setInt(4, userId1);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Message m = new Message();
                    m.setMessageId(rs.getInt("message_id"));
                    m.setSenderId(rs.getInt("sender_id"));
                    m.setReceiverId(rs.getInt("receiver_id"));
                    m.setContent(rs.getString("content"));
                    m.setCreatedAt(rs.getTimestamp("created_at"));
                    m.setRead(rs.getBoolean("is_read"));
                    m.setSenderName(rs.getString("sender_name"));
                    m.setReceiverName(rs.getString("receiver_name"));
                    list.add(m);
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi MessageDAO.getChatHistory: " + e.getMessage());
        }
        return list;
    }

    public List<User> getChatPartnersOfAdmin() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT DISTINCT u.user_id, u.username, u.full_name, " +
                     "  (SELECT TOP 1 content FROM Messages WHERE (sender_id = u.user_id AND receiver_id = 1) OR (sender_id = 1 AND receiver_id = u.user_id) ORDER BY created_at DESC) AS email, " + // Reusing email field to store last message
                     "  (SELECT TOP 1 created_at FROM Messages WHERE (sender_id = u.user_id AND receiver_id = 1) OR (sender_id = 1 AND receiver_id = u.user_id) ORDER BY created_at DESC) AS created_at " + // Reusing created_at for sorting
                     "FROM Users u " +
                     "WHERE u.user_id IN ( " +
                     "    SELECT sender_id FROM Messages WHERE receiver_id = 1 " +
                     "    UNION " +
                     "    SELECT receiver_id FROM Messages WHERE sender_id = 1 " +
                     ") " +
                     "ORDER BY created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                User u = new User();
                u.setUserId(rs.getInt("user_id"));
                u.setUsername(rs.getString("username"));
                u.setFullName(rs.getString("full_name"));
                u.setEmail(rs.getString("email")); // Stores last message content
                u.setCreatedAt(rs.getTimestamp("created_at"));
                list.add(u);
            }
        } catch (SQLException e) {
            System.err.println("Lỗi MessageDAO.getChatPartnersOfAdmin: " + e.getMessage());
        }
        return list;
    }
}

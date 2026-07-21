package servlet;

import dao.MessageDAO;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Message;
import model.User;

@WebServlet(name = "ChatServlet", urlPatterns = {
    "/chat/history",
    "/chat/send"
})
public class ChatServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");
        
        if (currentUser == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        if ("/chat/history".equals(path)) {
            String partnerIdStr = request.getParameter("partnerId");
            int partnerId = 1; // Default to admin
            if (partnerIdStr != null && !partnerIdStr.isEmpty()) {
                try {
                    partnerId = Integer.parseInt(partnerIdStr);
                } catch (NumberFormatException e) {
                    System.err.println("Lỗi parse partner ID: " + e.getMessage());
                }
            }

            MessageDAO messageDAO = new MessageDAO();
            List<Message> history = messageDAO.getChatHistory(currentUser.getUserId(), partnerId);

            response.setContentType("application/json; charset=UTF-8");
            PrintWriter out = response.getWriter();
            out.print(buildJsonHistory(history));
            out.flush();
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");
        
        if (currentUser == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        if ("/chat/send".equals(path)) {
            request.setCharacterEncoding("UTF-8");
            String partnerIdStr = request.getParameter("partnerId");
            String content = request.getParameter("content");
            int partnerId = 1; // Default to admin
            if (partnerIdStr != null && !partnerIdStr.isEmpty()) {
                try {
                    partnerId = Integer.parseInt(partnerIdStr);
                } catch (NumberFormatException e) {
                    System.err.println("Lỗi parse partner ID: " + e.getMessage());
                }
            }

            response.setContentType("application/json; charset=UTF-8");
            PrintWriter out = response.getWriter();

            if (content != null && !content.trim().isEmpty()) {
                Message msg = new Message();
                msg.setSenderId(currentUser.getUserId());
                msg.setReceiverId(partnerId);
                msg.setContent(content.trim());

                MessageDAO messageDAO = new MessageDAO();
                boolean success = messageDAO.add(msg);

                out.print("{\"success\":" + success + "}");
                out.flush();
                return;
            }

            out.print("{\"success\":false,\"error\":\"empty content\"}");
            out.flush();
        }
    }

    private String buildJsonHistory(List<Message> history) {
        StringBuilder json = new StringBuilder("[");
        for (int i = 0; i < history.size(); i++) {
            Message m = history.get(i);
            json.append("{")
                .append("\"messageId\":").append(m.getMessageId()).append(",")
                .append("\"senderId\":").append(m.getSenderId()).append(",")
                .append("\"receiverId\":").append(m.getReceiverId()).append(",")
                .append("\"content\":\"").append(escapeJson(m.getContent())).append("\",")
                .append("\"createdAt\":\"").append(m.getCreatedAt()).append("\",")
                .append("\"senderName\":\"").append(escapeJson(m.getSenderName())).append("\",")
                .append("\"receiverName\":\"").append(escapeJson(m.getReceiverName())).append("\"")
                .append("}");
            if (i < history.size() - 1) {
                json.append(",");
            }
        }
        json.append("]");
        return json.toString();
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }
}

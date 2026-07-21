package servlet;

import dao.OrderDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Order;
import model.User;

@WebServlet(name = "ProfileServlet", urlPatterns = {
    "/profile",
    "/profile/order/action"
})
public class ProfileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");
        
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        OrderDAO orderDAO = new OrderDAO();
        List<Order> orders = orderDAO.findByUserId(currentUser.getUserId());
        request.setAttribute("orders", orders);
        
        request.getRequestDispatcher("/WEB-INF/views/profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");
        
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String orderIdStr = request.getParameter("orderId");
        String action = request.getParameter("action");

        try {
            int orderId = Integer.parseInt(orderIdStr);
            OrderDAO orderDAO = new OrderDAO();
            
            if ("confirmReceived".equals(action)) {
                orderDAO.updateStatus(orderId, "Đã nhận hàng");
            } else if ("reportError".equals(action)) {
                orderDAO.updateStatus(orderId, "Không nhận được đơn");
            }
        } catch (NumberFormatException e) {
            System.err.println("Lỗi parse orderId trong profile: " + e.getMessage());
        }

        response.sendRedirect(request.getContextPath() + "/profile");
    }
}

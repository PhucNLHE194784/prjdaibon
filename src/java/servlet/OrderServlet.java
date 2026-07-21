package servlet;

import dao.OrderDAO;
import dao.ProductDAO;
import java.io.IOException;
import java.math.BigDecimal;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.User;
import model.Product;

/**
 * Servlet xử lý đặt hàng:
 * - Đặt hàng sản phẩm (POST /order/submit)
 */
@WebServlet(name = "OrderServlet", urlPatterns = {"/order/submit"})
public class OrderServlet extends HttpServlet {

    /**
     * Xử lý POST request - Đặt hàng
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Kiểm tra đăng nhập
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // Lấy tham số từ request
        String productIdStr = request.getParameter("productId");
        String quantityStr = request.getParameter("quantity");
        String fullName = request.getParameter("fullName");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String paymentMethod = request.getParameter("paymentMethod");
        String orderType = request.getParameter("orderType");
        String installmentTerm = request.getParameter("installmentTerm");
        String installmentPrepay = request.getParameter("installmentPrepay");

        // Validate dữ liệu
        int productId;
        int quantity = 1;
        try {
            productId = Integer.parseInt(productIdStr);
            if (quantityStr != null && !quantityStr.isEmpty()) {
                quantity = Integer.parseInt(quantityStr);
                if (quantity < 1) quantity = 1;
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/products");
            return;
        }

        // Validate thông tin bắt buộc
        if (fullName == null || fullName.trim().isEmpty() ||
            phone == null || phone.trim().isEmpty() ||
            address == null || address.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/product?id=" + productId + "&orderError=missingInfo");
            return;
        }

        // Lấy thông tin sản phẩm để tính tổng giá
        ProductDAO productDAO = new ProductDAO();
        Product product = productDAO.findById(productId);
        if (product == null || product.getPrice() == null) {
            response.sendRedirect(request.getContextPath() + "/products");
            return;
        }

        // Tính tổng giá
        BigDecimal totalPrice = product.getPrice().multiply(new BigDecimal(quantity));

        // Lưu đơn hàng vào database
        OrderDAO orderDAO = new OrderDAO();
        boolean success;
        if ("installment".equals(orderType)) {
            String status = "Trả góp 0% (" + (installmentTerm != null ? installmentTerm : "6") + "T, trả trước " + (installmentPrepay != null ? installmentPrepay : "30") + "%)";
            success = orderDAO.addOrderWithStatus(currentUser.getUserId(), productId, quantity, totalPrice, status);
        } else {
            success = orderDAO.addOrder(currentUser.getUserId(), productId, quantity, totalPrice);
        }

        if (success) {
            // Đặt hàng thành công
            response.sendRedirect(request.getContextPath() + "/product?id=" + productId + "&orderSuccess=1");
        } else {
            // Đặt hàng thất bại
            response.sendRedirect(request.getContextPath() + "/product?id=" + productId + "&orderError=failed");
        }
    }
}


package servlet;

import dao.ProductDAO;
import dao.OrderDAO;
import dao.DiscountCodeDAO;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.CartItem;
import model.Product;
import model.User;
import model.Order;
import model.DiscountCode;

@WebServlet(name = "CartServlet", urlPatterns = {
    "/cart",
    "/cart/add",
    "/cart/update",
    "/cart/remove",
    "/cart/checkout"
})
public class CartServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        
        if ("/cart".equals(path)) {
            // View cart
            request.getRequestDispatcher("/WEB-INF/views/cart.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        HttpSession session = request.getSession();
        
        // Lấy hoặc tạo giỏ hàng trong session
        List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
        if (cart == null) {
            cart = new ArrayList<>();
            session.setAttribute("cart", cart);
        }
        
        if ("/cart/add".equals(path)) {
            String productIdStr = request.getParameter("productId");
            String quantityStr = request.getParameter("quantity");
            int qty = (quantityStr != null) ? Integer.parseInt(quantityStr) : 1;
            
            try {
                int productId = Integer.parseInt(productIdStr);
                ProductDAO productDAO = new ProductDAO();
                Product p = productDAO.findById(productId);
                
                if (p != null) {
                    // Check if already in cart
                    boolean found = false;
                    for (CartItem item : cart) {
                        if (item.getProduct().getProductId() == productId) {
                            item.setQuantity(item.getQuantity() + qty);
                            found = true;
                            break;
                        }
                    }
                    if (!found) {
                        cart.add(new CartItem(p, qty));
                    }
                }
            } catch (NumberFormatException e) {
                System.err.println("Lỗi parse ID sản phẩm trong giỏ: " + e.getMessage());
            }
            
            response.sendRedirect(request.getContextPath() + "/cart");
            
        } else if ("/cart/update".equals(path)) {
            String productIdStr = request.getParameter("productId");
            String quantityStr = request.getParameter("quantity");
            
            try {
                int productId = Integer.parseInt(productIdStr);
                int quantity = Integer.parseInt(quantityStr);
                
                if (quantity > 0) {
                    for (CartItem item : cart) {
                        if (item.getProduct().getProductId() == productId) {
                            item.setQuantity(quantity);
                            break;
                        }
                    }
                }
            } catch (NumberFormatException e) {
                System.err.println("Lỗi update giỏ hàng: " + e.getMessage());
            }
            
            response.sendRedirect(request.getContextPath() + "/cart");
            
        } else if ("/cart/remove".equals(path)) {
            String productIdStr = request.getParameter("productId");
            try {
                int productId = Integer.parseInt(productIdStr);
                cart.removeIf(item -> item.getProduct().getProductId() == productId);
            } catch (NumberFormatException e) {
                System.err.println("Lỗi xóa khỏi giỏ: " + e.getMessage());
            }
            
            response.sendRedirect(request.getContextPath() + "/cart");
            
        } else if ("/cart/checkout".equals(path)) {
            User currentUser = (User) session.getAttribute("currentUser");
            if (currentUser == null) {
                response.sendRedirect(request.getContextPath() + "/login");
                return;
            }
            
            String fullName = request.getParameter("fullName");
            String phone = request.getParameter("phone");
            String address = request.getParameter("address");
            String paymentMethod = request.getParameter("paymentMethod");
            String promoCode = request.getParameter("promoCode");
            
            if (fullName == null || fullName.trim().isEmpty() ||
                phone == null || phone.trim().isEmpty() ||
                address == null || address.trim().isEmpty() ||
                cart.isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/cart?error=missingInfo");
                return;
            }
            
            // Calculate base total price
            BigDecimal subtotal = BigDecimal.ZERO;
            for (CartItem item : cart) {
                subtotal = subtotal.add(item.getProduct().getPrice().multiply(new BigDecimal(item.getQuantity())));
            }
            
            // Apply promo code discount if valid
            BigDecimal discountAmount = BigDecimal.ZERO;
            if (promoCode != null && !promoCode.trim().isEmpty()) {
                DiscountCodeDAO dcDAO = new DiscountCodeDAO();
                DiscountCode dc = dcDAO.findByCode(promoCode);
                if (dc != null) {
                    BigDecimal percent = new BigDecimal(dc.getPercentDiscount()).divide(new BigDecimal(100));
                    discountAmount = subtotal.multiply(percent);
                    if (discountAmount.compareTo(dc.getMaxDiscount()) > 0) {
                        discountAmount = dc.getMaxDiscount();
                    }
                }
            }
            
            BigDecimal finalTotalPrice = subtotal.subtract(discountAmount);
            if (finalTotalPrice.compareTo(BigDecimal.ZERO) < 0) {
                finalTotalPrice = BigDecimal.ZERO;
            }
            
            // Setup Order
            Order order = new Order();
            order.setUserId(currentUser.getUserId());
            order.setCustomerName(fullName.trim());
            order.setCustomerPhone(phone.trim());
            order.setCustomerAddress(address.trim());
            order.setPaymentMethod(paymentMethod != null ? paymentMethod : "COD");
            order.setDiscountCode(promoCode != null && !promoCode.trim().isEmpty() ? promoCode.trim() : null);
            order.setDiscountAmount(discountAmount);
            order.setTotalPrice(finalTotalPrice);
            order.setStatus("Chờ xử lý"); // TGDD style status
            
            OrderDAO orderDAO = new OrderDAO();
            boolean success = orderDAO.createOrder(order, cart);
            
            if (success) {
                // Clear session cart
                cart.clear();
                response.sendRedirect(request.getContextPath() + "/profile?orderSuccess=1");
            } else {
                response.sendRedirect(request.getContextPath() + "/cart?error=failed");
            }
        }
    }
}

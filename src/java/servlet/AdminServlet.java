package servlet;

import dao.ProductDAO;
import dao.CategoryDAO;
import dao.ReviewDAO;
import dao.CommentDAO;
import dao.MessageDAO;
import dao.UserDAO;
import dao.OrderDAO;
import java.io.File;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import model.User;
import model.Product;
import model.Category;
import model.Review;
import model.Comment;
import model.Order;

@WebServlet(name = "AdminServlet", urlPatterns = {
    "/admin/home",
    "/admin/products",
    "/admin/products/action",
    "/admin/reviews",
    "/admin/reviews/view",
    "/admin/reviews/action",
    "/admin/orders",
    "/admin/orders/action",
    "/admin/users",
    "/admin/users/action",
    "/admin/chat"
})
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2, // 2MB
    maxFileSize = 1024 * 1024 * 10,      // 10MB
    maxRequestSize = 1024 * 1024 * 50     // 50MB
)
public class AdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!checkAdminPermission(request, response)) {
            return;
        }

        String path = request.getServletPath();
        
        if ("/admin/home".equals(path)) {
            handleAdminHome(request, response);
        } else if ("/admin/products".equals(path)) {
            handleAdminProducts(request, response);
        } else if ("/admin/reviews".equals(path)) {
            handleAdminReviews(request, response);
        } else if ("/admin/reviews/view".equals(path)) {
            handleAdminViewReplies(request, response);
        } else if ("/admin/orders".equals(path)) {
            handleAdminOrders(request, response);
        } else if ("/admin/users".equals(path)) {
            handleAdminUsers(request, response);
        } else if ("/admin/chat".equals(path)) {
            handleAdminChat(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!checkAdminPermission(request, response)) {
            return;
        }

        String path = request.getServletPath();
        
        if ("/admin/products/action".equals(path)) {
            handleAdminProductAction(request, response);
        } else if ("/admin/orders/action".equals(path)) {
            handleAdminOrderAction(request, response);
        } else if ("/admin/users/action".equals(path)) {
            handleAdminUserAction(request, response);
        } else if ("/admin/reviews/action".equals(path)) {
            handleAdminReviewAction(request, response);
        }
    }

    private boolean checkAdminPermission(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");
        
        if (currentUser == null || !"ADMIN".equalsIgnoreCase(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }
        return true;
    }

    /**
     * Thống kê Dashboard nâng cao
     */
    private void handleAdminHome(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        OrderDAO orderDAO = new OrderDAO();
        request.setAttribute("totalRevenue", orderDAO.getTotalRevenue());
        request.setAttribute("totalOrders", orderDAO.getTotalOrdersCount());
        request.setAttribute("totalUsers", orderDAO.getTotalUsersCount());
        request.setAttribute("totalProducts", orderDAO.getTotalProductsCount());
        
        List<Object[]> monthlyRev = orderDAO.getMonthlyRevenueLast6Months();
        request.setAttribute("monthlyRev", monthlyRev);
        
        List<Order> latestOrders = orderDAO.findAll();
        if (latestOrders.size() > 5) {
            latestOrders = latestOrders.subList(0, 5);
        }
        request.setAttribute("latestOrders", latestOrders);
        
        request.getRequestDispatcher("/WEB-INF/views/admin/home.jsp").forward(request, response);
    }

    private void handleAdminProducts(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        ProductDAO productDAO = new ProductDAO();
        CategoryDAO categoryDAO = new CategoryDAO();
        
        String categoryIdStr = request.getParameter("categoryId");
        Integer categoryId = null;
        if (categoryIdStr != null && !categoryIdStr.trim().isEmpty()) {
            try {
                categoryId = Integer.parseInt(categoryIdStr);
            } catch (NumberFormatException e) {
                categoryId = null;
            }
        }
        
        List<Product> products = productDAO.findAll(null, categoryId, null, null);
        List<Category> categories = categoryDAO.findAll();
        
        request.setAttribute("products", products);
        request.setAttribute("categories", categories);
        request.setAttribute("selectedCategoryId", categoryId);
        
        request.getRequestDispatcher("/WEB-INF/views/admin/products.jsp").forward(request, response);
    }

    private void handleAdminProductAction(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        ProductDAO productDAO = new ProductDAO();
        
        if ("add".equals(action)) {
            handleAddProduct(request, response, productDAO);
        } else if ("update".equals(action)) {
            handleUpdateProduct(request, response, productDAO);
        } else if ("delete".equals(action)) {
            handleDeleteProduct(request, response, productDAO);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/products?error=invalid_action");
        }
    }

    private void handleAddProduct(HttpServletRequest request, HttpServletResponse response, ProductDAO productDAO)
            throws IOException {
        Product product = new Product();
        product.setName(request.getParameter("name"));
        
        String priceStr = request.getParameter("price");
        if (priceStr != null && !priceStr.trim().isEmpty()) {
            try {
                product.setPrice(new BigDecimal(priceStr.replace(",", "")));
            } catch (NumberFormatException e) {
                response.sendRedirect(request.getContextPath() + "/admin/products?error=invalid_price");
                return;
            }
        }
        
        product.setDescription(request.getParameter("description"));
        
        // Nhận specs từ form
        product.setScreenSize(request.getParameter("screenSize"));
        product.setOs(request.getParameter("os"));
        product.setRearCamera(request.getParameter("rearCamera"));
        product.setFrontCamera(request.getParameter("frontCamera"));
        product.setCpu(request.getParameter("cpu"));
        product.setRam(request.getParameter("ram"));
        product.setRom(request.getParameter("rom"));
        product.setBattery(request.getParameter("battery"));
        
        String imageUrl = handleImageUpload(request, null);
        product.setImageUrl(imageUrl);
        
        String categoryIdStr = request.getParameter("categoryId");
        if (categoryIdStr != null && !categoryIdStr.trim().isEmpty()) {
            try {
                product.setCategoryId(Integer.parseInt(categoryIdStr));
            } catch (NumberFormatException e) {
                product.setCategoryId(null);
            }
        } else {
            product.setCategoryId(null);
        }
        
        productDAO.add(product);
        response.sendRedirect(request.getContextPath() + "/admin/products?success=added");
    }

    private void handleUpdateProduct(HttpServletRequest request, HttpServletResponse response, ProductDAO productDAO)
            throws IOException {
        String productIdStr = request.getParameter("productId");
        if (productIdStr == null) {
            response.sendRedirect(request.getContextPath() + "/admin/products?error=missing_id");
            return;
        }
        
        try {
            int productId = Integer.parseInt(productIdStr);
            Product product = productDAO.findById(productId);
            
            if (product == null) {
                response.sendRedirect(request.getContextPath() + "/admin/products?error=not_found");
                return;
            }
            
            product.setName(request.getParameter("name"));
            
            String priceStr = request.getParameter("price");
            if (priceStr != null && !priceStr.trim().isEmpty()) {
                try {
                    product.setPrice(new BigDecimal(priceStr.replace(",", "")));
                } catch (NumberFormatException e) {
                    response.sendRedirect(request.getContextPath() + "/admin/products?error=invalid_price");
                    return;
                }
            }
            
            product.setDescription(request.getParameter("description"));
            
            // Nhận specs mới từ form
            product.setScreenSize(request.getParameter("screenSize"));
            product.setOs(request.getParameter("os"));
            product.setRearCamera(request.getParameter("rearCamera"));
            product.setFrontCamera(request.getParameter("frontCamera"));
            product.setCpu(request.getParameter("cpu"));
            product.setRam(request.getParameter("ram"));
            product.setRom(request.getParameter("rom"));
            product.setBattery(request.getParameter("battery"));
            
            String imageUrl = handleImageUpload(request, product.getImageUrl());
            if (imageUrl != null && !imageUrl.isEmpty()) {
                product.setImageUrl(imageUrl);
            }
            
            String categoryIdStr = request.getParameter("categoryId");
            if (categoryIdStr != null && !categoryIdStr.trim().isEmpty()) {
                try {
                    product.setCategoryId(Integer.parseInt(categoryIdStr));
                } catch (NumberFormatException e) {
                    product.setCategoryId(null);
                }
            } else {
                product.setCategoryId(null);
            }
            
            productDAO.update(product);
            response.sendRedirect(request.getContextPath() + "/admin/products?success=updated");
            
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/products?error=invalid_id");
        }
    }

    private void handleDeleteProduct(HttpServletRequest request, HttpServletResponse response, ProductDAO productDAO)
            throws IOException {
        String productIdStr = request.getParameter("productId");
        if (productIdStr == null) {
            response.sendRedirect(request.getContextPath() + "/admin/products?error=missing_id");
            return;
        }
        
        try {
            int productId = Integer.parseInt(productIdStr);
            productDAO.delete(productId);
            response.sendRedirect(request.getContextPath() + "/admin/products?success=deleted");
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/products?error=invalid_id");
        }
    }

    private void handleAdminReviews(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        ReviewDAO reviewDAO = new ReviewDAO();
        CommentDAO commentDAO = new CommentDAO();
        ProductDAO productDAO = new ProductDAO();
        
        String productIdStr = request.getParameter("productId");
        Integer productId = null;
        if (productIdStr != null && !productIdStr.trim().isEmpty()) {
            try {
                productId = Integer.parseInt(productIdStr);
            } catch (NumberFormatException e) {
                // ignore
            }
        }
        
        List<Review> reviews = reviewDAO.findAllRootOnlyFiltered(productId);
        List<Comment> comments = commentDAO.findAllRootOnlyFiltered(productId);
        List<model.Product> products = productDAO.findAll(null, null, null, null);
        
        request.setAttribute("reviews", reviews);
        request.setAttribute("comments", comments);
        request.setAttribute("products", products);
        request.setAttribute("selectedProductId", productId);
        
        request.getRequestDispatcher("/WEB-INF/views/admin/reviews.jsp").forward(request, response);
    }

    private void handleAdminViewReplies(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String type = request.getParameter("type");
        String idStr = request.getParameter("id");
        
        if (type == null || idStr == null) {
            response.sendRedirect(request.getContextPath() + "/admin/reviews");
            return;
        }
        
        try {
            int id = Integer.parseInt(idStr);
            
            if ("review".equals(type)) {
                ReviewDAO reviewDAO = new ReviewDAO();
                Review review = reviewDAO.findById(id);
                
                if (review == null || review.getParentReviewId() != null) {
                    response.sendRedirect(request.getContextPath() + "/admin/reviews");
                    return;
                }
                
                List<Review> replies = reviewDAO.findRepliesByReviewId(id);
                request.setAttribute("review", review);
                request.setAttribute("replies", replies);
                request.setAttribute("type", "review");
                
            } else if ("comment".equals(type)) {
                CommentDAO commentDAO = new CommentDAO();
                Comment comment = commentDAO.findById(id);
                
                if (comment == null || comment.getParentCommentId() != null) {
                    response.sendRedirect(request.getContextPath() + "/admin/reviews");
                    return;
                }
                
                List<Comment> replies = commentDAO.findRepliesByCommentId(id);
                request.setAttribute("comment", comment);
                request.setAttribute("replies", replies);
                request.setAttribute("type", "comment");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/reviews");
                return;
            }
            
            request.getRequestDispatcher("/WEB-INF/views/admin/view-replies.jsp").forward(request, response);
            
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/reviews");
        }
    }

    private void handleAdminReviewAction(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        String type = request.getParameter("type");
        String idStr = request.getParameter("id");
        
        try {
            if (idStr != null && !idStr.isEmpty()) {
                int id = Integer.parseInt(idStr);
                if ("delete".equals(action)) {
                    if ("review".equals(type)) {
                        new dao.ReviewDAO().deleteById(id);
                    } else if ("comment".equals(type)) {
                        new dao.CommentDAO().deleteById(id);
                    }
                }
            }
        } catch (NumberFormatException e) {
            System.err.println("Lỗi parse ID review/comment: " + e.getMessage());
        }
        response.sendRedirect(request.getContextPath() + "/admin/reviews");
    }

    private String handleImageUpload(HttpServletRequest request, String existingImageUrl) {
        try {
            Part filePart = request.getPart("imageFile");
            
            if (filePart == null || filePart.getSize() == 0) {
                return existingImageUrl;
            }
            
            String fileName = filePart.getSubmittedFileName();
            if (fileName == null || fileName.isEmpty()) {
                return existingImageUrl;
            }
            
            String extension = "";
            int lastDot = fileName.lastIndexOf('.');
            if (lastDot > 0) {
                extension = fileName.substring(lastDot);
            }
            String uniqueFileName = UUID.randomUUID().toString() + extension;
            
            String uploadPath = getServletContext().getRealPath("/images");
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }
            
            String filePath = uploadPath + File.separator + uniqueFileName;
            filePart.write(filePath);
            
            // Persist to source directory to prevent loss on clean/rebuild
            try {
                File srcDir = new File(uploadDir.getParentFile().getParentFile().getParentFile(), "web" + File.separator + "images");
                if (srcDir.exists()) {
                    File srcFile = new File(srcDir, uniqueFileName);
                    java.nio.file.Files.copy(
                        java.nio.file.Paths.get(filePath), 
                        srcFile.toPath(), 
                        java.nio.file.StandardCopyOption.REPLACE_EXISTING
                    );
                }
            } catch (Exception ex) {
                System.err.println("Lỗi lưu dự phòng ảnh sản phẩm vào thư mục source: " + ex.getMessage());
            }
            
            return uniqueFileName;
            
        } catch (Exception e) {
            System.err.println("Lỗi upload file: " + e.getMessage());
            return existingImageUrl;
        }
    }

    private void handleAdminOrders(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        OrderDAO orderDAO = new OrderDAO();
        String startDate = request.getParameter("startDate");
        String endDate = request.getParameter("endDate");
        
        List<Order> orders = orderDAO.findAllFiltered(startDate, endDate);
        
        request.setAttribute("orders", orders);
        request.setAttribute("startDate", startDate);
        request.setAttribute("endDate", endDate);
        request.getRequestDispatcher("/WEB-INF/views/admin/orders.jsp").forward(request, response);
    }

    private void handleAdminUsers(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        UserDAO userDAO = new UserDAO();
        List<User> users = userDAO.findAll();
        request.setAttribute("users", users);
        request.getRequestDispatcher("/WEB-INF/views/admin/users.jsp").forward(request, response);
    }

    private void handleAdminOrderAction(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        String orderIdStr = request.getParameter("orderId");
        
        try {
            int orderId = Integer.parseInt(orderIdStr);
            OrderDAO orderDAO = new OrderDAO();
            
            if ("updateStatus".equals(action)) {
                String status = request.getParameter("status");
                orderDAO.updateStatus(orderId, status);
            } else if ("delete".equals(action)) {
                orderDAO.delete(orderId);
            }
        } catch (NumberFormatException e) {
            System.err.println("Lỗi parse order ID: " + e.getMessage());
        }
        
        response.sendRedirect(request.getContextPath() + "/admin/orders");
    }

    private void handleAdminUserAction(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        String userIdStr = request.getParameter("userId");
        
        try {
            int userId = Integer.parseInt(userIdStr);
            UserDAO userDAO = new UserDAO();
            
            if ("updateRole".equals(action)) {
                String role = request.getParameter("role");
                User u = userDAO.findById(userId);
                if (u != null) {
                    u.setRole(role);
                    userDAO.update(u);
                }
            } else if ("delete".equals(action)) {
                userDAO.delete(userId);
            } else if ("resetPassword".equals(action)) {
                String newPassword = request.getParameter("newPassword");
                if (newPassword != null && newPassword.trim().length() >= 4) {
                    userDAO.resetPassword(userId, newPassword.trim());
                }
            }
        } catch (NumberFormatException e) {
            System.err.println("Lỗi parse user ID: " + e.getMessage());
        }
        
        response.sendRedirect(request.getContextPath() + "/admin/users");
    }

    private void handleAdminChat(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        MessageDAO messageDAO = new MessageDAO();
        List<User> chatPartners = messageDAO.getChatPartnersOfAdmin();
        request.setAttribute("chatPartners", chatPartners);
        request.getRequestDispatcher("/WEB-INF/views/admin/chat.jsp").forward(request, response);
    }
}

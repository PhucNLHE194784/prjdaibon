package servlet;

import dao.ProductDAO;
import dao.CategoryDAO;
import dao.ReviewDAO;
import dao.CommentDAO;
import dao.OrderDAO;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Product;
import model.Category;
import model.Review;
import model.Comment;
import model.User;
import jakarta.servlet.http.HttpSession;

/**
 * Servlet xử lý các chức năng liên quan đến sản phẩm:
 * - Trang chủ (GET /home) - Hiển thị 8 sản phẩm nổi bật
 * - Danh sách sản phẩm (GET /products) - Hiển thị danh sách với tìm kiếm, lọc
 * - Chi tiết sản phẩm (GET /product) - Hiển thị thông tin chi tiết, đánh giá, bình luận
 */
@WebServlet(name = "ProductServlet", urlPatterns = {"/home", "/products", "/product", "/compare"})
public class ProductServlet extends HttpServlet {

    /**
     * Xử lý GET request
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        
        if ("/home".equals(path)) {
            handleHome(request, response);
        } else if ("/products".equals(path)) {
            handleProductList(request, response);
        } else if ("/product".equals(path)) {
            handleProductDetail(request, response);
        } else if ("/compare".equals(path)) {
            handleCompare(request, response);
        }
    }

    /**
     * Xử lý trang chủ - Hiển thị 8 sản phẩm nổi bật
     */
    private void handleHome(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        ProductDAO productDAO = new ProductDAO();
        List<Product> featuredProducts = productDAO.findTop8Featured();
        request.setAttribute("featuredProducts", featuredProducts);
        request.getRequestDispatcher("/WEB-INF/views/home.jsp").forward(request, response);
    }

    /**
     * Xử lý danh sách sản phẩm - Với tìm kiếm và lọc theo danh mục, giá
     */
    private void handleProductList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Lấy các tham số tìm kiếm và lọc
        String keyword = request.getParameter("q");
        String categoryIdStr = request.getParameter("category");
        String minPriceStr = request.getParameter("minPrice");
        String maxPriceStr = request.getParameter("maxPrice");
        String ram = request.getParameter("ram");
        String rom = request.getParameter("rom");
        String os = request.getParameter("os");
        String sort = request.getParameter("sort");

        // Parse categoryId
        Integer categoryId = null;
        if (categoryIdStr != null && !categoryIdStr.isEmpty()) {
            try {
                categoryId = Integer.parseInt(categoryIdStr);
            } catch (NumberFormatException e) {
                // ignore
            }
        }

        // Parse minPrice
        BigDecimal minPrice = null;
        if (minPriceStr != null && !minPriceStr.isEmpty()) {
            try {
                minPrice = new BigDecimal(minPriceStr);
            } catch (NumberFormatException e) {
                // ignore
            }
        }

        // Parse maxPrice
        BigDecimal maxPrice = null;
        if (maxPriceStr != null && !maxPriceStr.isEmpty()) {
            try {
                maxPrice = new BigDecimal(maxPriceStr);
            } catch (NumberFormatException e) {
                // ignore
            }
        }

        // Lấy dữ liệu từ database
        ProductDAO productDAO = new ProductDAO();
        CategoryDAO categoryDAO = new CategoryDAO();

        List<Product> products = productDAO.findAll(keyword, categoryId, minPrice, maxPrice, ram, rom, os, sort);
        List<Category> categories = categoryDAO.findAll();

        // Set attributes để truyền sang JSP
        request.setAttribute("products", products);
        request.setAttribute("categories", categories);
        request.setAttribute("q", keyword);
        request.setAttribute("selectedCategory", categoryId);
        request.setAttribute("minPrice", minPriceStr);
        request.setAttribute("maxPrice", maxPriceStr);

        request.getRequestDispatcher("/WEB-INF/views/product-list.jsp").forward(request, response);
    }

    /**
     * Xử lý chi tiết sản phẩm - Hiển thị thông tin, đánh giá, bình luận với phân trang
     */
    private void handleProductDetail(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        if (idStr == null) {
            response.sendRedirect(request.getContextPath() + "/products");
            return;
        }

        int id;
        try {
            id = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/products");
            return;
        }

        ProductDAO productDAO = new ProductDAO();
        ReviewDAO reviewDAO = new ReviewDAO();
        CommentDAO commentDAO = new CommentDAO();

        // Lấy thông tin sản phẩm
        Product product = productDAO.findById(id);
        if (product == null) {
            response.sendRedirect(request.getContextPath() + "/products");
            return;
        }

        // Lấy tất cả reviews (bao gồm replies) để hiển thị nested
        List<Review> allReviews = reviewDAO.findByProductId(id);
        
        // Phân trang cho reviews bằng java memory
        List<Review> rootReviewsAll = new java.util.ArrayList<>();
        if (allReviews != null) {
            for (Review r : allReviews) {
                if (r.getParentReviewId() == null) {
                    rootReviewsAll.add(r);
                }
            }
        }
        String reviewPageStr = request.getParameter("reviewPage");
        int reviewPage = 1;
        try {
            if (reviewPageStr != null) {
                reviewPage = Integer.parseInt(reviewPageStr);
                if (reviewPage < 1) reviewPage = 1;
            }
        } catch (NumberFormatException e) {
            reviewPage = 1;
        }
        int reviewPageSize = 3;
        int totalRootReviews = rootReviewsAll.size();
        int totalReviewPages = (int) Math.ceil((double) totalRootReviews / reviewPageSize);
        if (totalReviewPages < 1) totalReviewPages = 1;
        int fromIdx = (reviewPage - 1) * reviewPageSize;
        int toIdx = Math.min(fromIdx + reviewPageSize, totalRootReviews);
        List<Review> rootReviews = new java.util.ArrayList<>();
        if (fromIdx < totalRootReviews && fromIdx >= 0) {
            rootReviews = rootReviewsAll.subList(fromIdx, toIdx);
        }

        // Lấy tất cả comments (bao gồm replies) để hiển thị nested
        List<Comment> allComments = commentDAO.findByProductId(id);

        // Phân trang cho comments bằng java memory
        List<Comment> rootCommentsAll = new java.util.ArrayList<>();
        if (allComments != null) {
            for (Comment c : allComments) {
                if (c.getParentCommentId() == null) {
                    rootCommentsAll.add(c);
                }
            }
        }
        String commentPageStr = request.getParameter("commentPage");
        int commentPage = 1;
        try {
            if (commentPageStr != null) {
                commentPage = Integer.parseInt(commentPageStr);
                if (commentPage < 1) commentPage = 1;
            }
        } catch (NumberFormatException e) {
            commentPage = 1;
        }
        int commentPageSize = 3;
        int totalRootComments = rootCommentsAll.size();
        int totalCommentPages = (int) Math.ceil((double) totalRootComments / commentPageSize);
        if (totalCommentPages < 1) totalCommentPages = 1;
        int fromIdxC = (commentPage - 1) * commentPageSize;
        int toIdxC = Math.min(fromIdxC + commentPageSize, totalRootComments);
        List<Comment> rootComments = new java.util.ArrayList<>();
        if (fromIdxC < totalRootComments && fromIdxC >= 0) {
            rootComments = rootCommentsAll.subList(fromIdxC, toIdxC);
        }

        // Lấy 5 sản phẩm ngẫu nhiên (không bao gồm sản phẩm hiện tại)
        List<Product> randomProducts = productDAO.findRandom5(id);

        // Cờ hiển thị thông báo cảm ơn sau khi gửi đánh giá hoặc bình luận
        String reviewSuccess = request.getParameter("reviewSuccess");
        String commentSuccess = request.getParameter("commentSuccess");
        String error = request.getParameter("error");
        String orderSuccess = request.getParameter("orderSuccess");
        String orderError = request.getParameter("orderError");

        // Kiểm tra xem user đã mua sản phẩm chưa (chỉ cho user đã đăng nhập)
        // Nếu vừa đặt hàng thành công, cập nhật lại hasPurchased
        boolean hasPurchased = false;
        HttpSession session = request.getSession(false);
        if (session != null) {
            User currentUser = (User) session.getAttribute("currentUser");
            if (currentUser != null) {
                OrderDAO orderDAO = new OrderDAO();
                hasPurchased = orderDAO.hasUserPurchasedProduct(currentUser.getUserId(), id);
                // Nếu vừa đặt hàng thành công, cập nhật lại
                if ("1".equals(orderSuccess)) {
                    hasPurchased = true;
                }
            }
        }

        // Set attributes để truyền sang JSP
        request.setAttribute("product", product);
        request.setAttribute("reviews", allReviews);
        request.setAttribute("rootReviews", rootReviews);
        request.setAttribute("reviewPage", reviewPage);
        request.setAttribute("totalReviewPages", totalReviewPages);
        request.setAttribute("comments", allComments);
        request.setAttribute("rootComments", rootComments);
        request.setAttribute("commentPage", commentPage);
        request.setAttribute("totalCommentPages", totalCommentPages);
        request.setAttribute("randomProducts", randomProducts);
        request.setAttribute("reviewSuccess", "1".equals(reviewSuccess));
        request.setAttribute("commentSuccess", "1".equals(commentSuccess));
        request.setAttribute("hasPurchased", hasPurchased);
        request.setAttribute("error", error);
        
        request.getRequestDispatcher("/WEB-INF/views/product-detail.jsp").forward(request, response);
    }

    /**
     * Xử lý trang so sánh sản phẩm
     */
    private void handleCompare(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idsParam = request.getParameter("ids");
        List<Product> comparedProducts = new java.util.ArrayList<>();
        ProductDAO productDAO = new ProductDAO();
        if (idsParam != null && !idsParam.trim().isEmpty()) {
            String[] ids = idsParam.split(",");
            for (String idStr : ids) {
                try {
                    int id = Integer.parseInt(idStr.trim());
                    Product p = productDAO.findById(id);
                    if (p != null) {
                        comparedProducts.add(p);
                    }
                } catch (NumberFormatException e) {
                    // Bỏ qua ID không hợp lệ
                }
            }
        }
        request.setAttribute("comparedProducts", comparedProducts);
        request.getRequestDispatcher("/WEB-INF/views/compare.jsp").forward(request, response);
    }
}


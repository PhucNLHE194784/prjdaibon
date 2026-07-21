package servlet;

import dao.ReviewDAO;
import dao.CommentDAO;
import dao.OrderDAO;
import java.io.File;
import java.io.IOException;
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

/**
 * Servlet xử lý việc gửi đánh giá và bình luận:
 * - Gửi đánh giá (POST /review/submit) - Có thể kèm ảnh
 * - Gửi bình luận (POST /comment/submit)
 */
@WebServlet(name = "ReviewCommentServlet", urlPatterns = {"/review/submit", "/comment/submit"})
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2, // 2MB
    maxFileSize = 1024 * 1024 * 10,      // 10MB
    maxRequestSize = 1024 * 1024 * 50     // 50MB
)
public class ReviewCommentServlet extends HttpServlet {

    /**
     * Xử lý POST request
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        
        if ("/review/submit".equals(path)) {
            handleReviewSubmit(request, response);
        } else if ("/comment/submit".equals(path)) {
            handleCommentSubmit(request, response);
        }
    }

    /**
     * Xử lý gửi đánh giá sản phẩm
     */
    private void handleReviewSubmit(HttpServletRequest request, HttpServletResponse response)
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
        String ratingStr = request.getParameter("rating");
        String comment = request.getParameter("comment");
        String parentReviewIdStr = request.getParameter("parentReviewId");

        // Parse và validate dữ liệu
        int productId;
        int rating;
        Integer parentReviewId = null;
        try {
            productId = Integer.parseInt(productIdStr);
            rating = Integer.parseInt(ratingStr);
            if (parentReviewIdStr != null && !parentReviewIdStr.isEmpty()) {
                parentReviewId = Integer.parseInt(parentReviewIdStr);
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/products");
            return;
        }

        // Validate rating (1-5)
        if (rating < 1 || rating > 5) {
            rating = 5;
        }

        // Kiểm tra xem đây có phải là đánh giá gốc (không phải reply) không
        // Nếu là đánh giá gốc, cần kiểm tra user đã mua sản phẩm chưa
        if (parentReviewId == null) {
            OrderDAO orderDAO = new OrderDAO();
            boolean hasPurchased = orderDAO.hasUserPurchasedProduct(currentUser.getUserId(), productId);
            
            // Nếu chưa mua sản phẩm, không cho phép đánh giá
            if (!hasPurchased) {
                // Redirect về trang chi tiết với thông báo lỗi
                response.sendRedirect(request.getContextPath() + "/product?id=" + productId + "&error=notPurchased");
                return;
            }
        }

        // Xử lý upload file ảnh (nếu có)
        String imageUrl = handleImageUpload(request);

        // Lưu đánh giá vào database
        ReviewDAO reviewDAO = new ReviewDAO();
        reviewDAO.addReview(currentUser.getUserId(), productId, rating, comment, parentReviewId, imageUrl);

        // Redirect về trang phù hợp
        String fromAdmin = request.getParameter("fromAdmin");
        if ("true".equals(fromAdmin)) {
            // Nếu là từ trang admin, quay lại trang admin
            if (parentReviewId != null) {
                response.sendRedirect(request.getContextPath() + "/admin/reviews/view?type=review&id=" + parentReviewId + "&success=replied");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/reviews?success=replied");
            }
        } else {
            // Quay lại trang chi tiết sản phẩm với thông báo thành công
            response.sendRedirect(request.getContextPath() + "/product?id=" + productId + "&reviewSuccess=1");
        }
    }

    /**
     * Xử lý gửi bình luận
     */
    private void handleCommentSubmit(HttpServletRequest request, HttpServletResponse response)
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
        String content = request.getParameter("content");
        String parentIdStr = request.getParameter("parentCommentId");

        // Parse và validate dữ liệu
        int productId;
        Integer parentId = null;
        try {
            productId = Integer.parseInt(productIdStr);
            if (parentIdStr != null && !parentIdStr.isEmpty()) {
                parentId = Integer.parseInt(parentIdStr);
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/products");
            return;
        }

        // Validate nội dung bình luận
        if (content != null) {
            content = content.trim();
        }
        if (content == null || content.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/product?id=" + productId);
            return;
        }

        // Lưu bình luận vào database
        CommentDAO commentDAO = new CommentDAO();
        commentDAO.addComment(currentUser.getUserId(), productId, content, parentId);

        // Redirect về trang phù hợp
        String fromAdmin = request.getParameter("fromAdmin");
        if ("true".equals(fromAdmin)) {
            // Nếu là từ trang admin, quay lại trang admin
            if (parentId != null) {
                response.sendRedirect(request.getContextPath() + "/admin/reviews/view?type=comment&id=" + parentId + "&success=replied");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/reviews?success=replied");
            }
        } else {
            // Quay lại trang chi tiết sản phẩm với thông báo thành công
            response.sendRedirect(request.getContextPath() + "/product?id=" + productId + "&commentSuccess=1#comments");
        }
    }

    /**
     * Xử lý upload file ảnh cho đánh giá
     * @return Tên file đã lưu hoặc null nếu không có file
     */
    private String handleImageUpload(HttpServletRequest request) {
        try {
            Part filePart = request.getPart("reviewImageFile");
            
            // Nếu không có file được upload, trả về null
            if (filePart == null || filePart.getSize() == 0) {
                return null;
            }
            
            String fileName = filePart.getSubmittedFileName();
            if (fileName == null || fileName.isEmpty()) {
                return null;
            }
            
            // Tạo tên file unique để tránh trùng lặp
            String extension = "";
            int lastDot = fileName.lastIndexOf('.');
            if (lastDot > 0) {
                extension = fileName.substring(lastDot);
            }
            String uniqueFileName = UUID.randomUUID().toString() + extension;
            
            // Lấy đường dẫn thư mục images
            String uploadPath = getServletContext().getRealPath("/images");
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }
            
            // Lưu file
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
                System.err.println("Lỗi lưu dự phòng ảnh đánh giá vào thư mục source: " + ex.getMessage());
            }
            
            return uniqueFileName;
            
        } catch (Exception e) {
            System.err.println("Lỗi upload file review: " + e.getMessage());
            return null;
        }
    }
}


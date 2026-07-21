package servlet;

import dao.ReviewDAO;
import dao.CommentDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * Servlet xử lý chức năng like cho đánh giá và bình luận:
 * - Like đánh giá (POST /review/like)
 * - Like bình luận (POST /comment/like)
 */
@WebServlet(name = "LikeServlet", urlPatterns = {"/review/like", "/comment/like"})
public class LikeServlet extends HttpServlet {

    /**
     * Xử lý POST request
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        
        if ("/review/like".equals(path)) {
            handleReviewLike(request, response);
        } else if ("/comment/like".equals(path)) {
            handleCommentLike(request, response);
        }
    }

    /**
     * Xử lý like đánh giá
     */
    private void handleReviewLike(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String reviewIdStr = request.getParameter("reviewId");
        String productIdStr = request.getParameter("productId");

        // Parse và validate dữ liệu
        int reviewId;
        int productId;
        try {
            reviewId = Integer.parseInt(reviewIdStr);
            productId = Integer.parseInt(productIdStr);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        // Tăng số lượt like
        ReviewDAO dao = new ReviewDAO();
        dao.increaseLike(reviewId);

        // Quay lại trang chi tiết sản phẩm
        response.sendRedirect(request.getContextPath() + "/product?id=" + productId + "#comments");
    }

    /**
     * Xử lý like bình luận
     */
    private void handleCommentLike(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String commentIdStr = request.getParameter("commentId");
        String productIdStr = request.getParameter("productId");

        // Parse và validate dữ liệu
        int commentId;
        int productId;
        try {
            commentId = Integer.parseInt(commentIdStr);
            productId = Integer.parseInt(productIdStr);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        // Tăng số lượt like
        CommentDAO dao = new CommentDAO();
        dao.increaseLike(commentId);

        // Quay lại trang chi tiết sản phẩm
        response.sendRedirect(request.getContextPath() + "/product?id=" + productId + "#comments");
    }
}


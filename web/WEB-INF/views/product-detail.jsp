<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Product, model.Review, model.User, model.Comment" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Chi tiết sản phẩm - NovaTech</title>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/css/product-detail.css?v=2">
        <link rel="stylesheet" href="<%= request.getContextPath() %>/css/common.css?v=2">
    </head>
    <body>
        <%
            User currentUser = (User) session.getAttribute("currentUser");
            Product product = (Product) request.getAttribute("product");
            List<Review> allReviews = (List<Review>) request.getAttribute("reviews");
            List<Review> rootReviews = (List<Review>) request.getAttribute("rootReviews");
            Integer reviewPage = (Integer) request.getAttribute("reviewPage");
            Integer totalReviewPages = (Integer) request.getAttribute("totalReviewPages");
            List<Comment> allComments = (List<Comment>) request.getAttribute("comments");
            List<Comment> rootComments = (List<Comment>) request.getAttribute("rootComments");
            Integer commentPage = (Integer) request.getAttribute("commentPage");
            Integer totalCommentPages = (Integer) request.getAttribute("totalCommentPages");
            Boolean reviewSuccess = (Boolean) request.getAttribute("reviewSuccess");
            Boolean commentSuccess = (Boolean) request.getAttribute("commentSuccess");
            Boolean hasPurchased = (Boolean) request.getAttribute("hasPurchased");
            String error = (String) request.getAttribute("error");
            String orderSuccess = request.getParameter("orderSuccess");
            String orderError = request.getParameter("orderError");
            
            if (reviewPage == null) reviewPage = 1;
            if (totalReviewPages == null) totalReviewPages = 1;
            if (commentPage == null) commentPage = 1;
            if (totalCommentPages == null) totalCommentPages = 1;
            if (hasPurchased == null) hasPurchased = false;
        %>
        
        <%-- Toast Notifications --%>
        <% if ((reviewSuccess != null && reviewSuccess) || (commentSuccess != null && commentSuccess)) { %>
        <div class="toast-notification">
            <div class="toast-icon">✓</div>
            <div class="toast-message">Cảm ơn bạn đã gửi đánh giá/bình luận!</div>
        </div>
        <% } %>
        
        <% if (error != null && "notPurchased".equals(error)) { %>
        <div class="toast-notification" style="background: #e53935;">
            <div class="toast-icon">✗</div>
            <div class="toast-message">Bạn cần mua sản phẩm này trước khi có thể đánh giá.</div>
        </div>
        <% } %>
        
        <% if (orderSuccess != null && "1".equals(orderSuccess)) { %>
        <div class="toast-notification" style="background: #4caf50;">
            <div class="toast-icon">✓</div>
            <div class="toast-message">Gửi yêu cầu đặt hàng thành công!</div>
        </div>
        <% } %>
        
        <% if (orderError != null) { %>
        <div class="toast-notification" style="background: #e53935;">
            <div class="toast-icon">✗</div>
            <div class="toast-message">Đặt hàng thất bại. Vui lòng thử lại.</div>
        </div>
        <% } %>
        
        <jsp:include page="includes/header.jsp" />
        
        <div class="page">
            <div class="breadcrumb-bar">
                <a href="<%= request.getContextPath() %>/home">Trang chủ</a> &gt;
                <a href="<%= request.getContextPath() %>/products">Sản phẩm</a> &gt;
                <span><%= product != null ? product.getName() : "" %></span>
            </div>

            <div class="detail-main">
                <div class="card">
                    <div class="image-wrapper">
                        <% if (product != null && product.getImageUrl() != null && !product.getImageUrl().isEmpty()) { %>
                            <img src="<%= request.getContextPath() %>/images/<%= product.getImageUrl() %>" alt="<%= product.getName() %>" style="object-fit: contain; max-height: 350px; padding: 20px;">
                        <% } else { %>
                            <img src="https://via.placeholder.com/500x320?text=No+Image" alt="No image">
                        <% } %>
                    </div>
                </div>
                
                <div class="card">
                    <div class="title"><%= product != null ? product.getName() : "" %></div>
                    <div class="category"><%= product != null && product.getCategoryName() != null ? product.getCategoryName() : "" %></div>
                    <div class="price-row">
                        <div class="price">
                            <% if (product != null && product.getPrice() != null) { %>
                                <%= String.format("%,d", product.getPrice().intValue()) %> ₫
                            <% } %>
                        </div>
                        <div class="old-price">
                            <% if (product != null && product.getPrice() != null) { %>
                                <%= String.format("%,d", product.getPrice().multiply(new java.math.BigDecimal(1.15)).intValue()) %> ₫
                            <% } %>
                        </div>
                    </div>
                    <div class="rating">
                        <% if (product != null && product.getAverageRating() != null) { %>
                            ★ <%= String.format("%.1f", product.getAverageRating()) %> / 5
                        <% } else { %>
                            Chưa có đánh giá
                        <% } %>
                    </div>
                    
                    <div class="meta-row">
                        Miễn phí giao hàng toàn quốc • Hỗ trợ trả góp 0% • Bảo hành 12 tháng chính hãng
                    </div>
                    
                    <div class="desc" style="font-size:13.5px; line-height:1.6; color:#555; margin-bottom: 20px;"><%= product != null && product.getDescription() != null ? product.getDescription() : "" %></div>
                    
                    <!-- TGDD style spec button -->
                    <button type="button" class="btn-view-specs" id="btnViewSpecs" style="display: flex; margin-bottom: 24px;" onclick="openSpecsModal()">
                        <span style="font-size: 16px;">⚙</span> Xem cấu hình chi tiết
                    </button>
                    
                    <div class="buy-actions">
                        <% if (currentUser != null) { %>
                            <form method="post" action="<%= request.getContextPath() %>/cart/add" style="margin:0; display:inline;">
                                <input type="hidden" name="productId" value="<%= product != null ? product.getProductId() : 0 %>">
                                <input type="hidden" name="quantity" value="1">
                                <button type="submit" class="btn-primary" style="min-width: 160px; height: 48px;">MUA NGAY</button>
                            </form>
                            <button type="button" class="btn-secondary" onclick="openInstallmentModal()" style="min-width: 160px; height: 48px;">TRẢ GÓP 0%</button>
                        <% } else { %>
                            <a href="<%= request.getContextPath() %>/login" class="btn-primary" style="text-decoration: none; display: inline-flex; justify-content: center; align-items: center; text-align: center; min-width: 160px; height: 48px;">MUA NGAY</a>
                            <a href="<%= request.getContextPath() %>/login" class="btn-secondary" style="text-decoration: none; display: inline-flex; justify-content: center; align-items: center; text-align: center; min-width: 160px; height: 48px;">TRẢ GÓP 0%</a>
                        <% } %>
                        
                        <label class="compare-btn-checkbox" style="margin-top: 0; margin-left: 12px; display: inline-flex; align-items: center; cursor: pointer; user-select: none;">
                            <input type="checkbox" class="compare-checkbox" data-id="<%= product != null ? product.getProductId() : 0 %>" data-name="<%= product != null ? product.getName() : "" %>" data-img="<%= product != null && product.getImageUrl() != null ? product.getImageUrl() : "" %>">
                            So sánh sản phẩm
                        </label>
                    </div>
                </div>
            </div>

            <!-- Cam kết -->
            <div class="section-row">
                <div class="card">
                    <div class="section-title">CAM KẾT SẢN PHẨM</div>
                    <ul class="section-list">
                        <li>Miễn phí vận chuyển toàn quốc cho tất cả sản phẩm.</li>
                        <li>Bảo hành chính hãng 12 tháng, hỗ trợ đổi mới 15 ngày nếu có lỗi NSX.</li>
                        <li>Giá sản phẩm đã bao gồm thuế VAT đầy đủ.</li>
                        <li>Hỗ trợ duyệt nhanh hồ sơ trả góp 0% trực tuyến.</li>
                    </ul>
                </div>
                <div class="card">
                    <div class="section-title">ƯU ĐÃI TẠI NOVATECH</div>
                    <ul class="section-list">
                        <li>Tặng kèm củ sạc nhanh và ốp lưng cao cấp khi mua hàng.</li>
                        <li>Giảm thêm 500k khi thanh toán qua thẻ tín dụng liên kết.</li>
                        <li>Thu cũ trợ giá lên đến 2 Triệu đồng.</li>
                    </ul>
                </div>
            </div>

            <!-- Reviews & Comments Q&A -->
            <div class="card" id="comments" style="margin-top: 24px;">
                <div class="section-title">ĐÁNH GIÁ & HỎI ĐÁP SẢN PHẨM</div>
                
                <div class="rating-summary-box">
                    <div class="rating-average">
                        <div class="avg-score">
                            <% if (product != null && product.getAverageRating() != null) { %>
                                <%= String.format("%.1f", product.getAverageRating()) %>
                            <% } else { %>
                                5.0
                            <% } %>
                        </div>
                        <div class="stars" style="color: #ffb300; font-size:18px;">★★★★★</div>
                        <%
                            int totalReviews = (allReviews != null) ? allReviews.size() : 0;
                            int[] starCounts = new int[6];
                            if (allReviews != null) {
                                for (Review r : allReviews) {
                                    if (r.getParentReviewId() == null) {
                                        starCounts[r.getRating()]++;
                                    }
                                }
                            }
                        %>
                        <div style="font-size:12px; color:var(--text-muted); margin-top:4px;"><%= totalReviews %> Đánh giá</div>
                        
                        <!-- Đánh giá button -->
                        <% if (currentUser != null) { %>
                            <% if (hasPurchased) { %>
                                <button type="button" class="btn-write-review" id="openReviewModalBtn" style="margin-top:12px;">Đánh giá sản phẩm</button>
                            <% } else { %>
                                <div style="margin-top: 10px; font-size: 11px; color: #d93025; font-weight:600;">Bạn cần mua sản phẩm này trước khi có thể đánh giá</div>
                            <% } %>
                        <% } else { %>
                            <div style="margin-top: 10px; font-size: 12px; color: #666;">
                                Bạn cần <a href="<%= request.getContextPath() %>/login" style="color: var(--primary); font-weight:600; text-decoration: underline;">đăng nhập</a> để đánh giá
                            </div>
                        <% } %>
                    </div>
                    <div class="rating-bars">
                        <%
                            for (int star = 5; star >= 1; star--) {
                                int count = starCounts[star];
                                int percent = (totalReviews > 0) ? (int) Math.round(count * 100.0 / totalReviews) : 0;
                        %>
                        <div class="rating-bar-row">
                            <div><%= star %> ★</div>
                            <div class="rating-bar-track">
                                <div class="rating-bar-fill" style="width: <%= percent %>%"></div>
                            </div>
                            <div class="rating-bar-count"><%= count %></div>
                        </div>
                        <% } %>
                    </div>
                </div>

                <% if (currentUser != null) { %>
                <form class="quick-comment-row" method="post" action="<%= request.getContextPath() %>/comment/submit" style="margin-top:20px;">
                    <div class="quick-comment-input-wrapper">
                        <input type="hidden" name="productId" value="<%= product != null ? product.getProductId() : 0 %>">
                        <input type="text" id="quickCommentInput" name="content" class="quick-comment-input" maxlength="3000" placeholder="Hỏi đáp hoặc bình luận về cấu hình, khuyến mãi sản phẩm...">
                        <div class="quick-comment-count" id="quickCommentCount">0/3000</div>
                    </div>
                    <button type="submit" class="quick-comment-btn">Gửi câu hỏi</button>
                </form>
                <% } %>

                <%-- Review Modal --%>
                <% if (currentUser != null && (hasPurchased || "ADMIN".equalsIgnoreCase(currentUser.getRole()))) { %>
                <div class="rating-modal-backdrop" id="reviewModal" style="display: none;">
                    <div class="rating-modal">
                        <button type="button" class="rating-modal-close" id="closeReviewModal">&times;</button>
                        <div class="rating-modal-header">Đánh giá điện thoại</div>
                        <form class="review-form" method="post" action="<%= request.getContextPath() %>/review/submit" enctype="multipart/form-data">
                            <input type="hidden" name="productId" value="<%= product != null ? product.getProductId() : 0 %>">
                            <div class="rating-modal-body">
                                <div class="rating-modal-row">
                                    <label class="rating-modal-label">Độ hài lòng*</label>
                                    <select name="rating" class="order-form-select" style="width:100%; padding:8px; border-radius:4px; border:1px solid var(--border);">
                                        <option value="5">5 sao - Cực kỳ hài lòng</option>
                                        <option value="4">4 sao - Hài lòng</option>
                                        <option value="3">3 sao - Bình thường</option>
                                        <option value="2">2 sao - Không hài lòng</option>
                                        <option value="1">1 sao - Tệ</option>
                                    </select>
                                </div>
                                <div class="rating-modal-row">
                                    <label class="rating-modal-label">Ảnh đính kèm thực tế (tuỳ chọn)</label>
                                    <input type="file" name="reviewImageFile" accept="image/*">
                                </div>
                                <div class="rating-modal-row">
                                    <label class="rating-modal-label">Bình luận đánh giá chi tiết*</label>
                                    <textarea id="reviewComment" name="comment" rows="4" style="width:100%; padding:8px; border-radius:4px; border:1px solid var(--border);" placeholder="Bạn thấy máy dùng thế nào? Pin, màn hình, hiệu năng ra sao?"></textarea>
                                </div>
                            </div>
                            <div class="rating-modal-actions" style="margin-top:12px; text-align:right;">
                                <button type="submit" class="btn-send-comment">Gửi đánh giá ngay</button>
                            </div>
                        </form>
                    </div>
                </div>
                <% } %>

                <%-- Comments List --%>
                <div class="comment-list">
                    <% if (rootReviews != null) {
                        for (Review r : rootReviews) {
                            String name = r.getUsername() != null ? r.getUsername() : "Khách hàng";
                    %>
                        <div class="comment-item">
                            <div class="comment-header">
                                <span class="comment-author"><%= name %></span>
                                <span class="badge badge-star"><%= r.getRating() %> ★</span>
                                <span class="comment-time"><%= r.getCreatedAt() %></span>
                            </div>
                            <div class="comment-content">
                                <%= r.getComment() %>
                                <% if (r.getImageUrl() != null && !r.getImageUrl().trim().isEmpty()) { %>
                                    <div style="margin-top:10px;">
                                        <img src="<%= request.getContextPath() %>/images/<%= r.getImageUrl() %>" alt="Review Image" style="max-width:160px; max-height:160px; border-radius:6px; box-shadow:var(--shadow-sm);">
                                    </div>
                                <% } %>
                            </div>
                            <div class="comment-actions">
                                <button class="btn-action-like" onclick="likeReview(<%= r.getReviewId() %>, this)">👍 Hữu ích (<span class="like-count"><%= r.getLikeCount() %></span>)</button>
                                <button class="btn-action-reply" onclick="showReviewReplyBox(<%= r.getReviewId() %>, '<%= name %>')">💬 Trả lời</button>
                            </div>
                            
                            <!-- Nested Replies for Review -->
                            <%
                                if (allReviews != null) {
                                    for (Review rep : allReviews) {
                                        if (rep.getParentReviewId() != null && rep.getParentReviewId() == r.getReviewId()) {
                                            String rName = rep.getUsername() != null ? rep.getUsername() : "Thành viên";
                            %>
                                <div class="comment-reply">
                                    <div class="comment-header">
                                        <span class="comment-author"><%= rName %></span>
                                        <% if ("ADMIN".equalsIgnoreCase(rep.getUserRole())) { %>
                                            <span class="badge badge-admin">Quản trị viên</span>
                                        <% } %>
                                        <span class="comment-time"><%= rep.getCreatedAt() %></span>
                                    </div>
                                    <div class="comment-content"><%= rep.getComment() %></div>
                                </div>
                            <%
                                        }
                                    }
                                }
                            %>
                        </div>
                    <%
                        }
                    }
                    %>
                    
                    <%-- Comments Q&A --%>
                    <% if (rootComments != null) {
                        for (Comment c : rootComments) {
                            String name = c.getUsername() != null ? c.getUsername() : "Khách hàng";
                    %>
                        <div class="comment-item" style="border-left:3px solid var(--primary); padding-left:12px;">
                            <div class="comment-header">
                                <span class="comment-author" style="color:var(--primary);"><%= name %></span>
                                <span class="badge">Hỏi Đáp</span>
                                <span class="comment-time"><%= c.getCreatedAt() %></span>
                            </div>
                            <div class="comment-content"><%= c.getContent() %></div>
                            <div class="comment-actions">
                                <button class="btn-action-like" onclick="likeComment(<%= c.getCommentId() %>, this)">👍 Hữu ích (<span class="like-count"><%= c.getLikeCount() %></span>)</button>
                                <button class="btn-action-reply" onclick="showCommentReplyBox(<%= c.getCommentId() %>, '<%= name %>')">💬 Trả lời</button>
                            </div>

                            <!-- Nested Replies for Comment -->
                            <%
                                if (allComments != null) {
                                    for (Comment rep : allComments) {
                                        if (rep.getParentCommentId() != null && rep.getParentCommentId() == c.getCommentId()) {
                                            String repName = rep.getUsername() != null ? rep.getUsername() : "Thành viên";
                            %>
                                <div class="comment-reply">
                                    <div class="comment-header">
                                        <span class="comment-author"><%= repName %></span>
                                        <% if ("ADMIN".equalsIgnoreCase(rep.getUserRole())) { %>
                                            <span class="badge badge-admin">Quản trị viên</span>
                                        <% } %>
                                        <span class="comment-time"><%= rep.getCreatedAt() %></span>
                                    </div>
                                    <div class="comment-content"><%= rep.getContent() %></div>
                                </div>
                            <%
                                        }
                                    }
                                }
                            %>
                        </div>
                    <%
                        }
                    }
                    %>
                </div>
            </div>
        </div>

        <%-- Specs Modal drawer --%>
        <div class="specs-modal" id="specsModal">
            <div class="specs-modal-content">
                <div class="specs-modal-header">
                    <span>Thông số kỹ thuật chi tiết</span>
                    <span class="specs-modal-close" onclick="closeSpecsModal()">&times;</span>
                </div>
                <div class="specs-modal-body" id="specsModalBody">
                    <table class="specs-detail-table">
                        <tr class="specs-group-header">
                            <td colspan="2">Màn hình & Hệ điều hành</td>
                        </tr>
                        <tr>
                            <td class="spec-name">Kích thước màn hình</td>
                            <td class="spec-value"><%= product.getScreenSize() != null ? product.getScreenSize() : "-" %></td>
                        </tr>
                        <tr>
                            <td class="spec-name">Hệ điều hành</td>
                            <td class="spec-value"><%= product.getOs() != null ? product.getOs() : "-" %></td>
                        </tr>
                        <tr class="specs-group-header">
                            <td colspan="2">Camera & Vi xử lý</td>
                        </tr>
                        <tr>
                            <td class="spec-name">Camera sau</td>
                            <td class="spec-value"><%= product.getRearCamera() != null ? product.getRearCamera() : "-" %></td>
                        </tr>
                        <tr>
                            <td class="spec-name">Camera trước</td>
                            <td class="spec-value"><%= product.getFrontCamera() != null ? product.getFrontCamera() : "-" %></td>
                        </tr>
                        <tr>
                            <td class="spec-name">Vi xử lý (CPU)</td>
                            <td class="spec-value"><%= product.getCpu() != null ? product.getCpu() : "-" %></td>
                        </tr>
                        <tr class="specs-group-header">
                            <td colspan="2">Bộ nhớ & Pin</td>
                        </tr>
                        <tr>
                            <td class="spec-name">RAM</td>
                            <td class="spec-value"><%= product.getRam() != null ? product.getRam() : "-" %></td>
                        </tr>
                        <tr>
                            <td class="spec-name">Bộ nhớ trong (ROM)</td>
                            <td class="spec-value"><%= product.getRom() != null ? product.getRom() : "-" %></td>
                        </tr>
                        <tr>
                            <td class="spec-name">Dung lượng Pin & Sạc</td>
                            <td class="spec-value"><%= product.getBattery() != null ? product.getBattery() : "-" %></td>
                        </tr>
                    </table>
                </div>
            </div>
        </div>

        <%-- Modal Trả Góp --%>
        <div class="rating-modal-backdrop" id="installmentModal" style="display: none; align-items:center; justify-content:center;">
            <div class="rating-modal" style="max-width:480px; width:100%;">
                <button type="button" class="rating-modal-close" onclick="closeInstallmentModal()">&times;</button>
                <div class="rating-modal-header" style="border-bottom:1px solid var(--border); padding-bottom:10px;">Tính toán hồ sơ Trả Góp 0%</div>
                <div style="padding: 16px;">
                    <div style="margin-bottom:12px;">
                        <label style="font-size:12px; font-weight:600; display:block; margin-bottom:4px;">Tỷ lệ trả trước (%)</label>
                        <select id="installmentPrepayInput" onchange="updateInstallmentCalculator()" style="width:100%; padding:8px; border-radius:4px; border:1px solid var(--border);">
                            <option value="20">20%</option>
                            <option value="30" selected>30% (Khuyên dùng)</option>
                            <option value="40">40%</option>
                            <option value="50">50%</option>
                        </select>
                    </div>
                    <div style="margin-bottom:16px;">
                        <label style="font-size:12px; font-weight:600; display:block; margin-bottom:4px;">Kỳ hạn trả góp (tháng)</label>
                        <select id="installmentTermInput" onchange="updateInstallmentCalculator()" style="width:100%; padding:8px; border-radius:4px; border:1px solid var(--border);">
                            <option value="3">3 tháng</option>
                            <option value="6" selected>6 tháng</option>
                            <option value="9">9 tháng</option>
                            <option value="12">12 tháng</option>
                        </select>
                    </div>
                    <div style="background:#f8f9fa; border-radius:6px; padding:12px; font-size:13px; line-height:1.6; margin-bottom:16px;">
                        <div style="display:flex; justify-content:space-between;"><span>Trả trước:</span><strong id="insPrepayAmt"></strong></div>
                        <div style="display:flex; justify-content:space-between;"><span>Nợ còn lại:</span><strong id="insBalanceAmt"></strong></div>
                        <div style="display:flex; justify-content:space-between; border-top:1px solid var(--border); margin-top:8px; padding-top:8px; color:var(--secondary);"><span>Góp mỗi tháng:</span><strong id="insMonthlyAmt"></strong></div>
                    </div>
                    
                    <form method="post" action="<%= request.getContextPath() %>/cart/checkout" style="margin:0;">
                        <input type="hidden" name="fullName" value="${currentUser.fullName}">
                        <input type="hidden" name="phone" value="N/A">
                        <input type="hidden" name="address" value="Mua trả góp tại cửa hàng">
                        <input type="hidden" name="paymentMethod" value="Trả góp">
                        <input type="hidden" name="promoCode" value="">
                        
                        <!-- Simple checkout button for installment simulation -->
                        <button type="submit" class="btn-checkout-submit" style="width:100%; margin:0;">GỬI YÊU CẦU DUYỆT TRẢ GÓP</button>
                    </form>
                </div>
            </div>
        </div>

        <script>
            function openSpecsModal() {
                var modal = document.getElementById('specsModal');
                if (modal) modal.classList.add('show');
            }
            
            function closeSpecsModal() {
                var modal = document.getElementById('specsModal');
                if (modal) modal.classList.remove('show');
            }

            function openInstallmentModal() {
                var modal = document.getElementById('installmentModal');
                if (modal) {
                    modal.style.display = 'flex';
                    updateInstallmentCalculator();
                }
            }
            
            function closeInstallmentModal() {
                var modal = document.getElementById('installmentModal');
                if (modal) modal.style.display = 'none';
            }

            function updateInstallmentCalculator() {
                var price = <%= product != null && product.getPrice() != null ? product.getPrice().intValue() : 0 %>;
                var prepayPercent = parseInt(document.getElementById('installmentPrepayInput').value) || 30;
                var termMonths = parseInt(document.getElementById('installmentTermInput').value) || 6;
                
                var prepayAmt = Math.round(price * (prepayPercent / 100));
                var balanceAmt = price - prepayAmt;
                var monthlyAmt = Math.round(balanceAmt / termMonths);
                
                document.getElementById('insPrepayAmt').textContent = prepayAmt.toLocaleString('vi-VN') + ' ₫';
                document.getElementById('insBalanceAmt').textContent = balanceAmt.toLocaleString('vi-VN') + ' ₫';
                document.getElementById('insMonthlyAmt').textContent = monthlyAmt.toLocaleString('vi-VN') + ' ₫';
            }

            // Close modal when click outside
            window.onclick = function(event) {
                var instModal = document.getElementById('installmentModal');
                var specModal = document.getElementById('specsModal');
                if (event.target == instModal) closeInstallmentModal();
                if (event.target == specModal) closeSpecsModal();
            }

            // Review Modal open/close
            var rModal = document.getElementById('reviewModal');
            var openRBtn = document.getElementById('openReviewModalBtn');
            var closeRBtn = document.getElementById('closeReviewModal');
            if (openRBtn && rModal) {
                openRBtn.onclick = function() { rModal.style.display = 'flex'; }
            }
            if (closeRBtn && rModal) {
                closeRBtn.onclick = function() { rModal.style.display = 'none'; }
            }
            
            // JavaScript reply handlers
            function showCommentReplyBox(parentId, name) {
                var replyBox = document.getElementById("replyBox");
                var replyParentId = document.getElementById("replyParentId");
                var replyToLabel = document.getElementById("replyToLabel");
                
                if (replyBox && replyParentId && replyToLabel) {
                    replyParentId.value = parentId;
                    replyToLabel.textContent = "Trả lời bình luận của " + name;
                    
                    var modal = document.createElement("div");
                    modal.className = "rating-modal-backdrop";
                    modal.id = "tempReplyModal";
                    modal.style.display = "flex";
                    modal.onclick = function(e) {
                        if (e.target === modal) {
                            document.body.removeChild(modal);
                        }
                    };
                    
                    var inner = document.createElement("div");
                    inner.className = "rating-modal";
                    inner.style.maxWidth = "500px";
                    
                    var header = document.createElement("div");
                    header.className = "rating-modal-header";
                    header.innerHTML = `Trả lời bình luận của ${name} <span style="float:right; cursor:pointer;" onclick="document.body.removeChild(document.getElementById('tempReplyModal'))">&times;</span>`;
                    inner.appendChild(header);
                    
                    var body = document.createElement("div");
                    body.style.padding = "16px";
                    
                    var replyForm = document.getElementById("replyBox").querySelector("form").cloneNode(true);
                    replyForm.querySelector("#replyParentId").value = parentId;
                    replyForm.querySelector("#replyToLabel").textContent = "Nội dung trả lời:";
                    replyForm.style.display = "block";
                    body.appendChild(replyForm);
                    inner.appendChild(body);
                    modal.appendChild(inner);
                    document.body.appendChild(modal);
                }
            }

            function showReviewReplyBox(parentId, name) {
                var replyParentId = document.getElementById("replyReviewParentId");
                var replyToLabel = document.getElementById("replyReviewToLabel");
                
                if (replyParentId && replyToLabel) {
                    replyParentId.value = parentId;
                    
                    var modal = document.createElement("div");
                    modal.className = "rating-modal-backdrop";
                    modal.id = "tempReviewReplyModal";
                    modal.style.display = "flex";
                    modal.onclick = function(e) {
                        if (e.target === modal) {
                            document.body.removeChild(modal);
                        }
                    };
                    
                    var inner = document.createElement("div");
                    inner.className = "rating-modal";
                    inner.style.maxWidth = "500px";
                    
                    var header = document.createElement("div");
                    header.className = "rating-modal-header";
                    header.innerHTML = `Trả lời đánh giá của ${name} <span style="float:right; cursor:pointer;" onclick="document.body.removeChild(document.getElementById('tempReviewReplyModal'))">&times;</span>`;
                    inner.appendChild(header);
                    
                    var body = document.createElement("div");
                    body.style.padding = "16px";
                    
                    var replyForm = document.getElementById("replyReviewBox").querySelector("form").cloneNode(true);
                    replyForm.querySelector("#replyReviewParentId").value = parentId;
                    replyForm.querySelector("#replyReviewToLabel").textContent = "Nội dung trả lời:";
                    replyForm.style.display = "block";
                    body.appendChild(replyForm);
                    inner.appendChild(body);
                    modal.appendChild(inner);
                    document.body.appendChild(modal);
                }
            }
        </script>
        
        <script src="<%= request.getContextPath() %>/js/product-detail.js?v=2"></script>
    </body>
</html>

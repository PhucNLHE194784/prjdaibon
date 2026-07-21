<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="model.User, model.Review, model.Comment, model.Product" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Quản lý đánh giá - NovaTech</title>
        <style>
            * { box-sizing: border-box; }
            body {
                margin: 0;
                font-family: 'Inter', sans-serif;
                background: var(--background);
                min-height: 100vh;
                display: flex;
                flex-direction: column;
            }

            header {
                background: var(--surface);
                border-bottom: 1px solid var(--border);
                padding: 12px 40px;
                display: flex;
                align-items: center;
                justify-content: space-between;
                box-shadow: var(--shadow-sm);
            }
            .logo {
                display: flex;
                align-items: center;
                gap: 8px;
                font-weight: 700;
                font-size: 18px;
                color: var(--text-main);
                text-decoration: none;
            }
            .logo:hover {
                opacity: 0.9;
            }
            .logo-icon {
                width: 32px;
                height: 32px;
                border-radius: var(--radius-sm);
                background: linear-gradient(135deg, var(--primary), #8ab4f8);
                display: flex;
                align-items: center;
                justify-content: center;
                color: #ffffff;
                font-weight: bold;
            }
            .top-actions {
                display: flex;
                align-items: center;
                gap: 18px;
                font-size: 13px;
                color: var(--text-muted);
            }
            .top-actions a {
                color: var(--text-main);
                text-decoration: none;
                font-weight: 500;
            }
            .top-actions a:hover {
                color: var(--primary);
            }

            .admin-container {
                display: flex;
                flex: 1;
                margin-top: 0;
            }

            /* Sidebar menu */
            .sidebar {
                width: 260px;
                background: var(--surface);
                box-shadow: var(--shadow-sm);
                padding: 24px 0;
                min-height: calc(100vh - 60px);
                border-right: 1px solid var(--border);
            }
            .sidebar-title {
                padding: 0 24px 16px;
                font-size: 14px;
                font-weight: 700;
                color: var(--text-main);
                text-transform: uppercase;
                letter-spacing: 0.5px;
                border-bottom: 1px solid var(--border);
                margin-bottom: 16px;
            }
            .sidebar-menu {
                list-style: none;
                padding: 0;
                margin: 0;
            }
            .sidebar-menu-item {
                margin: 0;
            }
            .sidebar-menu-item a {
                display: block;
                padding: 12px 24px;
                color: var(--text-muted);
                text-decoration: none;
                font-size: 14px;
                font-weight: 500;
                transition: all 0.2s;
            }
            .sidebar-menu-item a:hover {
                background: var(--background);
                color: var(--primary);
            }
            .sidebar-menu-item.active a {
                background: rgba(26, 115, 232, 0.05);
                color: var(--primary);
                font-weight: 600;
                border-left: 4px solid var(--primary);
            }

            /* Main content */
            .main-content {
                flex: 1;
                padding: 24px 32px;
                background: var(--background);
            }
            .content-header {
                background: var(--surface);
                padding: 20px 24px;
                border-radius: var(--radius-md);
                box-shadow: var(--shadow-sm);
                border: 1px solid var(--border);
                margin-bottom: 20px;
            }
            .content-header h1 {
                margin: 0;
                font-size: 22px;
                font-weight: 800;
                color: var(--text-main);
            }
            .content-body {
                background: var(--surface);
                padding: 24px;
                border-radius: var(--radius-md);
                box-shadow: var(--shadow-sm);
                border: 1px solid var(--border);
            }
            .reviews-table {
                width: 100%;
                border-collapse: collapse;
            }
            .reviews-table th,
            .reviews-table td {
                padding: 14px;
                text-align: left;
                border-bottom: 1px solid var(--border);
            }
            .reviews-table th {
                background: var(--background);
                font-weight: 600;
                color: var(--text-main);
                font-size: 13px;
            }
            .reviews-table td {
                font-size: 14px;
                color: var(--text-muted);
            }
            .reviews-table tr:hover {
                background: rgba(26, 115, 232, 0.02);
            }
            .rating-stars {
                color: #ffb300;
                font-size: 14px;
            }
            .btn-action {
                padding: 6px 12px;
                border: 1px solid var(--border);
                border-radius: 999px;
                font-size: 12px;
                font-weight: 600;
                cursor: pointer;
                margin-right: 6px;
                transition: all 0.2s;
                background: var(--surface);
                color: var(--text-main);
            }
            .btn-reply:hover {
                color: var(--primary);
                border-color: var(--primary);
                background: rgba(26, 115, 232, 0.05);
            }
            .btn-view:hover {
                color: #2e7d32;
                border-color: #2e7d32;
                background: rgba(46, 125, 50, 0.05);
            }
            .btn-delete:hover {
                color: var(--secondary);
                border-color: var(--secondary);
                background: rgba(255, 61, 0, 0.05);
            }
            .replied-badge {
                display: inline-block;
                background: rgba(46, 125, 50, 0.1);
                color: #2e7d32;
                font-size: 11px;
                font-weight: 600;
                padding: 3px 8px;
                border-radius: 12px;
                margin-left: 6px;
            }
            .new-message-badge {
                display: inline-block;
                background: rgba(255, 61, 0, 0.1);
                color: var(--secondary);
                font-size: 11px;
                font-weight: 600;
                padding: 3px 8px;
                border-radius: 12px;
                margin-left: 6px;
                animation: pulse 2s infinite;
            }
            @keyframes pulse {
                0%, 100% {
                    opacity: 1;
                }
                50% {
                    opacity: 0.7;
                }
            }
            .comment-text {
                max-width: 400px;
                overflow: hidden;
                text-overflow: ellipsis;
                white-space: nowrap;
            }

            /* Modal trả lời */
            .modal-backdrop {
                position: fixed;
                inset: 0;
                background: rgba(0,0,0,0.5);
                backdrop-filter: blur(4px);
                display: none;
                align-items: center;
                justify-content: center;
                z-index: 1000;
            }
            .modal-backdrop.show {
                display: flex;
            }
            .modal {
                background: var(--surface);
                border-radius: var(--radius-md);
                box-shadow: var(--shadow-lg);
                border: 1px solid var(--border);
                width: 600px;
                max-width: 90%;
                max-height: 90vh;
                overflow-y: auto;
                animation: modalSlideIn 0.22s ease-out;
            }
            @keyframes modalSlideIn {
                from {
                    opacity: 0;
                    transform: translateY(-20px) scale(0.95);
                }
                to {
                    opacity: 1;
                    transform: translateY(0) scale(1);
                }
            }
            .modal-header {
                padding: 20px 24px;
                border-bottom: 1.5px solid var(--border);
                display: flex;
                justify-content: space-between;
                align-items: center;
            }
            .modal-header h2 {
                margin: 0;
                font-size: 18px;
                font-weight: 700;
                color: var(--text-main);
            }
            .modal-close {
                background: none;
                border: none;
                font-size: 24px;
                color: var(--text-muted);
                cursor: pointer;
                padding: 0;
                width: 32px;
                height: 32px;
                display: flex;
                align-items: center;
                justify-content: center;
                border-radius: 50%;
                transition: all 0.2s;
            }
            .modal-close:hover {
                background: var(--background);
                color: var(--text-main);
            }
            .modal-body {
                padding: 24px;
            }
            .review-info {
                background: var(--background);
                padding: 16px;
                border-radius: var(--radius-sm);
                border: 1px solid var(--border);
                margin-bottom: 20px;
            }
            .review-info-row {
                margin-bottom: 12px;
                font-size: 14px;
            }
            .review-info-row:last-child {
                margin-bottom: 0;
            }
            .review-info-label {
                font-weight: 600;
                color: var(--text-main);
                display: inline-block;
                min-width: 120px;
            }
            .review-info-value {
                color: var(--text-muted);
            }
            .form-group {
                margin-bottom: 20px;
            }
            .form-group label {
                display: block;
                margin-bottom: 6px;
                font-size: 13px;
                font-weight: 600;
                color: var(--text-main);
            }
            .form-group textarea {
                width: 100%;
                padding: 10px 12px;
                border: 1px solid var(--border);
                border-radius: var(--radius-sm);
                font-size: 14px;
                font-family: inherit;
                resize: vertical;
                min-height: 100px;
                background: var(--background);
                color: var(--text-main);
                outline: none;
                transition: border-color 0.2s;
            }
            .form-group textarea:focus {
                border-color: var(--primary);
                background: #ffffff;
            }
            .modal-footer {
                padding: 16px 24px;
                border-top: 1.5px solid var(--border);
                display: flex;
                justify-content: flex-end;
                gap: 12px;
            }
            .btn-modal {
                padding: 10px 20px;
                border: none;
                border-radius: 999px;
                font-size: 14px;
                font-weight: 600;
                cursor: pointer;
                transition: all 0.2s;
            }
            .btn-modal-cancel {
                background: var(--background);
                color: var(--text-main);
                border: 1px solid var(--border);
            }
            .btn-modal-cancel:hover {
                background: var(--border);
            }
            .btn-modal-submit {
                background: var(--primary);
                color: #ffffff;
                box-shadow: var(--shadow-sm);
            }
            .btn-modal-submit:hover {
                background: var(--primary-dark);
                box-shadow: var(--shadow-md);
            }
        </style>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/css/common.css?v=2">
    </head>
    <body>
        <%
            User currentUser = (User) session.getAttribute("currentUser");
            if (currentUser == null || !"ADMIN".equalsIgnoreCase(currentUser.getRole())) {
                response.sendRedirect(request.getContextPath() + "/login");
                return;
            }
            List<Review> reviews = (List<Review>) request.getAttribute("reviews");
            List<Comment> comments = (List<Comment>) request.getAttribute("comments");
            List<Product> products = (List<Product>) request.getAttribute("products");
            Integer selectedProductId = (Integer) request.getAttribute("selectedProductId");
            String success = request.getParameter("success");
        %>
        <header>
            <a href="<%= request.getContextPath() %>/home" class="logo">
                <div class="logo-icon">M</div>
                NovaTech
            </a>
            <div class="top-actions">
                <span>Quản Trị Viên</span>
                <span>|</span>
                <a href="<%= request.getContextPath() %>/home">Trang chủ</a>
                <span>|</span>
                <a href="<%= request.getContextPath() %>/logout">Đăng xuất</a>
            </div>
        </header>

        <div class="admin-container">
            <aside class="sidebar">
                <div class="sidebar-title">Trang quản lý</div>
                <ul class="sidebar-menu">
                    <li class="sidebar-menu-item">
                        <a href="<%= request.getContextPath() %>/admin/home">Trang chủ</a>
                    </li>
                    <li class="sidebar-menu-item">
                        <a href="<%= request.getContextPath() %>/admin/products">Quản lý sản phẩm</a>
                    </li>
                    <li class="sidebar-menu-item active">
                        <a href="<%= request.getContextPath() %>/admin/reviews">Quản lý đánh giá</a>
                    </li>
                    <li class="sidebar-menu-item">
                        <a href="<%= request.getContextPath() %>/admin/orders">Quản lý đơn hàng</a>
                    </li>
                    <li class="sidebar-menu-item">
                        <a href="<%= request.getContextPath() %>/admin/users">Quản lý tài khoản</a>
                    </li>
                </ul>
            </aside>

            <main class="main-content">
                <div class="content-header">
                    <h1>Quản lý đánh giá & bình luận</h1>
                </div>
                <div class="content-body">
                    <!-- Product Filter Form -->
                    <form method="GET" action="<%= request.getContextPath() %>/admin/reviews" class="product-filter-form" style="display: flex; gap: 16px; align-items: center; background: var(--surface); padding: 16px 24px; border-radius: var(--radius-md); box-shadow: var(--shadow-sm); border: 1px solid var(--border); margin-bottom: 20px; flex-wrap: wrap;">
                        <div class="filter-group" style="display: flex; align-items: center; gap: 8px;">
                            <label style="font-size: 13.5px; font-weight: 600; color: var(--text-muted);">Lọc theo sản phẩm:</label>
                            <select name="productId" style="padding: 6px 12px; border-radius: 4px; border: 1px solid var(--border); font-size: 13px; outline: none; background: var(--surface); color: var(--text-main); width: 320px;">
                                <option value="">-- Tất cả sản phẩm --</option>
                                <%
                                    if (products != null) {
                                        for (Product p : products) {
                                            boolean isSelected = selectedProductId != null && selectedProductId.equals(p.getProductId());
                                %>
                                            <option value="<%= p.getProductId() %>" <%= isSelected ? "selected" : "" %>><%= p.getName() %></option>
                                <%
                                        }
                                    }
                                %>
                            </select>
                        </div>
                        <button type="submit" style="background: var(--primary); color: white; border: none; padding: 7px 18px; border-radius: 4px; font-size: 13px; font-weight: 600; cursor: pointer; transition: opacity 0.2s;">Lọc</button>
                        <a href="<%= request.getContextPath() %>/admin/reviews" style="background: #e0e0e0; color: var(--text-main); border: none; padding: 7px 18px; border-radius: 4px; font-size: 13px; font-weight: 600; cursor: pointer; text-decoration: none; text-align: center; transition: background 0.2s;">Xóa lọc</a>
                    </form>
                    <%
                        if (success != null && "replied".equals(success)) {
                    %>
                    <div style="background: #e8f5e9; color: #2e7d32; padding: 12px 16px; border-radius: 6px; margin-bottom: 20px; font-size: 13px; border-left: 4px solid #4caf50;">
                        Trả lời thành công!
                    </div>
                    <%
                        }
                    %>
                    <table class="reviews-table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Loại</th>
                                <th>Người dùng</th>
                                <th>Sản phẩm</th>
                                <th>Đánh giá</th>
                                <th>Nội dung</th>
                                <th>Likes</th>
                                <th>Ngày tạo</th>
                                <th>Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                boolean hasData = false;
                                
                                // Hiển thị đánh giá
                                if (reviews != null && !reviews.isEmpty()) {
                                    hasData = true;
                                    for (Review r : reviews) {
                            %>
                            <tr>
                                <td><%= r.getReviewId() %></td>
                                <td>
                                    <span style="background: #ffb300; color: #fff; padding: 4px 8px; border-radius: 4px; font-size: 11px; font-weight: 600;">ĐÁNH GIÁ</span>
                                </td>
                                <td>
                                    <strong><%= r.getUsername() != null ? r.getUsername() : "N/A" %></strong>
                                    <%
                                        if (r.getUserRole() != null && "ADMIN".equalsIgnoreCase(r.getUserRole())) {
                                    %>
                                        <span style="font-size:10px;background:#8b5a3c;color:#fff;padding:2px 6px;border-radius:4px;margin-left:4px;">ADMIN</span>
                                    <%
                                        }
                                    %>
                                </td>
                                <td>
                                    <a href="<%= request.getContextPath() %>/product?id=<%= r.getProductId() %>" style="color: #00897b; text-decoration: none;">
                                        <%= r.getProductName() != null ? r.getProductName() : "ID: " + r.getProductId() %>
                                    </a>
                                </td>
                                <td>
                                    <span class="rating-stars">
                                        <%
                                            int rating = r.getRating();
                                            for (int i = 1; i <= 5; i++) {
                                                if (i <= rating) {
                                        %>
                                            ★
                                        <%
                                                } else {
                                        %>
                                            ☆
                                        <%
                                                }
                                            }
                                        %>
                                    </span>
                                    (<%= rating %>/5)
                                </td>
                                <td>
                                    <div class="comment-text" title="<%= r.getComment() != null ? r.getComment() : "" %>">
                                        <%= r.getComment() != null ? r.getComment() : "-" %>
                                    </div>
                                </td>
                                <td><%= r.getLikeCount() %></td>
                                <td>
                                    <%= r.getCreatedAt() != null ? r.getCreatedAt() : "-" %>
                                    <%
                                        if (r.isHasNewReply()) {
                                    %>
                                    <span class="new-message-badge">Tin nhắn mới</span>
                                    <%
                                        } else if (r.getReplyCount() > 0) {
                                    %>
                                    <span class="replied-badge">Đã trả lời (<%= r.getReplyCount() %>)</span>
                                    <%
                                        }
                                    %>
                                </td>
                                <td>
                                    <%
                                        if (r.getReplyCount() > 0 || r.isHasNewReply()) {
                                    %>
                                    <button class="btn-action btn-view" onclick="window.location.href='<%= request.getContextPath() %>/admin/reviews/view?type=review&id=<%= r.getReviewId() %>'">Xem</button>
                                    <%
                                        } else {
                                    %>
                                    <button class="btn-action btn-reply" onclick="openReplyModal('review', <%= r.getReviewId() %>, '<%= r.getUsername() != null ? r.getUsername().replace("'", "\\'") : "N/A" %>', '<%= r.getComment() != null ? r.getComment().replace("'", "\\'").replace("\"", "&quot;") : "" %>', <%= r.getRating() %>, '<%= r.getProductName() != null ? r.getProductName().replace("'", "\\'") : "ID: " + r.getProductId() %>', '<%= r.getCreatedAt() != null ? r.getCreatedAt() : "-" %>', <%= r.getProductId() %>, '<%= r.getImageUrl() != null && !r.getImageUrl().isEmpty() ? r.getImageUrl().replace("'", "\\'") : "" %>')">Trả lời</button>
                                    <%
                                        }
                                    %>
                                    <button class="btn-action btn-delete">Xóa</button>
                                </td>
                            </tr>
                            <%
                                    }
                                }
                                
                                // Hiển thị bình luận
                                if (comments != null && !comments.isEmpty()) {
                                    hasData = true;
                                    for (Comment c : comments) {
                            %>
                            <tr>
                                <td><%= c.getCommentId() %></td>
                                <td>
                                    <span style="background: #2196f3; color: #fff; padding: 4px 8px; border-radius: 4px; font-size: 11px; font-weight: 600;">BÌNH LUẬN</span>
                                </td>
                                <td>
                                    <strong><%= c.getUsername() != null ? c.getUsername() : "N/A" %></strong>
                                    <%
                                        if (c.getUserRole() != null && "ADMIN".equalsIgnoreCase(c.getUserRole())) {
                                    %>
                                        <span style="font-size:10px;background:#8b5a3c;color:#fff;padding:2px 6px;border-radius:4px;margin-left:4px;">ADMIN</span>
                                    <%
                                        }
                                    %>
                                </td>
                                <td>
                                    <a href="<%= request.getContextPath() %>/product?id=<%= c.getProductId() %>" style="color: #00897b; text-decoration: none;">
                                        <%= c.getProductName() != null ? c.getProductName() : "ID: " + c.getProductId() %>
                                    </a>
                                </td>
                                <td>-</td>
                                <td>
                                    <div class="comment-text" title="<%= c.getContent() != null ? c.getContent() : "" %>">
                                        <%= c.getContent() != null ? c.getContent() : "-" %>
                                    </div>
                                </td>
                                <td><%= c.getLikeCount() %></td>
                                <td>
                                    <%= c.getCreatedAt() != null ? c.getCreatedAt() : "-" %>
                                    <%
                                        if (c.isHasNewReply()) {
                                    %>
                                    <span class="new-message-badge">Tin nhắn mới</span>
                                    <%
                                        } else if (c.getReplyCount() > 0) {
                                    %>
                                    <span class="replied-badge">Đã trả lời (<%= c.getReplyCount() %>)</span>
                                    <%
                                        }
                                    %>
                                </td>
                                <td>
                                    <%
                                        if (c.getReplyCount() > 0 || c.isHasNewReply()) {
                                    %>
                                    <button class="btn-action btn-view" onclick="window.location.href='<%= request.getContextPath() %>/admin/reviews/view?type=comment&id=<%= c.getCommentId() %>'">Xem</button>
                                    <%
                                        } else {
                                    %>
                                    <button class="btn-action btn-reply" onclick="openReplyModal('comment', <%= c.getCommentId() %>, '<%= c.getUsername() != null ? c.getUsername().replace("'", "\\'") : "N/A" %>', '<%= c.getContent() != null ? c.getContent().replace("'", "\\'").replace("\"", "&quot;") : "" %>', 0, '<%= c.getProductName() != null ? c.getProductName().replace("'", "\\'") : "ID: " + c.getProductId() %>', '<%= c.getCreatedAt() != null ? c.getCreatedAt() : "-" %>', <%= c.getProductId() %>, '')">Trả lời</button>
                                    <%
                                        }
                                    %>
                                    <button class="btn-action btn-delete">Xóa</button>
                                </td>
                            </tr>
                            <%
                                    }
                                }
                                
                                if (!hasData) {
                            %>
                            <tr>
                                <td colspan="9" style="text-align: center; padding: 40px; color: #999;">
                                    Chưa có đánh giá hoặc bình luận nào
                                </td>
                            </tr>
                            <%
                                }
                            %>
                        </tbody>
                    </table>
                </div>
            </main>
        </div>

        <!-- Modal Trả lời -->
        <div class="modal-backdrop" id="replyModal">
            <div class="modal">
                <div class="modal-header">
                    <h2>Trả lời</h2>
                    <button type="button" class="modal-close" onclick="closeReplyModal()">&times;</button>
                </div>
                <form method="post" action="" id="replyForm">
                    <input type="hidden" name="productId" id="replyProductId">
                    <input type="hidden" name="parentReviewId" id="replyParentReviewId">
                    <input type="hidden" name="parentCommentId" id="replyParentCommentId">
                    <input type="hidden" name="rating" value="5">
                    <input type="hidden" name="fromAdmin" value="true">
                    <div class="modal-body">
                        <div class="review-info">
                            <div class="review-info-row">
                                <span class="review-info-label">Người đánh giá:</span>
                                <span class="review-info-value" id="replyUsername"></span>
                            </div>
                            <div class="review-info-row">
                                <span class="review-info-label">Sản phẩm:</span>
                                <span class="review-info-value" id="replyProductName"></span>
                            </div>
                            <div class="review-info-row" id="replyRatingRow">
                                <span class="review-info-label">Đánh giá:</span>
                                <span class="review-info-value" id="replyRating"></span>
                            </div>
                            <div class="review-info-row">
                                <span class="review-info-label">Nội dung:</span>
                                <span class="review-info-value" id="replyContent" style="display: block; margin-top: 4px; font-style: italic; color: #546e7a;"></span>
                            </div>
                            <div class="review-info-row" id="replyImageRow" style="display: none;">
                                <span class="review-info-label">Ảnh đính kèm:</span>
                                <div style="margin-top: 8px;">
                                    <img id="replyImage" src="" alt="Review image" style="max-width: 300px; max-height: 300px; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.1); cursor: pointer;" onclick="window.open(this.src, '_blank')">
                                </div>
                            </div>
                            <div class="review-info-row">
                                <span class="review-info-label">Ngày đánh giá:</span>
                                <span class="review-info-value" id="replyCreatedAt"></span>
                            </div>
                        </div>
                        <div class="form-group">
                            <label>Nội dung trả lời *</label>
                            <textarea name="comment" id="replyTextReview" placeholder="Nhập nội dung trả lời..." style="display: none;"></textarea>
                            <textarea name="content" id="replyTextComment" placeholder="Nhập nội dung trả lời..." style="display: none;" required></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn-modal btn-modal-cancel" onclick="closeReplyModal()">Hủy</button>
                        <button type="submit" class="btn-modal btn-modal-submit">Gửi trả lời</button>
                    </div>
                </form>
            </div>
        </div>

        <script>
            function openReplyModal(type, id, username, content, rating, productName, createdAt, productId, imageUrl) {
                document.getElementById('replyProductId').value = productId;
                
                if (type === 'review') {
                    document.getElementById('replyForm').action = '<%= request.getContextPath() %>/review/submit';
                    document.getElementById('replyParentReviewId').value = id;
                    document.getElementById('replyParentCommentId').value = '';
                    document.getElementById('replyRatingRow').style.display = 'block';
                    var ratingStars = '';
                    for (var i = 1; i <= 5; i++) {
                        ratingStars += (i <= rating ? '★' : '☆');
                    }
                    document.getElementById('replyRating').innerHTML = ratingStars + ' (' + rating + '/5)';
                    document.getElementById('replyTextReview').style.display = 'block';
                    document.getElementById('replyTextReview').required = true;
                    document.getElementById('replyTextComment').style.display = 'none';
                    document.getElementById('replyTextComment').required = false;
                    
                    // Hiển thị ảnh nếu có
                    if (imageUrl && imageUrl.trim() !== '') {
                        document.getElementById('replyImage').src = '<%= request.getContextPath() %>/images/' + imageUrl;
                        document.getElementById('replyImageRow').style.display = 'block';
                    } else {
                        document.getElementById('replyImageRow').style.display = 'none';
                    }
                } else {
                    document.getElementById('replyForm').action = '<%= request.getContextPath() %>/comment/submit';
                    document.getElementById('replyParentCommentId').value = id;
                    document.getElementById('replyParentReviewId').value = '';
                    document.getElementById('replyRatingRow').style.display = 'none';
                    document.getElementById('replyTextComment').style.display = 'block';
                    document.getElementById('replyTextComment').required = true;
                    document.getElementById('replyTextReview').style.display = 'none';
                    document.getElementById('replyTextReview').required = false;
                    document.getElementById('replyImageRow').style.display = 'none';
                }
                
                document.getElementById('replyUsername').textContent = username;
                document.getElementById('replyProductName').textContent = productName;
                document.getElementById('replyContent').textContent = content || '-';
                document.getElementById('replyCreatedAt').textContent = createdAt;
                document.getElementById('replyTextReview').value = '';
                document.getElementById('replyTextComment').value = '';
                
                document.getElementById('replyModal').classList.add('show');
            }

            function closeReplyModal() {
                document.getElementById('replyModal').classList.remove('show');
                document.getElementById('replyTextReview').value = '';
                document.getElementById('replyTextComment').value = '';
            }

            // Đóng modal khi click ra ngoài
            document.getElementById('replyModal').addEventListener('click', function(e) {
                if (e.target === this) {
                    closeReplyModal();
                }
            });
        </script>
    </body>
</html>


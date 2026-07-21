<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="model.User, model.Review, model.Comment" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Xem trả lời - NovaTech</title>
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
                display: flex;
                justify-content: space-between;
                align-items: center;
            }
            .content-header h1 {
                margin: 0;
                font-size: 22px;
                font-weight: 800;
                color: var(--text-main);
            }
            .btn-back {
                background: var(--surface);
                color: var(--text-main);
                border: 1px solid var(--border);
                padding: 10px 20px;
                border-radius: 999px;
                font-size: 14px;
                font-weight: 600;
                cursor: pointer;
                text-decoration: none;
                display: inline-block;
                transition: all 0.2s;
            }
            .btn-back:hover {
                background: var(--border);
            }
            .content-body {
                background: var(--surface);
                padding: 24px;
                border-radius: var(--radius-md);
                box-shadow: var(--shadow-sm);
                border: 1px solid var(--border);
            }

            /* Original review/comment */
            .original-item {
                background: var(--background);
                padding: 20px;
                border-radius: var(--radius-sm);
                margin-bottom: 24px;
                border-left: 4px solid var(--primary);
                border-top: 1px solid var(--border);
                border-right: 1px solid var(--border);
                border-bottom: 1px solid var(--border);
            }
            .original-header {
                display: flex;
                justify-content: space-between;
                align-items: flex-start;
                margin-bottom: 12px;
            }
            .original-user {
                display: flex;
                align-items: center;
                gap: 10px;
            }
            .original-avatar {
                width: 40px;
                height: 40px;
                border-radius: 50%;
                background: linear-gradient(135deg, #1a73e8 0%, #8ab4f8 100%);
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 18px;
                font-weight: 600;
                color: #ffffff;
            }
            .original-user-info {
                flex: 1;
            }
            .original-username {
                font-weight: 600;
                font-size: 15px;
                color: var(--text-main);
                margin-bottom: 4px;
            }
            .original-meta {
                font-size: 12px;
                color: var(--text-muted);
            }
            .original-rating {
                color: #ffb300;
                font-size: 16px;
                margin: 8px 0;
            }
            .original-content {
                font-size: 14px;
                color: var(--text-main);
                line-height: 1.6;
                margin-top: 12px;
            }

            /* Replies */
            .replies-section {
                margin-top: 24px;
            }
            .replies-title {
                font-size: 18px;
                font-weight: 600;
                color: var(--text-main);
                margin-bottom: 16px;
                padding-bottom: 8px;
                border-bottom: 1.5px solid var(--border);
            }
            .reply-item {
                background: var(--surface);
                border: 1px solid var(--border);
                padding: 16px;
                border-radius: var(--radius-sm);
                margin-bottom: 12px;
                margin-left: 48px;
            }
            .reply-header {
                display: flex;
                justify-content: space-between;
                align-items: flex-start;
                margin-bottom: 8px;
            }
            .reply-user {
                display: flex;
                align-items: center;
                gap: 10px;
            }
            .reply-avatar {
                width: 32px;
                height: 32px;
                border-radius: 50%;
                background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 14px;
                font-weight: 600;
                color: #ffffff;
            }
            .reply-username {
                font-weight: 600;
                font-size: 14px;
                color: var(--text-main);
            }
            .reply-meta {
                font-size: 11px;
                color: var(--text-muted);
            }
            .reply-content {
                font-size: 14px;
                color: var(--text-muted);
                line-height: 1.6;
                margin-top: 8px;
            }
            .admin-badge {
                display: inline-block;
                background: rgba(26, 115, 232, 0.1);
                color: var(--primary);
                font-size: 10px;
                font-weight: 600;
                padding: 2px 6px;
                border-radius: 4px;
                margin-left: 6px;
            }
            .no-replies {
                text-align: center;
                padding: 40px;
                color: var(--text-muted);
                font-size: 14px;
            }

            /* Form trả lời */
            .reply-form-section {
                margin-top: 24px;
                padding-top: 24px;
                border-top: 1.5px solid var(--border);
            }
            .reply-form-title {
                font-size: 16px;
                font-weight: 600;
                color: var(--text-main);
                margin-bottom: 16px;
            }
            .reply-form-box {
                background: var(--background);
                padding: 16px;
                border-radius: var(--radius-sm);
                border: 1px solid var(--border);
            }
            .form-group {
                margin-bottom: 16px;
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
                background: var(--surface);
                color: var(--text-main);
                outline: none;
                transition: border-color 0.2s;
            }
            .form-group textarea:focus {
                border-color: var(--primary);
                background: #ffffff;
            }
            .form-actions {
                display: flex;
                justify-content: flex-end;
                gap: 12px;
                margin-top: 12px;
            }
            .btn-form {
                padding: 10px 20px;
                border: none;
                border-radius: 999px;
                font-size: 14px;
                font-weight: 600;
                cursor: pointer;
                transition: all 0.2s;
            }
            .btn-form-submit {
                background: var(--primary);
                color: #ffffff;
                box-shadow: var(--shadow-sm);
            }
            .btn-form-submit:hover {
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
            String type = (String) request.getAttribute("type");
            Review review = (Review) request.getAttribute("review");
            Comment comment = (Comment) request.getAttribute("comment");
            List<Review> reviewReplies = null;
            List<Comment> commentReplies = null;
            if ("review".equals(type)) {
                reviewReplies = (List<Review>) request.getAttribute("replies");
            } else if ("comment".equals(type)) {
                commentReplies = (List<Comment>) request.getAttribute("replies");
            }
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
                    <h1>Xem trả lời</h1>
                    <a href="<%= request.getContextPath() %>/admin/reviews" class="btn-back">← Quay lại</a>
                </div>
                <div class="content-body">
                    <%
                        String success = request.getParameter("success");
                        if (success != null && "replied".equals(success)) {
                    %>
                    <div style="background: #e8f5e9; color: #2e7d32; padding: 12px 16px; border-radius: 6px; margin-bottom: 20px; font-size: 13px; border-left: 4px solid #4caf50;">
                        Trả lời thành công!
                    </div>
                    <%
                        }
                    %>
                    <%
                        if ("review".equals(type) && review != null) {
                            String name = review.getUsername() != null ? review.getUsername() : "Người dùng";
                            char initial = name.isEmpty() ? 'U' : Character.toUpperCase(name.charAt(0));
                    %>
                    <div class="original-item">
                        <div class="original-header">
                            <div class="original-user">
                                <div class="original-avatar"><%= initial %></div>
                                <div class="original-user-info">
                                    <div class="original-username">
                                        <%= name %>
                                        <% if (review.getUserRole() != null && "ADMIN".equalsIgnoreCase(review.getUserRole())) { %>
                                            <span class="admin-badge">ADMIN</span>
                                        <% } %>
                                    </div>
                                    <div class="original-meta">
                                        Sản phẩm: <a href="<%= request.getContextPath() %>/product?id=<%= review.getProductId() %>" style="color: #00897b;"><%= review.getProductName() != null ? review.getProductName() : "ID: " + review.getProductId() %></a>
                                        <span style="margin: 0 8px;">•</span>
                                        <%= review.getCreatedAt() != null ? review.getCreatedAt() : "-" %>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="original-rating">
                            <%
                                int rating = review.getRating();
                                for (int i = 1; i <= 5; i++) {
                            %>
                                <%= i <= rating ? "★" : "☆" %>
                            <%
                                }
                            %>
                            (<%= rating %>/5)
                        </div>
                        <div class="original-content">
                            <%= review.getComment() != null ? review.getComment() : "-" %>
                        </div>
                        <% if (review.getImageUrl() != null && !review.getImageUrl().isEmpty()) { %>
                            <div style="margin-top: 12px;">
                                <img src="<%= request.getContextPath() %>/images/<%= review.getImageUrl() %>" 
                                     alt="Review image" 
                                     style="max-width: 300px; max-height: 300px; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.1); cursor: pointer;"
                                     onclick="window.open('<%= request.getContextPath() %>/images/<%= review.getImageUrl() %>', '_blank')">
                            </div>
                        <% } %>
                    </div>

                    <div class="replies-section">
                        <div class="replies-title">Trả lời (<%= reviewReplies != null ? reviewReplies.size() : 0 %>)</div>
                        <%
                            if (reviewReplies != null && !reviewReplies.isEmpty()) {
                                for (Review reply : reviewReplies) {
                                    String replyName = reply.getUsername() != null ? reply.getUsername() : "Người dùng";
                                    char replyInitial = replyName.isEmpty() ? 'U' : Character.toUpperCase(replyName.charAt(0));
                        %>
                        <div class="reply-item">
                            <div class="reply-header">
                                <div class="reply-user">
                                    <div class="reply-avatar"><%= replyInitial %></div>
                                    <div>
                                        <div class="reply-username">
                                            <%= replyName %>
                                            <% if (reply.getUserRole() != null && "ADMIN".equalsIgnoreCase(reply.getUserRole())) { %>
                                                <span class="admin-badge">ADMIN</span>
                                            <% } %>
                                        </div>
                                        <div class="reply-meta"><%= reply.getCreatedAt() != null ? reply.getCreatedAt() : "-" %></div>
                                    </div>
                                </div>
                            </div>
                            <div class="reply-content">
                                <%= reply.getComment() != null ? reply.getComment() : "-" %>
                            </div>
                            <% if (reply.getImageUrl() != null && !reply.getImageUrl().isEmpty()) { %>
                                <div style="margin-top: 8px;">
                                    <img src="<%= request.getContextPath() %>/images/<%= reply.getImageUrl() %>" 
                                         alt="Review image" 
                                         style="max-width: 300px; max-height: 300px; border-radius: 8px; box-shadow: 0 2px 8px rgba(0,0,0,0.1); cursor: pointer;"
                                         onclick="window.open('<%= request.getContextPath() %>/images/<%= reply.getImageUrl() %>', '_blank')">
                                </div>
                            <% } %>
                        </div>
                        <%
                                }
                            } else {
                        %>
                        <div class="no-replies">Chưa có trả lời nào</div>
                        <%
                            }
                        %>
                    </div>

                    <!-- Form trả lời -->
                    <div class="reply-form-section">
                        <div class="reply-form-title">Trả lời</div>
                        <div class="reply-form-box">
                            <form method="post" action="<%= request.getContextPath() %>/review/submit">
                                <input type="hidden" name="productId" value="<%= review.getProductId() %>">
                                <input type="hidden" name="parentReviewId" value="<%= review.getReviewId() %>">
                                <input type="hidden" name="rating" value="5">
                                <input type="hidden" name="fromAdmin" value="true">
                                <div class="form-group">
                                    <label>Nội dung trả lời *</label>
                                    <textarea name="comment" placeholder="Nhập nội dung trả lời..." required></textarea>
                                </div>
                                <div class="form-actions">
                                    <button type="submit" class="btn-form btn-form-submit">Gửi trả lời</button>
                                </div>
                            </form>
                        </div>
                    </div>
                    <%
                        } else if ("comment".equals(type) && comment != null) {
                            String name = comment.getUsername() != null ? comment.getUsername() : "Người dùng";
                            char initial = name.isEmpty() ? 'U' : Character.toUpperCase(name.charAt(0));
                    %>
                    <div class="original-item">
                        <div class="original-header">
                            <div class="original-user">
                                <div class="original-avatar"><%= initial %></div>
                                <div class="original-user-info">
                                    <div class="original-username">
                                        <%= name %>
                                        <% if (comment.getUserRole() != null && "ADMIN".equalsIgnoreCase(comment.getUserRole())) { %>
                                            <span class="admin-badge">ADMIN</span>
                                        <% } %>
                                    </div>
                                    <div class="original-meta">
                                        Sản phẩm: <a href="<%= request.getContextPath() %>/product?id=<%= comment.getProductId() %>" style="color: #00897b;"><%= comment.getProductName() != null ? comment.getProductName() : "ID: " + comment.getProductId() %></a>
                                        <span style="margin: 0 8px;">•</span>
                                        <%= comment.getCreatedAt() != null ? comment.getCreatedAt() : "-" %>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="original-content">
                            <%= comment.getContent() != null ? comment.getContent() : "-" %>
                        </div>
                    </div>

                    <div class="replies-section">
                        <div class="replies-title">Trả lời (<%= commentReplies != null ? commentReplies.size() : 0 %>)</div>
                        <%
                            if (commentReplies != null && !commentReplies.isEmpty()) {
                                for (Comment reply : commentReplies) {
                                    String replyName = reply.getUsername() != null ? reply.getUsername() : "Người dùng";
                                    char replyInitial = replyName.isEmpty() ? 'U' : Character.toUpperCase(replyName.charAt(0));
                        %>
                        <div class="reply-item">
                            <div class="reply-header">
                                <div class="reply-user">
                                    <div class="reply-avatar"><%= replyInitial %></div>
                                    <div>
                                        <div class="reply-username">
                                            <%= replyName %>
                                            <% if (reply.getUserRole() != null && "ADMIN".equalsIgnoreCase(reply.getUserRole())) { %>
                                                <span class="admin-badge">ADMIN</span>
                                            <% } %>
                                        </div>
                                        <div class="reply-meta"><%= reply.getCreatedAt() != null ? reply.getCreatedAt() : "-" %></div>
                                    </div>
                                </div>
                            </div>
                            <div class="reply-content">
                                <%= reply.getContent() != null ? reply.getContent() : "-" %>
                            </div>
                        </div>
                        <%
                                }
                            } else {
                        %>
                        <div class="no-replies">Chưa có trả lời nào</div>
                        <%
                            }
                        %>
                    </div>

                    <!-- Form trả lời -->
                    <div class="reply-form-section">
                        <div class="reply-form-title">Trả lời</div>
                        <div class="reply-form-box">
                            <form method="post" action="<%= request.getContextPath() %>/comment/submit">
                                <input type="hidden" name="productId" value="<%= comment.getProductId() %>">
                                <input type="hidden" name="parentCommentId" value="<%= comment.getCommentId() %>">
                                <input type="hidden" name="fromAdmin" value="true">
                                <div class="form-group">
                                    <label>Nội dung trả lời *</label>
                                    <textarea name="content" placeholder="Nhập nội dung trả lời..." required></textarea>
                                </div>
                                <div class="form-actions">
                                    <button type="submit" class="btn-form btn-form-submit">Gửi trả lời</button>
                                </div>
                            </form>
                        </div>
                    </div>
                    <%
                        }
                    %>
                </div>
            </main>
        </div>
    </body>
</html>


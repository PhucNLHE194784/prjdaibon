<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, model.User" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Quản lý tài khoản - NovaTech</title>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/css/common.css?v=2">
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
            }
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
            .table-card {
                background: var(--surface);
                border-radius: var(--radius-md);
                box-shadow: var(--shadow-sm);
                border: 1px solid var(--border);
                overflow: hidden;
            }
            .user-table {
                width: 100%;
                border-collapse: collapse;
                text-align: left;
                font-size: 13px;
            }
            .user-table th {
                background: #f8f9fa;
                padding: 14px 18px;
                font-weight: 600;
                color: var(--text-muted);
                border-bottom: 1px solid var(--border);
            }
            .user-table td {
                padding: 14px 18px;
                border-bottom: 1px solid var(--border);
                vertical-align: middle;
                color: var(--text-main);
            }
            .user-table tr:hover {
                background: #fafafa;
            }
            .role-badge {
                display: inline-block;
                padding: 4px 10px;
                border-radius: 12px;
                font-weight: 600;
                font-size: 11px;
            }
            .role-admin {
                background: #ffebee;
                color: #c62828;
            }
            .role-user {
                background: #e0f2f1;
                color: #00695c;
            }
            .action-form {
                display: inline-flex;
                align-items: center;
                gap: 6px;
                margin: 0;
            }
            .action-select {
                padding: 4px 8px;
                font-size: 12px;
                border-radius: 4px;
                border: 1px solid var(--border);
                background: var(--surface);
                color: var(--text-main);
                outline: none;
            }
            .btn-action-submit {
                background: var(--primary);
                color: white;
                border: none;
                padding: 5px 10px;
                border-radius: 4px;
                font-size: 12px;
                cursor: pointer;
                font-weight: 500;
            }
            .btn-action-submit:hover {
                opacity: 0.9;
            }
            .btn-action-delete {
                background: #f44336;
                color: white;
                border: none;
                padding: 5px 10px;
                border-radius: 4px;
                font-size: 12px;
                cursor: pointer;
                font-weight: 500;
            }
            .btn-action-delete:hover {
                background: #d32f2f;
            }
            .btn-reset-pwd {
                background: #ff9800;
                color: white;
                border: none;
                padding: 5px 10px;
                border-radius: 4px;
                font-size: 12px;
                cursor: pointer;
                font-weight: 500;
            }
            .btn-reset-pwd:hover {
                background: #f57c00;
            }
            /* Modal */
            .pwd-modal-backdrop {
                display: none;
                position: fixed;
                inset: 0;
                background: rgba(0,0,0,0.4);
                z-index: 9999;
                align-items: center;
                justify-content: center;
            }
            .pwd-modal-backdrop.open { display: flex; }
            .pwd-modal {
                background: white;
                border-radius: 10px;
                padding: 28px 32px;
                width: 360px;
                box-shadow: 0 8px 32px rgba(0,0,0,0.2);
                position: relative;
            }
            .pwd-modal-title {
                font-weight: 700;
                font-size: 16px;
                color: var(--text-main);
                margin-bottom: 16px;
            }
            .pwd-modal-label {
                font-size: 13px;
                color: var(--text-muted);
                display: block;
                margin-bottom: 6px;
            }
            .pwd-modal-input {
                width: 100%;
                padding: 9px 12px;
                border: 1px solid var(--border);
                border-radius: 6px;
                font-size: 14px;
                outline: none;
                box-sizing: border-box;
                margin-bottom: 16px;
            }
            .pwd-modal-input:focus {
                border-color: var(--primary);
            }
            .pwd-modal-actions {
                display: flex;
                justify-content: flex-end;
                gap: 8px;
            }
            .pwd-modal-close {
                position: absolute;
                top: 12px; right: 16px;
                background: none; border: none;
                font-size: 20px; cursor: pointer;
                color: var(--text-muted);
            }
        </style>
    </head>
    <body>
        <%
            User currentUser = (User) session.getAttribute("currentUser");
            if (currentUser == null || !"ADMIN".equalsIgnoreCase(currentUser.getRole())) {
                response.sendRedirect(request.getContextPath() + "/login");
                return;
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
                    <li class="sidebar-menu-item">
                        <a href="<%= request.getContextPath() %>/admin/reviews">Quản lý đánh giá</a>
                    </li>
                    <li class="sidebar-menu-item">
                        <a href="<%= request.getContextPath() %>/admin/orders">Quản lý đơn hàng</a>
                    </li>
                    <li class="sidebar-menu-item active">
                        <a href="<%= request.getContextPath() %>/admin/users">Quản lý tài khoản</a>
                    </li>
                </ul>
            </aside>

            <main class="main-content">
                <div class="content-header">
                    <h1>Danh sách tài khoản khách hàng</h1>
                </div>

                <div class="table-card">
                    <table class="user-table">
                        <thead>
                            <tr>
                                <th style="width: 70px;">Mã TK</th>
                                <th>Tên đăng nhập</th>
                                <th>Họ và tên</th>
                                <th>Email</th>
                                <th>Vai trò</th>
                                <th>Ngày đăng ký</th>
                                <th style="width: 250px;">Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                List<User> users = (List<User>) request.getAttribute("users");
                                java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm");
                                if (users != null) {
                                    for (User u : users) {
                                        boolean isSelf = currentUser != null && u.getUserId() == currentUser.getUserId();
                            %>
                            <tr>
                                <td>#<%= u.getUserId() %></td>
                                <td><strong><%= u.getUsername() %></strong></td>
                                <td><%= u.getFullName() != null ? u.getFullName() : "" %></td>
                                <td><%= u.getEmail() != null ? u.getEmail() : "" %></td>
                                <td>
                                    <% if ("ADMIN".equalsIgnoreCase(u.getRole())) { %>
                                        <span class="role-badge role-admin">ADMIN</span>
                                    <% } else { %>
                                        <span class="role-badge role-user">USER</span>
                                    <% } %>
                                </td>
                                <td>
                                    <%= u.getCreatedAt() != null ? sdf.format(u.getCreatedAt()) : "" %>
                                </td>
                                <td>
                                    <% if (!isSelf) { %>
                                        <!-- Thay đổi vai trò -->
                                        <form class="action-form" method="post" action="<%= request.getContextPath() %>/admin/users/action">
                                            <input type="hidden" name="action" value="updateRole">
                                            <input type="hidden" name="userId" value="<%= u.getUserId() %>">
                                            <select name="role" class="action-select">
                                                <option value="USER" <%= "USER".equalsIgnoreCase(u.getRole()) ? "selected" : "" %>>USER</option>
                                                <option value="ADMIN" <%= "ADMIN".equalsIgnoreCase(u.getRole()) ? "selected" : "" %>>ADMIN</option>
                                            </select>
                                            <button type="submit" class="btn-action-submit">Cập nhật</button>
                                        </form>

                                        <!-- Đặt lại mật khẩu -->
                                        <button type="button" class="btn-reset-pwd"
                                                onclick="openResetPwdModal(<%= u.getUserId() %>, '<%= u.getUsername().replace("'","") %>')">
                                            🔑 Đặt lại MK
                                        </button>

                                        <!-- Xóa tài khoản -->
                                        <form class="action-form" method="post" action="<%= request.getContextPath() %>/admin/users/action"
                                              onsubmit="return confirm('Xóa tài khoản <%= u.getUsername() %>? Tất cả dữ liệu liên quan sẽ bị xóa.');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="userId" value="<%= u.getUserId() %>">
                                            <button type="submit" class="btn-action-delete">Xóa</button>
                                        </form>
                                    <% } else { %>
                                        <span style="color: var(--text-muted); font-style: italic;">Đang đăng nhập</span>
                                    <% } %>
                                </td>
                            </tr>
                            <%
                                    }
                                }
                            %>
                        </tbody>
                    </table>
                </div>
            </main>
        </div>

        <!-- Modal Đặt lại mật khẩu -->
        <div class="pwd-modal-backdrop" id="resetPwdModal">
            <div class="pwd-modal">
                <button type="button" class="pwd-modal-close" onclick="closeResetPwdModal()">×</button>
                <div class="pwd-modal-title">🔑 Đặt lại mật khẩu</div>
                <div id="resetPwdTarget" style="font-size: 13px; color: var(--text-muted); margin-bottom: 16px;"></div>
                <form method="post" action="<%= request.getContextPath() %>/admin/users/action" id="resetPwdForm">
                    <input type="hidden" name="action" value="resetPassword">
                    <input type="hidden" name="userId" id="resetPwdUserId" value="">
                    <label class="pwd-modal-label">Mật khẩu mới <span style="color:red;">*</span> (tối thiểu 4 ký tự)</label>
                    <input type="password" name="newPassword" id="resetPwdInput" class="pwd-modal-input"
                           placeholder="Nhập mật khẩu mới..." minlength="4" required>
                    <div class="pwd-modal-actions">
                        <button type="button" onclick="closeResetPwdModal()"
                                style="background: #f5f5f5; border: none; padding: 8px 16px; border-radius: 6px; cursor: pointer; font-size: 13px;">
                            Hủy
                        </button>
                        <button type="submit" class="btn-action-submit" style="padding: 8px 20px; font-size: 13px;">
                            ✓ Xác nhận đặt lại
                        </button>
                    </div>
                </form>
            </div>
        </div>

        <script>
            function openResetPwdModal(userId, username) {
                document.getElementById('resetPwdUserId').value = userId;
                document.getElementById('resetPwdInput').value = '';
                document.getElementById('resetPwdTarget').textContent = 'Tài khoản: @' + username + ' (ID: ' + userId + ')';
                document.getElementById('resetPwdModal').classList.add('open');
                setTimeout(function() { document.getElementById('resetPwdInput').focus(); }, 100);
            }
            function closeResetPwdModal() {
                document.getElementById('resetPwdModal').classList.remove('open');
            }
            document.getElementById('resetPwdModal').addEventListener('click', function(e) {
                if (e.target === this) closeResetPwdModal();
            });
        </script>
    </body>
</html>


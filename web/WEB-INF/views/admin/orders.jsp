<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, model.Order, model.User, model.OrderDetail" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Quản lý đơn hàng - NovaTech</title>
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
                background: rgba(242, 137, 2, 0.05);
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
            .order-table {
                width: 100%;
                border-collapse: collapse;
                text-align: left;
                font-size: 13px;
            }
            .order-table th {
                background: #f8f9fa;
                padding: 14px 18px;
                font-weight: 600;
                color: var(--text-muted);
                border-bottom: 1px solid var(--border);
            }
            .order-table td {
                padding: 14px 18px;
                border-bottom: 1px solid var(--border);
                vertical-align: middle;
                color: var(--text-main);
            }
            .order-table tr:hover {
                background: #fafafa;
            }
            .product-cell {
                display: flex;
                align-items: center;
                gap: 10px;
            }
            .product-cell img {
                width: 40px;
                height: 40px;
                border-radius: 4px;
                object-fit: contain;
                border: 1px solid var(--border);
                background: #fff;
            }
            .status-badge {
                display: inline-block;
                padding: 4px 10px;
                border-radius: 12px;
                font-weight: 600;
                font-size: 11px;
            }
            .status-completed {
                background: #e8f5e9;
                color: #2e7d32;
            }
            .status-installment {
                background: #e3f2fd;
                color: #1565c0;
            }
            .status-other {
                background: #fff3e0;
                color: #ef6c00;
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
                <div class="logo-icon">N</div>
                NovaTech Admin
            </a>
            <div class="top-actions">
                <span>Xin chào, <strong><%= currentUser.getFullName() %></strong></span>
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
                    <li class="sidebar-menu-item active">
                        <a href="<%= request.getContextPath() %>/admin/orders">Quản lý đơn hàng</a>
                    </li>
                    <li class="sidebar-menu-item">
                        <a href="<%= request.getContextPath() %>/admin/users">Quản lý tài khoản</a>
                    </li>
                    <li class="sidebar-menu-item">
                        <a href="<%= request.getContextPath() %>/admin/chat">💬 Chat hỗ trợ</a>
                    </li>
                </ul>
            </aside>

            <main class="main-content">
                <div class="content-header">
                    <h1>Danh sách đơn hàng mua</h1>
                </div>

                <!-- Date Range Filter Form -->
                <form method="GET" action="${pageContext.request.contextPath}/admin/orders" class="date-filter-form" style="display: flex; gap: 16px; align-items: center; background: var(--surface); padding: 16px 24px; border-radius: var(--radius-md); box-shadow: var(--shadow-sm); border: 1px solid var(--border); margin-bottom: 20px; flex-wrap: wrap;">
                    <div class="filter-group" style="display: flex; align-items: center; gap: 8px;">
                        <label style="font-size: 13.5px; font-weight: 600; color: var(--text-muted);">Từ ngày:</label>
                        <input type="date" name="startDate" value="${startDate}" style="padding: 6px 12px; border-radius: 4px; border: 1px solid var(--border); font-size: 13px; outline: none; background: var(--surface); color: var(--text-main);">
                    </div>
                    <div class="filter-group" style="display: flex; align-items: center; gap: 8px;">
                        <label style="font-size: 13.5px; font-weight: 600; color: var(--text-muted);">Đến ngày:</label>
                        <input type="date" name="endDate" value="${endDate}" style="padding: 6px 12px; border-radius: 4px; border: 1px solid var(--border); font-size: 13px; outline: none; background: var(--surface); color: var(--text-main);">
                    </div>
                    <button type="submit" style="background: var(--primary); color: white; border: none; padding: 7px 18px; border-radius: 4px; font-size: 13px; font-weight: 600; cursor: pointer; transition: opacity 0.2s;">Lọc</button>
                    <a href="${pageContext.request.contextPath}/admin/orders" style="background: #e0e0e0; color: var(--text-main); border: none; padding: 7px 18px; border-radius: 4px; font-size: 13px; font-weight: 600; cursor: pointer; text-decoration: none; text-align: center; transition: background 0.2s;">Xóa lọc</a>
                </form>

                <div class="table-card">
                    <table class="order-table">
                        <thead>
                            <tr>
                                <th style="width: 70px;">Mã ĐH</th>
                                <th style="width: 140px;">Người nhận/SĐT</th>
                                <th style="width: 200px;">Địa chỉ giao hàng</th>
                                <th>Chi tiết sản phẩm</th>
                                <th style="width: 100px; text-align: center;">SL mặt hàng</th>
                                <th style="width: 120px;">Tổng tiền</th>
                                <th style="width: 110px;">Thanh toán</th>
                                <th style="width: 110px;">Ngày đặt</th>
                                <th style="width: 110px;">Trạng thái</th>
                                <th style="width: 220px;">Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="o" items="${orders}">
                                <tr>
                                    <td>#${o.orderId}</td>
                                    <td>
                                        <div><strong>${o.customerName}</strong></div>
                                        <div style="font-size:11px; color:#888;">SĐT: ${o.customerPhone}</div>
                                        <div style="font-size:11px; color:#888;">TK: @${o.username}</div>
                                    </td>
                                    <td>
                                        <div style="font-size:12px; line-height:1.4;">${o.customerAddress}</div>
                                    </td>
                                    <td>
                                        <div style="display:flex; flex-direction:column; gap:6px;">
                                            <c:forEach var="detail" items="${o.orderDetails}">
                                                <div class="product-cell">
                                                    <c:choose>
                                                        <c:when test="${detail.productImageUrl != null && !detail.productImageUrl.isEmpty()}">
                                                            <img src="<%= request.getContextPath() %>/images/${detail.productImageUrl}" alt="" style="width:30px; height:30px;">
                                                        </c:when>
                                                        <c:otherwise>
                                                            <img src="https://via.placeholder.com/30" alt="" style="width:30px; height:30px;">
                                                        </c:otherwise>
                                                    </c:choose>
                                                    <span style="font-size:12px;">
                                                        <strong>${detail.productName}</strong> 
                                                        <span style="color:#666; font-size:11px;">x ${detail.quantity}</span>
                                                    </span>
                                                </div>
                                            </c:forEach>
                                        </div>
                                    </td>
                                    <td style="text-align: center; font-weight:600;">
                                        ${o.orderDetails.size()} loại máy
                                    </td>
                                    <td style="font-weight: 700; color: var(--secondary);">
                                        <fmt:formatNumber value="${o.totalPrice}" type="number" groupingUsed="true"/> ₫
                                        <c:if test="${not empty o.discountCode}">
                                            <div style="font-size:10px; color:#2e7d32; font-weight:600;">Mã: ${o.discountCode}</div>
                                        </c:if>
                                    </td>
                                    <td>
                                        <span style="font-size:11px; font-weight:600; padding:2px 6px; background:#eee; border-radius:4px;">
                                            ${o.paymentMethod != null ? o.paymentMethod : "COD"}
                                        </span>
                                    </td>
                                    <td>
                                        <fmt:formatDate value="${o.orderDate}" pattern="dd/MM/yyyy HH:mm"/>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${o.status == 'Đã hoàn thành' || o.status == 'Đã nhận hàng'}">
                                                <span class="status-badge status-completed">${o.status}</span>
                                            </c:when>
                                            <c:when test="${o.status.startsWith('Trả góp')}">
                                                <span class="status-badge status-installment">${o.status}</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="status-badge status-other">${o.status}</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <!-- Cập nhật trạng thái -->
                                        <form class="action-form" method="post" action="<%= request.getContextPath() %>/admin/orders/action">
                                            <input type="hidden" name="action" value="updateStatus">
                                            <input type="hidden" name="orderId" value="${o.orderId}">
                                            <select name="status" class="action-select">
                                                <option value="Đang xử lý" ${o.status == 'Đang xử lý' ? 'selected' : ''}>Đang xử lý</option>
                                                <option value="Đang vận chuyển" ${o.status == 'Đang vận chuyển' ? 'selected' : ''}>Đang vận chuyển</option>
                                                <option value="Đã nhận hàng" ${o.status == 'Đã nhận hàng' ? 'selected' : ''}>Đã nhận hàng</option>
                                                <option value="Đã hủy" ${o.status == 'Đã hủy' ? 'selected' : ''}>Đã hủy</option>
                                            </select>
                                            <button type="submit" class="btn-action-submit">Lưu</button>
                                        </form>
                                        
                                        <!-- Xóa đơn hàng -->
                                        <form class="action-form" method="post" action="<%= request.getContextPath() %>/admin/orders/action" onsubmit="return confirm('Bạn có chắc chắn muốn xóa đơn hàng này?');" style="margin-top:6px;">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="orderId" value="${o.orderId}">
                                            <button type="submit" class="btn-action-delete">Xóa</button>
                                        </form>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty orders}">
                                <tr>
                                    <td colspan="10" style="text-align: center; color: var(--text-muted); padding: 30px;">
                                        Chưa có đơn hàng nào được ghi nhận.
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </main>
        </div>
    </body>
</html>

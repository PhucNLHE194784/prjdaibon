<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, model.Order, model.User" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Hồ sơ của bạn & Lịch sử mua hàng - NovaTech</title>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/css/common.css?v=3">
        <style>
            .profile-grid {
                display: grid;
                grid-template-columns: 260px 1fr;
                gap: 24px;
                margin-top: 24px;
            }
            @media (max-width: 800px) {
                .profile-grid { grid-template-columns: 1fr; }
            }
            .profile-info-card {
                padding: 28px 20px;
                text-align: center;
            }
            .avatar-placeholder {
                width: 84px;
                height: 84px;
                background: linear-gradient(135deg, var(--primary), #8ab4f8);
                color: white;
                font-size: 36px;
                font-weight: bold;
                border-radius: 50%;
                display: flex;
                align-items: center;
                justify-content: center;
                margin: 0 auto 16px;
                box-shadow: 0 4px 16px rgba(26,115,232,0.3);
            }
            .profile-name {
                font-size: 17px;
                font-weight: 700;
                color: var(--text-main);
                margin: 0 0 4px;
            }
            .profile-email {
                font-size: 13px;
                color: var(--text-muted);
                margin: 0 0 20px;
            }
            .profile-meta-item {
                font-size: 12px;
                color: var(--text-muted);
                border-top: 1px solid var(--border);
                padding: 10px 0;
                display: flex;
                justify-content: space-between;
                align-items: center;
            }
            .order-item-card {
                display: flex;
                justify-content: space-between;
                align-items: flex-start;
                padding: 18px 20px;
                border-bottom: 1px solid var(--border);
                gap: 12px;
            }
            .order-item-card:last-child { border-bottom: none; }
            .order-product-info {
                display: flex;
                align-items: flex-start;
                gap: 14px;
                flex: 1;
            }
            .order-product-info img {
                width: 68px;
                height: 68px;
                object-fit: cover;
                border-radius: var(--radius-sm);
                border: 1px solid var(--border);
                flex-shrink: 0;
            }
            .order-details { display: flex; flex-direction: column; gap: 5px; }
            .order-name {
                font-weight: 600;
                color: var(--text-main);
                text-decoration: none;
                font-size: 14px;
            }
            .order-name:hover { color: var(--primary); }
            .order-meta { font-size: 12px; color: var(--text-muted); }
            .order-actions-col {
                text-align: right;
                display: flex;
                flex-direction: column;
                align-items: flex-end;
                gap: 10px;
                flex-shrink: 0;
            }
            .order-total-price {
                font-weight: 700;
                color: var(--secondary);
                font-size: 15px;
            }
            .status-badge {
                display: inline-block;
                padding: 4px 12px;
                border-radius: 12px;
                font-weight: 600;
                font-size: 11px;
            }
            .status-processing { background: #fff3e0; color: #ef6c00; }
            .status-shipping { background: #e3f2fd; color: #1565c0; }
            .status-completed { background: #e8f5e9; color: #2e7d32; }
            .status-error { background: #ffebee; color: #c62828; }
            .status-default { background: #f5f5f5; color: #616161; }
            .order-action-btns { display: flex; gap: 6px; flex-wrap: wrap; justify-content: flex-end; }
            .btn-action-small {
                border: none;
                padding: 6px 13px;
                border-radius: 6px;
                font-size: 12px;
                font-weight: 600;
                cursor: pointer;
                transition: background 0.15s;
            }
            .btn-confirm-received { background: #2e7d32; color: white; }
            .btn-confirm-received:hover { background: #1b5e20; }
            .btn-report-error { background: #fff; color: #c62828; border: 1px solid #c62828; }
            .btn-report-error:hover { background: #ffebee; }
            .step-track {
                display: flex;
                align-items: center;
                gap: 4px;
                font-size: 11px;
                margin-top: 4px;
            }
            .step-dot {
                width: 8px; height: 8px;
                border-radius: 50%;
                background: #ccc;
                flex-shrink: 0;
            }
            .step-dot.active { background: var(--primary); }
            .step-dot.done { background: #2e7d32; }
            .step-dot.error { background: #c62828; }
            .step-line {
                flex: 1;
                height: 2px;
                background: #ccc;
                border-radius: 2px;
            }
            .step-line.done { background: #2e7d32; }
        </style>
    </head>
    <body>
        <jsp:include page="includes/header.jsp" />

        <div class="page">
            <div class="breadcrumb-bar">
                <a href="<%= request.getContextPath() %>/home">Trang chủ</a> &gt;
                <span>Hồ sơ & Đơn hàng</span>
            </div>

            <%
                User currentUser = (User) session.getAttribute("currentUser");
                List<Order> orders = (List<Order>) request.getAttribute("orders");
                if (currentUser == null) {
                    response.sendRedirect(request.getContextPath() + "/login");
                    return;
                }
                String initial = (currentUser.getUsername() != null && !currentUser.getUsername().isEmpty())
                    ? String.valueOf(Character.toUpperCase(currentUser.getUsername().charAt(0))) : "U";
            %>

            <div class="profile-grid">
                <%-- Sidebar --%>
                <div class="card profile-info-card">
                    <div class="avatar-placeholder"><%= initial %></div>
                    <h3 class="profile-name">
                        <%= currentUser.getFullName() != null && !currentUser.getFullName().isEmpty()
                            ? currentUser.getFullName() : currentUser.getUsername() %>
                    </h3>
                    <p class="profile-email"><%= currentUser.getEmail() != null ? currentUser.getEmail() : "" %></p>

                    <div class="profile-meta-item" style="margin-top: 20px;">
                        <span>Tài khoản:</span>
                        <strong>@<%= currentUser.getUsername() %></strong>
                    </div>
                    <div class="profile-meta-item">
                        <span>Vai trò:</span>
                        <strong style="color: var(--primary);"><%= currentUser.getRole() %></strong>
                    </div>
                    <div class="profile-meta-item">
                        <span>Đơn hàng:</span>
                        <strong><%= orders != null ? orders.size() : 0 %> đơn</strong>
                    </div>

                    <a href="<%= request.getContextPath() %>/products"
                       style="display:block; margin-top:20px; background:var(--primary); color:white; padding:10px; border-radius:8px; text-decoration:none; font-weight:600; font-size:13px;">
                        🛍️ Tiếp tục mua sắm
                    </a>
                </div>

                <%-- Lịch sử mua hàng --%>
                <div>
                    <h3 style="margin-top: 0; margin-bottom: 16px; font-size: 18px;">📦 Lịch sử đơn hàng của bạn</h3>
                    <div class="card" style="padding: 0; overflow: hidden;">
                        <%
                            if (orders == null || orders.isEmpty()) {
                        %>
                            <div style="text-align: center; padding: 60px 20px; color: var(--text-muted);">
                                <div style="font-size: 48px; margin-bottom: 16px;">🛒</div>
                                <div style="font-size: 15px; font-weight: 600;">Bạn chưa mua đơn hàng nào.</div>
                                <a href="<%= request.getContextPath() %>/products" style="display:inline-block; margin-top:16px; background:var(--primary); color:white; padding:10px 24px; border-radius:8px; text-decoration:none; font-weight:600;">
                                    Mua sắm ngay
                                </a>
                            </div>
                        <%
                            } else {
                                for (Order o : orders) {
                                    String status = o.getStatus() != null ? o.getStatus() : "Đang xử lý";
                                    boolean isProcessing = "Đang xử lý".equals(status);
                                    boolean isShipping = "Đang giao".equals(status) || "Đã hoàn thành".equals(status) || "Đang vận chuyển".equals(status);
                                    boolean isInstallment = status.startsWith("Trả góp");
                                    boolean isConfirmed = "Đã nhận hàng".equals(status);
                                    boolean isError = "Không nhận được đơn".equals(status);
                                    boolean canAct = isProcessing || isShipping || isInstallment;

                                    // status badge class
                                    String badgeClass = "status-default";
                                    String badgeText = status;
                                    if (isProcessing || isInstallment) { badgeClass = "status-processing"; }
                                    else if (isShipping) { badgeClass = "status-shipping"; badgeText = "Đang vận chuyển"; }
                                    else if (isConfirmed) { badgeClass = "status-completed"; badgeText = "Đã giao thành công ✓"; }
                                    else if (isError) { badgeClass = "status-error"; badgeText = "Không nhận được hàng"; }

                                    // Step progress
                                    // step1=Đặt hàng, step2=Xử lý, step3=Vận chuyển, step4=Giao
                                    int step = 1;
                                    if (isShipping) step = 3;
                                    else if (isProcessing || isInstallment) step = 2;
                                    else if (isConfirmed) step = 4;
                                    else if (isError) step = 4;
                        %>
                        <div class="order-item-card">
                            <div class="order-product-info">
                                <%
                                    String imgSrc = (o.getProductImageUrl() != null && !o.getProductImageUrl().isEmpty())
                                        ? request.getContextPath() + "/images/" + o.getProductImageUrl()
                                        : "https://via.placeholder.com/68";
                                %>
                                <img src="<%= imgSrc %>" alt="<%= o.getProductName() %>">
                                <div class="order-details">
                                    <a href="<%= request.getContextPath() %>/product?id=<%= o.getProductId() %>" class="order-name">
                                        <%= o.getProductName() != null ? o.getProductName() : "Sản phẩm" %>
                                    </a>
                                    <span class="order-meta">
                                        Số lượng: <strong><%= o.getQuantity() %></strong>
                                        &nbsp;|&nbsp;
                                        Đơn giá: <strong>
                                            <%= (o.getTotalPrice() != null && o.getQuantity() > 0)
                                                ? String.format("%,d", o.getTotalPrice().divide(new java.math.BigDecimal(o.getQuantity()), java.math.RoundingMode.HALF_UP).intValue()) + " ₫"
                                                : "" %>
                                        </strong>
                                    </span>
                                    <span class="order-meta" style="color: var(--text-muted);">
                                        Ngày mua: <strong>
                                            <%
                                                if (o.getOrderDate() != null) {
                                                    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm");
                                                    out.print(sdf.format(o.getOrderDate()));
                                                }
                                            %>
                                        </strong>
                                    </span>

                                    <%-- Thanh tiến trình --%>
                                    <div class="step-track" style="margin-top: 8px; min-width: 200px;">
                                        <div class="step-dot <%= step >= 1 ? (isError ? "error" : "done") : "" %>"></div>
                                        <div class="step-line <%= step >= 2 ? (isError ? "" : "done") : "" %>"></div>
                                        <div class="step-dot <%= step >= 2 ? (isError ? "" : "done") : "" %>"></div>
                                        <div class="step-line <%= step >= 3 ? (isError ? "" : "done") : "" %>"></div>
                                        <div class="step-dot <%= step >= 3 ? (isError ? "" : "done") : "" %>"></div>
                                        <div class="step-line <%= step >= 4 ? (isError ? "" : "done") : "" %>"></div>
                                        <div class="step-dot <%= step >= 4 ? (isError ? "error" : "done") : "" %>"></div>
                                    </div>
                                    <div style="display:flex; gap: 24px; font-size: 10px; color: var(--text-muted); margin-top: 2px;">
                                        <span>Đặt hàng</span>
                                        <span style="margin-left:8px;">Xử lý</span>
                                        <span style="margin-left:12px;">Vận chuyển</span>
                                        <span>Giao hàng</span>
                                    </div>
                                </div>
                            </div>

                            <div class="order-actions-col">
                                <div class="order-total-price">
                                    Tổng: <%= o.getTotalPrice() != null ? String.format("%,d", o.getTotalPrice().intValue()) + " ₫" : "" %>
                                </div>
                                <span class="status-badge <%= badgeClass %>"><%= badgeText %></span>
                                <% if (canAct) { %>
                                <div class="order-action-btns">
                                    <form method="post" action="<%= request.getContextPath() %>/profile/order/action">
                                        <input type="hidden" name="orderId" value="<%= o.getOrderId() %>">
                                        <input type="hidden" name="action" value="confirmReceived">
                                        <button type="submit" class="btn-action-small btn-confirm-received">✓ Đã nhận hàng</button>
                                    </form>
                                    <form method="post" action="<%= request.getContextPath() %>/profile/order/action">
                                        <input type="hidden" name="orderId" value="<%= o.getOrderId() %>">
                                        <input type="hidden" name="action" value="reportError">
                                        <button type="submit" class="btn-action-small btn-report-error">✕ Chưa nhận được</button>
                                    </form>
                                </div>
                                <% } %>
                            </div>
                        </div>
                        <%
                                } // end for
                            } // end else
                        %>
                    </div>
                </div>
            </div>
        </div>

        <jsp:include page="includes/footer.jsp" />
    </body>
</html>

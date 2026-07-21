<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.User, model.Order, java.math.BigDecimal, java.util.List" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Trang quản lý - NovaTech</title>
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
                background: rgba(242, 137, 2, 0.05);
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
            
            /* Responsive table for latest orders */
            .orders-table {
                width: 100%;
                border-collapse: collapse;
            }
            .orders-table th, .orders-table td {
                padding: 12px;
                text-align: left;
                border-bottom: 1px solid var(--border);
                font-size: 13px;
            }
            .orders-table th {
                background: #f8f9fa;
                font-weight: 600;
                color: var(--text-main);
            }
        </style>
        <%-- Chart.js --%>
        <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    </head>
    <body>
        <%
            User currentUser = (User) session.getAttribute("currentUser");
            if (currentUser == null || !"ADMIN".equalsIgnoreCase(currentUser.getRole())) {
                response.sendRedirect(request.getContextPath() + "/login");
                return;
            }
            
            BigDecimal totalRevenue = (BigDecimal) request.getAttribute("totalRevenue");
            Integer totalOrders = (Integer) request.getAttribute("totalOrders");
            Integer totalUsers = (Integer) request.getAttribute("totalUsers");
            Integer totalProducts = (Integer) request.getAttribute("totalProducts");
            List<Object[]> monthlyRev = (List<Object[]>) request.getAttribute("monthlyRev");
            List<Order> latestOrders = (List<Order>) request.getAttribute("latestOrders");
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
                    <li class="sidebar-menu-item active">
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
                    <h1>Tổng quan thống kê</h1>
                </div>

                <!-- KPI Cards Grid -->
                <div class="admin-stats-grid">
                    <div class="stat-card">
                        <div class="stat-icon">💰</div>
                        <div class="stat-info">
                            <span class="stat-label">Doanh thu (Đã xong)</span>
                            <span class="stat-value"><%= String.format("%,d", totalRevenue != null ? totalRevenue.intValue() : 0) %> ₫</span>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon">📦</div>
                        <div class="stat-info">
                            <span class="stat-label">Tổng số đơn hàng</span>
                            <span class="stat-value"><%= totalOrders != null ? totalOrders : 0 %></span>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon">👥</div>
                        <div class="stat-info">
                            <span class="stat-label">Khách hàng thành viên</span>
                            <span class="stat-value"><%= totalUsers != null ? totalUsers : 0 %></span>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon">📱</div>
                        <div class="stat-info">
                            <span class="stat-label">Sản phẩm đang bán</span>
                            <span class="stat-value"><%= totalProducts != null ? totalProducts : 0 %></span>
                        </div>
                    </div>
                </div>

                <!-- Chart & Latest Orders Row -->
                <div class="dashboard-row">
                    <!-- Chart Section -->
                    <div class="chart-card">
                        <div class="chart-title">Thống kê doanh số các tháng gần đây (VNĐ)</div>
                        <div style="position: relative; height:240px; width: 100%;">
                            <canvas id="revenueChart"></canvas>
                        </div>
                    </div>

                    <!-- Latest Orders Section -->
                    <div class="dashboard-list-card">
                        <div class="dashboard-list-title">Đơn hàng vừa đặt</div>
                        <div style="flex: 1; overflow-y: auto;">
                            <table class="orders-table">
                                <thead>
                                    <tr>
                                        <th>Khách hàng</th>
                                        <th>Tổng tiền</th>
                                        <th>Trạng thái</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        if (latestOrders == null || latestOrders.isEmpty()) {
                                    %>
                                        <tr><td colspan="3" style="text-align:center; color:#999;">Chưa có đơn hàng nào</td></tr>
                                    <%
                                        } else {
                                            for (Order o : latestOrders) {
                                    %>
                                        <tr>
                                            <td>
                                                <div style="font-weight:600;"><%= o.getCustomerName() %></div>
                                                <div style="font-size:11px;color:#888;"><%= o.getCustomerPhone() %></div>
                                            </td>
                                            <td style="font-weight:700;color:var(--secondary);"><%= String.format("%,d", o.getTotalPrice().intValue()) %> đ</td>
                                            <td>
                                                <span class="dashboard-item-badge <%= "Đã hoàn thành".equals(o.getStatus()) ? "completed" : "pending" %>">
                                                    <%= o.getStatus() %>
                                                </span>
                                            </td>
                                        </tr>
                                    <%
                                            }
                                        }
                                    %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </main>
        </div>

        <script>
            // Prepare chart data
            <%
                StringBuilder labels = new StringBuilder("[");
                StringBuilder values = new StringBuilder("[");
                if (monthlyRev != null) {
                    for (int i = 0; i < monthlyRev.size(); i++) {
                        Object[] row = monthlyRev.get(i);
                        labels.append("\"").append(row[0]).append("\"");
                        values.append(((BigDecimal)row[1]).doubleValue());
                        if (i < monthlyRev.size() - 1) {
                            labels.append(",");
                            values.append(",");
                        }
                    }
                }
                labels.append("]");
                values.append("]");
            %>
            
            var ctx = document.getElementById('revenueChart').getContext('2d');
            var chart = new Chart(ctx, {
                type: 'bar',
                data: {
                    labels: <%= labels.toString() %>,
                    datasets: [{
                        label: 'Doanh thu',
                        data: <%= values.toString() %>,
                        backgroundColor: 'rgba(242, 137, 2, 0.75)',
                        borderColor: 'rgba(242, 137, 2, 1)',
                        borderWidth: 1.5,
                        borderRadius: 6
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: {
                            beginAtZero: true,
                            ticks: {
                                callback: function(value) {
                                    return (value / 1000000) + ' Tr';
                                }
                            }
                        }
                    },
                    plugins: {
                        legend: {
                            display: false
                        }
                    }
                }
            });
        </script>
    </body>
</html>

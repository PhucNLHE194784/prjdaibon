<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="model.User, model.Product, model.Category" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Quản lý sản phẩm - NovaTech</title>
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
            .btn-add {
                background: var(--primary);
                color: #ffffff;
                border: none;
                padding: 10px 20px;
                border-radius: 999px;
                font-size: 14px;
                font-weight: 600;
                cursor: pointer;
                text-decoration: none;
                display: inline-block;
                box-shadow: var(--shadow-sm);
                transition: all 0.2s ease;
            }
            .btn-add:hover {
                background: var(--primary-dark);
                box-shadow: var(--shadow-md);
                transform: translateY(-1px);
            }
            .content-body {
                background: var(--surface);
                padding: 24px;
                border-radius: var(--radius-md);
                box-shadow: var(--shadow-sm);
                border: 1px solid var(--border);
                overflow-x: auto;
            }
            .products-table {
                width: 100%;
                border-collapse: collapse;
                min-width: 1000px;
            }
            .products-table th,
            .products-table td {
                padding: 14px;
                text-align: left;
                border-bottom: 1px solid var(--border);
            }
            .products-table th {
                background: var(--background);
                font-weight: 600;
                color: var(--text-main);
                font-size: 13px;
                position: sticky;
                top: 0;
            }
            .products-table td {
                font-size: 14px;
                color: var(--text-muted);
            }
            .products-table tr:hover {
                background: rgba(242, 137, 2, 0.02);
            }
            .product-image {
                width: 60px;
                height: 60px;
                object-fit: contain;
                border-radius: var(--radius-sm);
                border: 1px solid var(--border);
                background: #f1f3f4;
            }
            .product-id {
                font-weight: 600;
                color: var(--primary);
            }
            .product-description {
                max-width: 200px;
                overflow: hidden;
                text-overflow: ellipsis;
                white-space: nowrap;
                color: var(--text-muted);
            }
            .btn-action {
                padding: 6px 12px;
                border: 1px solid var(--border);
                border-radius: 999px;
                font-size: 12px;
                font-weight: 600;
                cursor: pointer;
                transition: all 0.15s ease;
                background: #ffffff;
                color: var(--text-main);
            }
            .btn-view:hover {
                background: #f1f3f4;
            }
            .btn-edit:hover {
                background: #e8f0fe;
                color: #1a73e8;
                border-color: #1a73e8;
            }
            .btn-delete:hover {
                background: #fce8e6;
                color: #d93025;
                border-color: #d93025;
            }

            /* Modal CSS custom */
            .modal-backdrop {
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background: rgba(0, 0, 0, 0.5);
                display: none;
                align-items: center;
                justify-content: center;
                z-index: 1000;
                padding: 20px;
                backdrop-filter: blur(4px);
            }
            .modal-backdrop.show {
                display: flex;
            }
            .modal {
                background: var(--surface);
                width: 100%;
                max-width: 750px;
                max-height: 90vh;
                border-radius: var(--radius-md);
                box-shadow: var(--shadow-lg);
                display: flex;
                flex-direction: column;
                overflow: hidden;
                animation: zoomIn 0.2s ease-out;
            }
            @keyframes zoomIn {
                from { transform: scale(0.95); opacity: 0; }
                to { transform: scale(1); opacity: 1; }
            }
            .modal-header {
                padding: 16px 24px;
                border-bottom: 1px solid var(--border);
                display: flex;
                justify-content: space-between;
                align-items: center;
                background: #fafafa;
            }
            .modal-header h2 {
                margin: 0;
                font-size: 18px;
                font-weight: 700;
                color: var(--text-main);
            }
            .modal-close {
                border: none;
                background: transparent;
                font-size: 24px;
                cursor: pointer;
                color: var(--text-muted);
            }
            .modal-body {
                padding: 24px;
                overflow-y: auto;
                flex: 1;
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 16px;
            }
            .form-group {
                display: flex;
                flex-direction: column;
                gap: 6px;
            }
            .form-group.full-width {
                grid-column: span 2;
            }
            .form-group label {
                font-size: 13px;
                font-weight: 600;
                color: var(--text-main);
            }
            .form-group input, .form-group select, .form-group textarea {
                padding: 10px 12px;
                border: 1px solid var(--border);
                border-radius: var(--radius-sm);
                font-size: 14px;
                outline: none;
                transition: border-color 0.2s;
            }
            .form-group input:focus, .form-group select:focus, .form-group textarea:focus {
                border-color: var(--primary);
            }
            .modal-footer {
                padding: 16px 24px;
                border-top: 1px solid var(--border);
                display: flex;
                justify-content: flex-end;
                gap: 12px;
                background: #fafafa;
            }
            .btn-modal {
                padding: 10px 24px;
                border-radius: 999px;
                font-size: 14px;
                font-weight: 600;
                cursor: pointer;
                border: 1px solid var(--border);
            }
            .btn-modal-cancel {
                background: #ffffff;
                color: var(--text-main);
            }
            .btn-modal-submit {
                background: var(--primary);
                color: white;
                border-color: var(--primary);
            }
            
            /* Alert Styles */
            .alert {
                padding: 12px 16px;
                border-radius: var(--radius-sm);
                font-size: 14px;
                font-weight: 500;
                margin-bottom: 20px;
            }
            .alert-success {
                background: #e8f5e9;
                color: #2e7d32;
                border-left: 4px solid #4caf50;
            }
            .alert-error {
                background: #ffebee;
                color: #c62828;
                border-left: 4px solid #e53935;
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
            List<Product> products = (List<Product>) request.getAttribute("products");
            List<Category> categories = (List<Category>) request.getAttribute("categories");
            String success = request.getParameter("success");
            String error = request.getParameter("error");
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
                    <li class="sidebar-menu-item active">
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
                    <h1>Quản lý sản phẩm</h1>
                    <button type="button" class="btn-add" onclick="openAddModal()">+ Thêm sản phẩm</button>
                </div>
                <div class="content-body">
                    <!-- Filter buttons -->
                    <div class="category-filters" style="margin-bottom: 20px;">
                        <%
                            Integer selectedCategoryId = (Integer) request.getAttribute("selectedCategoryId");
                            if (selectedCategoryId == null) selectedCategoryId = 0;
                        %>
                        <a href="<%= request.getContextPath() %>/admin/products" 
                           class="brand-item <%= selectedCategoryId == 0 ? "active" : "" %>">
                            Tất cả
                        </a>
                        <%
                            if (categories != null) {
                                for (Category c : categories) {
                                    boolean isActive = (selectedCategoryId != null && selectedCategoryId.equals(c.getCategoryId()));
                        %>
                        <a href="<%= request.getContextPath() %>/admin/products?categoryId=<%= c.getCategoryId() %>" 
                           class="brand-item <%= isActive ? "active" : "" %>">
                            <%= c.getName() %>
                        </a>
                        <%
                                }
                            }
                        %>
                    </div>
                    
                    <%
                        if (success != null) {
                            String message = "";
                            if ("added".equals(success)) message = "Thêm sản phẩm thành công!";
                            else if ("updated".equals(success)) message = "Cập nhật sản phẩm thành công!";
                            else if ("deleted".equals(success)) message = "Xóa sản phẩm thành công!";
                    %>
                    <div class="alert alert-success"><%= message %></div>
                    <%
                        }
                        if (error != null) {
                            String message = "";
                            if ("invalid_price".equals(error)) message = "Định dạng giá không hợp lệ!";
                            else if ("missing_id".equals(error)) message = "Thiếu ID sản phẩm!";
                            else if ("not_found".equals(error)) message = "Không tìm thấy sản phẩm!";
                            else message = "Có lỗi xảy ra!";
                    %>
                    <div class="alert alert-error"><%= message %></div>
                    <%
                        }
                    %>
                    <table class="products-table">
                        <thead>
                            <tr>
                                <th style="width: 60px;">ID</th>
                                <th style="width: 80px;">Hình ảnh</th>
                                <th style="width: 180px;">Tên sản phẩm</th>
                                <th style="width: 110px;">Danh mục</th>
                                <th style="width: 110px;">Giá</th>
                                <th style="width: 120px;">RAM/ROM</th>
                                <th style="width: 160px;">CPU/Pin</th>
                                <th style="width: 140px;">Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                                if (products != null && !products.isEmpty()) {
                                    for (Product p : products) {
                            %>
                            <tr>
                                <td><span class="product-id">#<%= p.getProductId() %></span></td>
                                <td>
                                    <%
                                        if (p.getImageUrl() != null && !p.getImageUrl().isEmpty()) {
                                    %>
                                        <img src="<%= request.getContextPath() %>/images/<%= p.getImageUrl() %>" 
                                             alt="<%= p.getName() %>" class="product-image">
                                    <%
                                        } else {
                                    %>
                                        <div style="width:60px;height:60px;background:#eee;border-radius:6px;display:flex;align-items:center;justify-content:center;font-size:11px;color:#999;">No Image</div>
                                    <%
                                        }
                                    %>
                                </td>
                                <td><strong><%= p.getName() %></strong></td>
                                <td><%= p.getCategoryName() != null ? p.getCategoryName() : "-" %></td>
                                <td style="font-weight:600;color:var(--secondary);"><%= p.getPrice() != null ? String.format("%,d", p.getPrice().intValue()) + " ₫" : "-" %></td>
                                <td>
                                    <span class="spec-chip"><%= p.getRam() != null ? p.getRam() : "N/A" %></span> / 
                                    <span class="spec-chip"><%= p.getRom() != null ? p.getRom() : "N/A" %></span>
                                </td>
                                <td>
                                    <div style="font-size:11px;font-weight:600;"><%= p.getCpu() != null ? p.getCpu() : "-" %></div>
                                    <div style="font-size:11px;color:#888;"><%= p.getBattery() != null ? p.getBattery() : "-" %></div>
                                </td>
                                <td>
                                    <button class="btn-action btn-view" onclick="openViewModal(<%= p.getProductId() %>, '<%= p.getName().replace("'", "\\'") %>', '<%= p.getPrice() != null ? String.format("%,d", p.getPrice().intValue()) : "0" %>', '<%= p.getDescription() != null ? p.getDescription().replace("'", "\\'").replace("\"", "&quot;").replace("\n", "\\n").replace("\r", "") : "" %>', '<%= p.getImageUrl() != null ? p.getImageUrl().replace("'", "\\'") : "" %>', '<%= p.getCategoryName() != null ? p.getCategoryName().replace("'", "\\'") : "Chưa phân loại" %>', '<%= p.getAverageRating() != null ? String.format("%.1f", p.getAverageRating()) : "Chưa có" %>', '<%= p.getScreenSize() != null ? p.getScreenSize().replace("'", "\\'") : "-" %>', '<%= p.getOs() != null ? p.getOs().replace("'", "\\'") : "-" %>', '<%= p.getRearCamera() != null ? p.getRearCamera().replace("'", "\\'") : "-" %>', '<%= p.getFrontCamera() != null ? p.getFrontCamera().replace("'", "\\'") : "-" %>', '<%= p.getCpu() != null ? p.getCpu().replace("'", "\\'") : "-" %>', '<%= p.getRam() != null ? p.getRam().replace("'", "\\'") : "-" %>', '<%= p.getRom() != null ? p.getRom().replace("'", "\\'") : "-" %>', '<%= p.getBattery() != null ? p.getBattery().replace("'", "\\'") : "-" %>')">Xem</button>
                                    <button class="btn-action btn-edit" onclick="openEditModal(<%= p.getProductId() %>, '<%= p.getName().replace("'", "\\'") %>', '<%= p.getPrice() != null ? p.getPrice() : "" %>', '<%= p.getDescription() != null ? p.getDescription().replace("'", "\\'").replace("\"", "&quot;") : "" %>', '<%= p.getImageUrl() != null ? p.getImageUrl().replace("'", "\\'") : "" %>', <%= p.getCategoryId() != null ? p.getCategoryId() : "null" %>, '<%= p.getScreenSize() != null ? p.getScreenSize().replace("'", "\\'") : "" %>', '<%= p.getOs() != null ? p.getOs().replace("'", "\\'") : "" %>', '<%= p.getRearCamera() != null ? p.getRearCamera().replace("'", "\\'") : "" %>', '<%= p.getFrontCamera() != null ? p.getFrontCamera().replace("'", "\\'") : "" %>', '<%= p.getCpu() != null ? p.getCpu().replace("'", "\\'") : "" %>', '<%= p.getRam() != null ? p.getRam().replace("'", "\\'") : "" %>', '<%= p.getRom() != null ? p.getRom().replace("'", "\\'") : "" %>', '<%= p.getBattery() != null ? p.getBattery().replace("'", "\\'") : "" %>')">Sửa</button>
                                    <button class="btn-action btn-delete" onclick="confirmDelete(<%= p.getProductId() %>, '<%= p.getName().replace("'", "\\'") %>')">Xóa</button>
                                </td>
                            </tr>
                            <%
                                    }
                                } else {
                            %>
                            <tr>
                                <td colspan="8" style="text-align: center; padding: 40px; color: #999;">
                                    Chưa có sản phẩm nào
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

        <!-- Modal Thêm/Sửa sản phẩm -->
        <div class="modal-backdrop" id="productModal">
            <div class="modal">
                <div class="modal-header">
                    <h2 id="modalTitle">Thêm sản phẩm</h2>
                    <button type="button" class="modal-close" onclick="closeModal()">&times;</button>
                </div>
                <form method="post" action="<%= request.getContextPath() %>/admin/products/action" id="productForm" enctype="multipart/form-data">
                    <input type="hidden" name="action" id="formAction" value="add">
                    <input type="hidden" name="productId" id="formProductId">
                    <div class="modal-body">
                        <!-- Thông tin cơ bản -->
                        <div class="form-group">
                            <label>Tên sản phẩm *</label>
                            <input type="text" name="name" id="formName" required>
                        </div>
                        <div class="form-group">
                            <label>Giá (₫) *</label>
                            <input type="number" name="price" id="formPrice" min="0" step="1000" required>
                        </div>
                        <div class="form-group">
                            <label>Danh mục</label>
                            <select name="categoryId" id="formCategoryId">
                                <option value="">-- Chọn danh mục --</option>
                                <%
                                    if (categories != null) {
                                        for (Category c : categories) {
                                %>
                                <option value="<%= c.getCategoryId() %>"><%= c.getName() %></option>
                                <%
                                        }
                                    }
                                %>
                            </select>
                        </div>
                        <div class="form-group">
                            <label>Hình ảnh sản phẩm</label>
                            <input type="file" name="imageFile" id="formImageFile" accept="image/*">
                            <input type="hidden" name="imageUrl" id="formImageUrl">
                            <div id="imagePreview" style="margin-top: 10px; display: none;">
                                <img id="previewImg" src="" alt="Preview" style="max-width: 100px; max-height: 100px; border-radius: 6px; box-shadow: 0 2px 4px rgba(0,0,0,0.1);">
                            </div>
                        </div>

                        <!-- Thông số cấu hình Specs (TGDD style) -->
                        <div class="form-group">
                            <label>Kích thước màn hình</label>
                            <input type="text" name="screenSize" id="formScreenSize" placeholder="VD: 6.7 inch, Super Retina XDR">
                        </div>
                        <div class="form-group">
                            <label>Hệ điều hành</label>
                            <input type="text" name="os" id="formOs" placeholder="VD: iOS 17 hoặc Android 14">
                        </div>
                        <div class="form-group">
                            <label>Camera sau</label>
                            <input type="text" name="rearCamera" id="formRearCamera" placeholder="VD: Chính 48 MP & Phụ 12 MP">
                        </div>
                        <div class="form-group">
                            <label>Camera trước</label>
                            <input type="text" name="frontCamera" id="formFrontCamera" placeholder="VD: 12 MP">
                        </div>
                        <div class="form-group">
                            <label>Vi xử lý (CPU)</label>
                            <input type="text" name="cpu" id="formCpu" placeholder="VD: Apple A17 Pro 6 nhân">
                        </div>
                        <div class="form-group">
                            <label>RAM</label>
                            <input type="text" name="ram" id="formRam" placeholder="VD: 8 GB">
                        </div>
                        <div class="form-group">
                            <label>Bộ nhớ trong (ROM)</label>
                            <input type="text" name="rom" id="formRom" placeholder="VD: 256 GB">
                        </div>
                        <div class="form-group">
                            <label>Dung lượng Pin & Sạc</label>
                            <input type="text" name="battery" id="formBattery" placeholder="VD: 4422 mAh, Sạc nhanh 20W">
                        </div>
                        
                        <div class="form-group full-width">
                            <label>Mô tả sản phẩm</label>
                            <textarea name="description" id="formDescription" rows="4"></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn-modal btn-modal-cancel" onclick="closeModal()">Hủy</button>
                        <button type="submit" class="btn-modal btn-modal-submit">Lưu</button>
                    </div>
                </form>
            </div>
        </div>

        <!-- Modal Xem sản phẩm -->
        <div class="modal-backdrop" id="viewModal">
            <div class="modal" style="max-width: 650px;">
                <div class="modal-header">
                    <h2>Chi tiết sản phẩm <span id="viewProductId" style="color:var(--primary);"></span></h2>
                    <button type="button" class="modal-close" onclick="closeModal()">&times;</button>
                </div>
                <div class="modal-body" style="grid-template-columns: 1fr 1.2fr;">
                    <div id="viewProductImage" style="text-align: center;"></div>
                    <div>
                        <h3 id="viewProductName" style="margin-top:0; font-size:18px;"></h3>
                        <div style="margin-bottom: 12px;">
                            <span id="viewProductCategory" style="background:#e8f0fe; color:#1a73e8; padding:3px 8px; border-radius:4px; font-size:12px; font-weight:600;"></span>
                            <span id="viewProductRating" style="margin-left:8px; font-weight:700; color:#ffb300; font-size:13px;"></span>
                        </div>
                        <div id="viewProductPrice" style="font-size:20px; font-weight:800; color:var(--secondary); margin-bottom:16px;"></div>
                        
                        <!-- Specs sheet container -->
                        <div style="border-top: 1px solid var(--border); padding-top:12px;">
                            <h4 style="margin: 0 0 8px; font-size:13px; text-transform:uppercase; color:#888;">Thông số kỹ thuật</h4>
                            <table style="width:100%; font-size:12.5px; border-collapse:collapse;" id="viewSpecsTable">
                                <tr><td style="padding:4px 0; color:#777; width:40%;">Màn hình:</td><td id="viewSpecScreen" style="font-weight:500;"></td></tr>
                                <tr><td style="padding:4px 0; color:#777;">Hệ điều hành:</td><td id="viewSpecOs" style="font-weight:500;"></td></tr>
                                <tr><td style="padding:4px 0; color:#777;">Camera sau:</td><td id="viewSpecRearCam" style="font-weight:500;"></td></tr>
                                <tr><td style="padding:4px 0; color:#777;">Camera trước:</td><td id="viewSpecFrontCam" style="font-weight:500;"></td></tr>
                                <tr><td style="padding:4px 0; color:#777;">Chip (CPU):</td><td id="viewSpecCpu" style="font-weight:500;"></td></tr>
                                <tr><td style="padding:4px 0; color:#777;">RAM:</td><td id="viewSpecRam" style="font-weight:500;"></td></tr>
                                <tr><td style="padding:4px 0; color:#777;">Bộ nhớ trong:</td><td id="viewSpecRom" style="font-weight:500;"></td></tr>
                                <tr><td style="padding:4px 0; color:#777;">Pin, Sạc:</td><td id="viewSpecBattery" style="font-weight:500;"></td></tr>
                            </table>
                        </div>
                    </div>
                    <div class="form-group full-width" style="border-top:1px solid var(--border); padding-top:12px;">
                        <h4 style="margin: 0 0 6px; font-size:13px; text-transform:uppercase; color:#888;">Mô tả sản phẩm</h4>
                        <div id="viewProductDescription" style="font-size:13.5px; line-height:1.6; color:#555; white-space:pre-line;"></div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-modal btn-modal-cancel" onclick="closeModal()">Đóng</button>
                </div>
            </div>
        </div>

        <script>
            function openAddModal() {
                document.getElementById('modalTitle').textContent = 'Thêm sản phẩm';
                document.getElementById('formAction').value = 'add';
                document.getElementById('productForm').reset();
                document.getElementById('formProductId').value = '';
                document.getElementById('imagePreview').style.display = 'none';
                document.getElementById('productModal').classList.add('show');
            }

            // Preview ảnh khi chọn file
            document.getElementById('formImageFile').addEventListener('change', function(e) {
                var file = e.target.files[0];
                if (file) {
                    var reader = new FileReader();
                    reader.onload = function(e) {
                        document.getElementById('previewImg').src = e.target.result;
                        document.getElementById('imagePreview').style.display = 'block';
                    };
                    reader.readAsDataURL(file);
                } else {
                    document.getElementById('imagePreview').style.display = 'none';
                }
            });

            function openEditModal(id, name, price, description, imageUrl, categoryId, screenSize, os, rearCamera, frontCamera, cpu, ram, rom, battery) {
                document.getElementById('modalTitle').textContent = 'Sửa sản phẩm';
                document.getElementById('formAction').value = 'update';
                document.getElementById('formProductId').value = id;
                document.getElementById('formName').value = name;
                document.getElementById('formPrice').value = price;
                document.getElementById('formDescription').value = description || '';
                document.getElementById('formImageUrl').value = imageUrl || '';
                document.getElementById('formCategoryId').value = categoryId || '';
                
                // Specs fields
                document.getElementById('formScreenSize').value = screenSize || '';
                document.getElementById('formOs').value = os || '';
                document.getElementById('formRearCamera').value = rearCamera || '';
                document.getElementById('formFrontCamera').value = frontCamera || '';
                document.getElementById('formCpu').value = cpu || '';
                document.getElementById('formRam').value = ram || '';
                document.getElementById('formRom').value = rom || '';
                document.getElementById('formBattery').value = battery || '';

                document.getElementById('formImageFile').value = '';
                document.getElementById('imagePreview').style.display = 'none';
                if (imageUrl) {
                    document.getElementById('previewImg').src = '<%= request.getContextPath() %>/images/' + imageUrl;
                    document.getElementById('imagePreview').style.display = 'block';
                }
                document.getElementById('productModal').classList.add('show');
            }

            function closeModal() {
                document.getElementById('productModal').classList.remove('show');
                document.getElementById('viewModal').classList.remove('show');
            }

            function openViewModal(id, name, price, description, imageUrl, categoryName, rating, screenSize, os, rearCamera, frontCamera, cpu, ram, rom, battery) {
                document.getElementById('viewProductId').textContent = '#' + id;
                document.getElementById('viewProductName').textContent = name;
                document.getElementById('viewProductPrice').textContent = price + ' ₫';
                document.getElementById('viewProductCategory').textContent = categoryName;
                document.getElementById('viewProductRating').textContent = rating === 'Chưa có' ? 'Chưa có' : '★ ' + rating + ' / 5';
                document.getElementById('viewProductDescription').textContent = description || 'Chưa có mô tả';
                
                // Specs details
                document.getElementById('viewSpecScreen').textContent = screenSize || '-';
                document.getElementById('viewSpecOs').textContent = os || '-';
                document.getElementById('viewSpecRearCam').textContent = rearCamera || '-';
                document.getElementById('viewSpecFrontCam').textContent = frontCamera || '-';
                document.getElementById('viewSpecCpu').textContent = cpu || '-';
                document.getElementById('viewSpecRam').textContent = ram || '-';
                document.getElementById('viewSpecRom').textContent = rom || '-';
                document.getElementById('viewSpecBattery').textContent = battery || '-';
                
                var imageContainer = document.getElementById('viewProductImage');
                if (imageUrl && imageUrl.trim() !== '') {
                    imageContainer.innerHTML = '<img src="<%= request.getContextPath() %>/images/' + imageUrl + '" alt="' + name + '" style="max-width: 100%; max-height: 250px; border-radius: 8px; box-shadow:0 4px 12px rgba(0,0,0,0.1);">';
                } else {
                    imageContainer.innerHTML = '<div style="width:100%;height:200px;background:#eee;border-radius:8px;display:flex;align-items:center;justify-content:center;color:#999;">Không có hình ảnh</div>';
                }
                
                document.getElementById('viewModal').classList.add('show');
            }

            function confirmDelete(id, name) {
                if (confirm('Bạn có chắc chắn muốn xóa sản phẩm "' + name + '"?')) {
                    var form = document.createElement('form');
                    form.method = 'POST';
                    form.action = '<%= request.getContextPath() %>/admin/products/action';
                    
                    var actionInput = document.createElement('input');
                    actionInput.type = 'hidden';
                    actionInput.name = 'action';
                    actionInput.value = 'delete';
                    form.appendChild(actionInput);
                    
                    var idInput = document.createElement('input');
                    idInput.type = 'hidden';
                    idInput.name = 'productId';
                    idInput.value = id;
                    form.appendChild(idInput);
                    
                    document.body.appendChild(form);
                    form.submit();
                }
            }

            // Đóng modal khi click ra ngoài
            document.getElementById('productModal').addEventListener('click', function(e) {
                if (e.target === this) {
                    closeModal();
                }
            });
            
            document.getElementById('viewModal').addEventListener('click', function(e) {
                if (e.target === this) {
                    closeModal();
                }
            });
        </script>
    </body>
</html>

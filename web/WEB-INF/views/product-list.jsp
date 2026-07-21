<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Product, model.Category" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Danh sách điện thoại di động - NovaTech</title>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/css/common.css?v=2">
        <style>
            * { box-sizing: border-box; }
            body {
                font-family: 'Inter', sans-serif;
                margin: 0;
                background: var(--background);
                min-height: 100vh;
                display: flex;
                flex-direction: column;
            }

            .page {
                max-width: 1200px;
                width: 100%;
                margin: 24px auto 48px;
                padding: 0 16px;
                flex: 1;
            }

            .breadcrumb-bar {
                font-size: 13px;
                margin-bottom: 20px;
                color: var(--text-muted);
            }
            .breadcrumb-bar a {
                color: var(--primary);
                text-decoration: none;
                font-weight: 600;
            }
            .breadcrumb-bar a:hover { text-decoration: underline; }

            .main-layout {
                display: grid;
                grid-template-columns: 280px 1fr;
                gap: 24px;
            }
            @media (max-width: 900px) {
                .main-layout {
                    grid-template-columns: 1fr;
                }
            }

            /* Sidebar Filter */
            .sidebar-filter {
                background: var(--surface);
                padding: 24px;
                border-radius: var(--radius-md);
                box-shadow: var(--shadow-sm);
                border: 1px solid var(--border);
                align-self: start;
            }

            .filter-title {
                font-size: 16px;
                font-weight: 800;
                color: var(--text-main);
                margin-top: 0;
                margin-bottom: 20px;
                padding-bottom: 12px;
                border-bottom: 2px solid var(--border);
            }

            .filter-group {
                margin-bottom: 20px;
            }

            .filter-group-title {
                font-size: 13.5px;
                font-weight: 700;
                color: var(--text-main);
                margin-bottom: 8px;
                text-transform: uppercase;
                letter-spacing: 0.5px;
            }

            .filter-group input[type="text"],
            .filter-group input[type="number"],
            .filter-group select {
                width: 100%;
                padding: 10px 12px;
                border-radius: var(--radius-sm);
                border: 1px solid var(--border);
                font-size: 13.5px;
                background: #f8f9fa;
                color: var(--text-main);
                outline: none;
                transition: border-color 0.2s ease;
            }

            .filter-group input[type="text"]:focus,
            .filter-group input[type="number"]:focus,
            .filter-group select:focus {
                border-color: var(--primary);
                background: #ffffff;
            }

            .filter-price-inputs {
                display: flex;
                align-items: center;
                gap: 8px;
            }

            .filter-price-inputs input {
                flex: 1;
            }

            .filter-btn-submit {
                width: 100%;
                padding: 12px;
                border: none;
                background: var(--primary);
                color: #fff;
                border-radius: var(--radius-sm);
                font-weight: 700;
                cursor: pointer;
                font-size: 14px;
                transition: background 0.2s ease;
            }
            .filter-btn-submit:hover {
                background: var(--primary-dark);
            }

            /* Product Grid */
            .products-header-info {
                background: var(--surface);
                padding: 16px 20px;
                border-radius: var(--radius-md);
                border: 1px solid var(--border);
                box-shadow: var(--shadow-sm);
                margin-bottom: 16px;
                display: flex;
                justify-content: space-between;
                align-items: center;
            }
            
            .grid {
                display: grid;
                grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
                gap: 16px;
            }

            .card {
                background: var(--surface);
                border-radius: var(--radius-md);
                overflow: hidden;
                box-shadow: var(--shadow-sm);
                border: 1px solid var(--border);
                transition: transform 0.2s, box-shadow 0.2s;
                text-decoration: none;
                color: inherit;
                display: flex;
                flex-direction: column;
                position: relative;
            }

            .card:hover {
                transform: translateY(-4px);
                box-shadow: var(--shadow-md);
                border-color: var(--primary);
            }

            .card-image-box {
                width: 100%;
                height: 180px;
                background: #ffffff;
                display: flex;
                align-items: center;
                justify-content: center;
                padding: 16px;
                border-bottom: 1px solid #f9f9f9;
            }

            .card img {
                max-width: 100%;
                max-height: 100%;
                object-fit: contain;
                transition: transform 0.3s ease;
            }

            .card:hover img {
                transform: scale(1.05);
            }

            .card-body {
                padding: 14px;
                display: flex;
                flex-direction: column;
                flex: 1;
            }

            .card-title {
                font-size: 14px;
                font-weight: 700;
                color: var(--text-main);
                margin-bottom: 6px;
                line-height: 1.4;
                min-height: 40px;
                display: -webkit-box;
                -webkit-line-clamp: 2;
                -webkit-box-orient: vertical;
                overflow: hidden;
            }

            .card-price-row {
                display: flex;
                align-items: center;
                gap: 8px;
                margin-top: auto;
            }

            .card-price {
                color: var(--secondary);
                font-weight: 800;
                font-size: 15px;
            }

            .card-old-price {
                color: var(--text-muted);
                text-decoration: line-through;
                font-size: 12px;
            }
        </style>
    </head>
    <body>
        <%-- ========== HEADER ========== --%>
        <jsp:include page="includes/header.jsp" />

        <div class="page">
            <div class="breadcrumb-bar">
                <a href="<%= request.getContextPath() %>/home">Trang chủ</a> &gt;
                <span>Điện thoại di động</span>
            </div>

            <div class="main-layout">
                <!-- Sidebar filter (TGDD Style) -->
                <aside class="sidebar-filter">
                    <h3 class="filter-title">Bộ lọc tìm kiếm</h3>
                    <form method="get" action="<%= request.getContextPath() %>/products">
                        <!-- Giữ từ khóa tìm kiếm gốc nếu có -->
                        <input type="hidden" name="q" value="<c:out value='${q}'/>">
                        
                        <!-- Lọc Hãng (Category) -->
                        <div class="filter-group">
                            <label class="filter-group-title">Hãng sản xuất</label>
                            <select name="category">
                                <option value="">Tất cả hãng</option>
                                <c:forEach var="cat" items="${categories}">
                                    <option value="${cat.categoryId}" ${selectedCategory == cat.categoryId ? 'selected' : ''}>
                                        ${cat.name}
                                    </option>
                                </c:forEach>
                            </select>
                        </div>

                        <!-- Lọc Cấu hình RAM -->
                        <div class="filter-group">
                            <label class="filter-group-title">Bộ nhớ RAM</label>
                            <select name="ram">
                                <option value="">Tất cả RAM</option>
                                <option value="4 GB" ${param.ram == '4 GB' ? 'selected' : ''}>4 GB</option>
                                <option value="6 GB" ${param.ram == '6 GB' ? 'selected' : ''}>6 GB</option>
                                <option value="8 GB" ${param.ram == '8 GB' ? 'selected' : ''}>8 GB</option>
                                <option value="12 GB" ${param.ram == '12 GB' ? 'selected' : ''}>12 GB</option>
                            </select>
                        </div>

                        <!-- Lọc Cấu hình ROM -->
                        <div class="filter-group">
                            <label class="filter-group-title">Bộ nhớ trong (ROM)</label>
                            <select name="rom">
                                <option value="">Tất cả ROM</option>
                                <option value="128 GB" ${param.rom == '128 GB' ? 'selected' : ''}>128 GB</option>
                                <option value="256 GB" ${param.rom == '256 GB' ? 'selected' : ''}>256 GB</option>
                                <option value="512 GB" ${param.rom == '512 GB' ? 'selected' : ''}>512 GB</option>
                            </select>
                        </div>

                        <!-- Lọc Hệ điều hành (OS) -->
                        <div class="filter-group">
                            <label class="filter-group-title">Hệ điều hành (OS)</label>
                            <select name="os">
                                <option value="">Tất cả OS</option>
                                <option value="iOS" ${param.os == 'iOS' ? 'selected' : ''}>iOS</option>
                                <option value="Android" ${param.os == 'Android' ? 'selected' : ''}>Android</option>
                            </select>
                        </div>

                        <!-- Lọc Giá cả -->
                        <div class="filter-group">
                            <label class="filter-group-title">Khoảng giá (₫)</label>
                            <div class="filter-price-inputs">
                                <input type="number" name="minPrice" placeholder="Từ" value="${minPrice}" min="0">
                                <span class="filter-price-divider">-</span>
                                <input type="number" name="maxPrice" placeholder="Đến" value="${maxPrice}" min="0">
                            </div>
                        </div>

                        <!-- Sắp xếp -->
                        <div class="filter-group">
                            <label class="filter-group-title">Sắp xếp theo</label>
                            <select name="sort">
                                <option value="">Mới nhất</option>
                                <option value="price_asc" ${param.sort == 'price_asc' ? 'selected' : ''}>Giá từ thấp đến cao</option>
                                <option value="price_desc" ${param.sort == 'price_desc' ? 'selected' : ''}>Giá từ cao đến thấp</option>
                                <option value="name_asc" ${param.sort == 'name_asc' ? 'selected' : ''}>Tên từ A - Z</option>
                            </select>
                        </div>

                        <button type="submit" class="filter-btn-submit">Áp dụng lọc</button>
                    </form>
                </aside>

                <!-- Product List Section -->
                <section class="products-container">
                    <div class="products-header-info">
                        <div>
                            <span style="font-weight:700; color:var(--text-main); font-size:15px;">
                                Tìm thấy ${fn:length(products)} điện thoại
                            </span>
                            <c:if test="${not empty q}">
                                <span style="color:var(--text-muted); font-size:13px; margin-left:8px;">cho từ khóa "<c:out value='${q}'/>"</span>
                            </c:if>
                        </div>
                    </div>

                    <div class="grid">
                        <c:if test="${empty products}">
                            <div style="grid-column: span 3; text-align: center; padding: 60px; color: var(--text-muted); font-weight:600; background:white; border-radius:12px; border:1px solid var(--border);">
                                🔍 Không tìm thấy sản phẩm nào khớp với bộ lọc.
                            </div>
                        </c:if>
                        <c:forEach var="p" items="${products}">
                            <a class="card" href="${pageContext.request.contextPath}/product?id=${p.productId}">
                                <!-- Discount tag -->
                                <div class="discount-tag">-15%</div>
                                
                                <div class="card-image-box">
                                    <c:choose>
                                        <c:when test="${not empty p.imageUrl}">
                                            <img src="${pageContext.request.contextPath}/images/${p.imageUrl}" alt="${p.name}">
                                        </c:when>
                                        <c:otherwise>
                                            <img src="https://via.placeholder.com/300x300?text=No+Image" alt="No image">
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <div class="card-body">
                                    <div class="card-title">
                                        <c:out value="${p.name}"/>
                                    </div>
                                    
                                    <!-- Spec chips (TGDD style) -->
                                    <div class="spec-chips-container" style="margin-bottom: 12px;">
                                        <c:if test="${not empty p.ram}">
                                            <span class="spec-chip">RAM ${p.ram}</span>
                                        </c:if>
                                        <c:if test="${not empty p.rom}">
                                            <span class="spec-chip">ROM ${p.rom}</span>
                                        </c:if>
                                        <c:if test="${not empty p.battery}">
                                            <span class="spec-chip">${fn:substringBefore(p.battery, ',')}</span>
                                        </c:if>
                                    </div>

                                    <!-- Pricing -->
                                    <div class="card-price-row">
                                        <div class="card-price">
                                            <fmt:formatNumber value="${p.price}" type="currency" currencySymbol="" groupingUsed="true"/> ₫
                                        </div>
                                        <div class="card-old-price">
                                            <fmt:formatNumber value="${p.price * 1.15}" type="currency" currencySymbol="" groupingUsed="true"/> ₫
                                        </div>
                                    </div>

                                    <!-- Rating -->
                                    <div style="font-size:12px; margin-top:8px; color:#ffb300; font-weight:600;">
                                        <c:choose>
                                            <c:when test="${not empty p.averageRating}">
                                                ★ <fmt:formatNumber value="${p.averageRating}" maxFractionDigits="1"/> / 5
                                            </c:when>
                                            <c:otherwise>
                                                Chưa có đánh giá
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                    
                                    <!-- Checkbox comparison -->
                                    <label class="compare-btn-checkbox" style="margin-top: 10px;" onclick="event.stopPropagation();">
                                        <input type="checkbox" class="compare-checkbox" data-id="${p.productId}" data-name="${p.name}" data-img="${p.imageUrl}">
                                        So sánh sản phẩm
                                    </label>
                                </div>
                            </a>
                        </c:forEach>
                    </div>
                </section>
            </div>
        </div>

        <%-- ========== FOOTER ========== --%>
        <jsp:include page="includes/footer.jsp" />
    </body>
</html>

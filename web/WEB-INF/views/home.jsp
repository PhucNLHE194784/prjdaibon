<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>NovaTech - Hệ thống bán lẻ điện thoại di động chính hãng</title>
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

            .page {
                max-width: 1200px;
                margin: 20px auto 32px;
                padding: 0 16px;
                flex: 1;
            }

            /* Carousel / Banner */
            .banner-slider {
                display: grid;
                grid-template-columns: 2fr 1fr;
                gap: 16px;
                margin-bottom: 24px;
            }
            .main-slide {
                background: linear-gradient(135deg, #2d3e50, #1b2838);
                color: #ffffff;
                border-radius: var(--radius-md);
                padding: 32px;
                position: relative;
                overflow: hidden;
                box-shadow: var(--shadow-md);
                display: flex;
                flex-direction: column;
                justify-content: center;
                min-height: 220px;
            }
            .main-slide h1 {
                margin: 0 0 10px;
                font-size: 28px;
                font-weight: 800;
                color: #ffd400; /* TGDD Yellow */
                letter-spacing: -0.5px;
            }
            .main-slide p {
                margin: 0 0 20px;
                font-size: 14px;
                opacity: 0.9;
                line-height: 1.6;
                max-width: 70%;
            }
            .main-slide button {
                align-self: flex-start;
                border: none;
                padding: 10px 24px;
                border-radius: var(--radius-sm);
                background: var(--primary);
                color: #ffffff;
                font-weight: 700;
                cursor: pointer;
                box-shadow: var(--shadow-sm);
                transition: transform 0.2s;
            }
            .main-slide button:hover {
                transform: scale(1.03);
            }
            .main-slide::after {
                content: "⚡";
                position: absolute;
                right: 30px;
                bottom: -20px;
                font-size: 150px;
                opacity: 0.08;
                transform: rotate(15deg);
            }

            .side-banners {
                display: grid;
                grid-template-rows: 1fr 1fr;
                gap: 12px;
            }
            .side-banner {
                border-radius: var(--radius-md);
                padding: 16px;
                color: #ffffff;
                font-size: 13px;
                font-weight: 600;
                display: flex;
                align-items: center;
                box-shadow: var(--shadow-sm);
            }
            .side-banner.yellow-gradient {
                background: linear-gradient(135deg, #f28902, #ffb300);
                color: #212121;
            }
            .side-banner.dark-gradient {
                background: linear-gradient(135deg, #37474f, #263238);
            }

            .section-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-top: 32px;
                margin-bottom: 16px;
                border-bottom: 2px solid var(--border);
                padding-bottom: 8px;
            }
            .section-title {
                font-size: 18px;
                font-weight: 800;
                color: var(--text-main);
                text-transform: uppercase;
                margin: 0;
                position: relative;
            }
            .section-title::after {
                content: "";
                position: absolute;
                bottom: -10px;
                left: 0;
                width: 60px;
                height: 3px;
                background: var(--primary);
            }
            .section-more-link {
                font-size: 13px;
                color: var(--primary);
                text-decoration: none;
                font-weight: 600;
            }
            .section-more-link:hover {
                text-decoration: underline;
            }

            /* Product Grid */
            .product-grid {
                display: grid;
                grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
                gap: 16px;
                margin-bottom: 24px;
            }
            .card {
                background: #ffffff;
                border-radius: var(--radius-md);
                overflow: hidden;
                border: 1px solid var(--border);
                box-shadow: var(--shadow-sm);
                transition: transform 0.2s, box-shadow 0.2s;
                text-decoration: none;
                color: inherit;
                position: relative;
                display: flex;
                flex-direction: column;
            }
            .card:hover {
                transform: translateY(-4px);
                box-shadow: var(--shadow-md);
            }
            .card img {
                width: 100%;
                height: 180px;
                object-fit: contain;
                padding: 16px;
                background: #ffffff;
                border-bottom: 1px solid #f9f9f9;
                display: block;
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

            .info-banner {
                background: #ffffff;
                border-radius: var(--radius-md);
                border: 1px solid var(--border);
                padding: 20px;
                text-align: center;
                font-size: 13.5px;
                line-height: 1.6;
                color: var(--text-muted);
                margin-top: 36px;
                box-shadow: var(--shadow-sm);
            }
        </style>
    </head>
    <body>
        <%-- ========== HEADER ========== --%>
        <jsp:include page="includes/header.jsp" />

        <div class="page">
            <!-- Promo banner slider -->
            <div class="banner-slider">
                <div class="main-slide">
                    <h1>SĂN SALE ĐIỆN THOẠI ⚡ GIẢM ĐẾN 15%</h1>
                    <p>Mua các dòng điện thoại iPhone chính hãng, Samsung Galaxy S24 Series ưu đãi cực sốc. Trả góp 0% lãi suất, duyệt nhanh trong 5 phút!</p>
                    <button onclick="window.location='${pageContext.request.contextPath}/products'">Mua ngay</button>
                </div>
                <div class="side-banners">
                    <div class="side-banner yellow-gradient">
                        <div>
                            <div style="font-size:15px; font-weight:800; margin-bottom:4px;">💥 MÃ GIẢM GIÁ ĐẾN 500K</div>
                            Nhập mã <strong style="color:#d93025; background:white; padding:2px 6px; border-radius:4px;">NOVA2026</strong> khi đặt hàng!
                        </div>
                    </div>
                    <div class="side-banner dark-gradient">
                        <div>
                            <div style="font-size:14px; font-weight:800; margin-bottom:4px; color:#ffd400;">🔄 THU CŨ ĐỔI MỚI</div>
                            Trợ giá lên tới 2 Triệu đồng. Thủ tục nhanh chóng!
                        </div>
                    </div>
                </div>
            </div>

            <!-- Brand chips -->
            <div class="brand-bar">
                <a href="${pageContext.request.contextPath}/products" class="brand-item active">Tất cả hãng</a>
                <a href="${pageContext.request.contextPath}/products?category=1" class="brand-item">iPhone (Apple)</a>
                <a href="${pageContext.request.contextPath}/products?category=2" class="brand-item">Samsung</a>
                <a href="${pageContext.request.contextPath}/products?category=3" class="brand-item">Xiaomi</a>
                <a href="${pageContext.request.contextPath}/products?category=4" class="brand-item">Oppo</a>
            </div>

            <!-- Featured Products -->
            <div class="section-header">
                <h2 class="section-title">Sản phẩm nổi bật nhất</h2>
                <a href="${pageContext.request.contextPath}/products" class="section-more-link">Xem tất cả điện thoại</a>
            </div>
            
            <div class="product-grid">
                <c:if test="${empty featuredProducts}">
                    <div style="grid-column: span 4; text-align: center; padding: 40px; color: var(--text-muted);">Hiện chưa có sản phẩm để hiển thị.</div>
                </c:if>
                <c:forEach var="p" items="${featuredProducts}" varStatus="st">
                    <a class="card" href="${pageContext.request.contextPath}/product?id=${p.productId}">
                        <!-- Sale tag -->
                        <div class="discount-tag">-15%</div>
                        
                        <c:choose>
                            <c:when test="${not empty p.imageUrl}">
                                <img src="${pageContext.request.contextPath}/images/${p.imageUrl}" alt="${p.name}">
                            </c:when>
                            <c:otherwise>
                                <img src="https://via.placeholder.com/300x300?text=No+Image" alt="No image">
                            </c:otherwise>
                        </c:choose>
                        <div class="card-body">
                            <div class="card-title">
                                <c:out value="${p.name}"/>
                            </div>
                            
                            <!-- Spec chips (TGDD style) -->
                            <div class="spec-chips-container">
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

                            <!-- Star Rating -->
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
                        </div>
                    </a>
                </c:forEach>
            </div>

            <!-- TGDĐ style footer banner -->
            <div class="info-banner">
                <strong>NovaTech</strong> - Chuỗi cửa hàng bán lẻ điện thoại di động chính hãng uy tín hàng đầu. Cam kết mang đến cho quý khách hàng các sản phẩm điện thoại di động chất lượng tốt nhất cùng chính sách chăm sóc bảo hành ưu việt. Hệ thống hỗ trợ trả góp lãi suất 0% liên kết đa dạng ngân hàng.
            </div>
        </div>

        <%-- ========== FOOTER ========== --%>
        <jsp:include page="includes/footer.jsp" />
    </body>
</html>

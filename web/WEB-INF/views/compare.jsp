<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>So sánh sản phẩm - NovaTech</title>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/css/common.css?v=2">
        <style>
            .compare-container {
                max-width: 1200px;
                margin: 0 auto;
                padding: 24px 16px;
            }
            .back-link {
                display: inline-flex;
                align-items: center;
                gap: 8px;
                color: var(--primary);
                text-decoration: none;
                font-weight: 600;
                margin-bottom: 20px;
                font-size: 14px;
                transition: transform 0.2s ease;
            }
            .back-link:hover {
                transform: translateX(-4px);
            }
            .compare-title {
                font-size: 24px;
                font-weight: 800;
                color: var(--text-main);
                margin-bottom: 24px;
                display: flex;
                align-items: center;
                justify-content: space-between;
            }
            .compare-empty {
                text-align: center;
                padding: 80px 16px;
                color: var(--text-muted);
            }
            .compare-empty h2 {
                font-size: 20px;
                font-weight: 700;
                margin-bottom: 12px;
                color: var(--text-main);
            }
            .compare-empty p {
                font-size: 14px;
                margin-bottom: 24px;
            }
            .compare-empty-btn {
                background: var(--primary);
                color: white;
                border: none;
                padding: 12px 28px;
                border-radius: 999px;
                font-weight: 700;
                cursor: pointer;
                text-decoration: none;
                box-shadow: var(--shadow-sm);
                transition: all 0.2s;
            }
            .compare-empty-btn:hover {
                background: var(--primary-dark);
                box-shadow: var(--shadow-md);
            }
            .compare-table-wrapper {
                background: var(--surface);
                border-radius: var(--radius-md);
                border: 1px solid var(--border);
                box-shadow: var(--shadow-sm);
                overflow-x: auto;
                margin-bottom: 32px;
            }
            .compare-table {
                width: 100%;
                border-collapse: collapse;
            }
            .compare-table th, .compare-table td {
                padding: 16px;
                border: 1px solid var(--border);
                font-size: 13.5px;
                color: var(--text-main);
                vertical-align: middle;
            }
            .compare-table th {
                background: #f8f9fa;
                font-weight: 700;
                position: sticky;
                top: 0;
                z-index: 10;
            }
            .feature-title-col {
                width: 220px;
                text-align: left;
                font-weight: 700;
                background: #f8f9fa !important;
            }
            .compare-table td.feature-title {
                text-align: left;
                font-weight: 700;
                background: #fcfcfc;
                width: 220px;
                color: var(--text-muted);
            }
            .compare-header-card {
                position: relative;
                display: flex;
                flex-direction: column;
                align-items: center;
                text-align: center;
            }
            .btn-remove-compare {
                position: absolute;
                top: -8px;
                right: -8px;
                background: #f44336;
                color: white;
                border: none;
                width: 22px;
                height: 22px;
                border-radius: 50%;
                font-size: 11px;
                font-weight: bold;
                cursor: pointer;
                display: flex;
                align-items: center;
                justify-content: center;
                box-shadow: var(--shadow-sm);
                transition: transform 0.1s;
            }
            .btn-remove-compare:hover {
                transform: scale(1.1);
                background: #d32f2f;
            }
            .compare-table-img {
                width: 90px;
                height: 90px;
                object-fit: contain;
                background: #ffffff;
                border-radius: var(--radius-sm);
                border: 1px solid var(--border);
                margin-bottom: 10px;
            }
            .compare-table-price {
                font-size: 15px;
                font-weight: 700;
                color: var(--secondary);
                margin-top: 4px;
            }
            .compare-table-rating {
                color: #ffb300;
                font-weight: bold;
                font-size: 13px;
                margin-top: 4px;
            }
            .specs-group-row td {
                text-align: left;
                font-weight: 700;
                background: #eef2f6 !important;
                color: var(--primary) !important;
                font-size: 14px;
                padding: 10px 16px;
            }
            .spec-val-cell {
                text-align: center;
                line-height: 1.5;
            }
        </style>
    </head>
    <body>
        <%-- ========== HEADER ========== --%>
        <jsp:include page="includes/header.jsp" />

        <div class="compare-container">
            <a href="${pageContext.request.contextPath}/products" class="back-link">
                ← Quay lại danh sách sản phẩm
            </a>
            
            <c:choose>
                <c:when test="${empty comparedProducts}">
                    <div class="compare-empty">
                        <h2>Không có sản phẩm nào để so sánh</h2>
                        <p>Vui lòng quay lại danh sách sản phẩm và tích chọn hộp "So sánh" để bắt đầu đối chiếu.</p>
                        <a href="${pageContext.request.contextPath}/products" class="compare-empty-btn">Quay lại danh sách</a>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="compare-title">
                        So sánh chi tiết sản phẩm
                        <span style="font-size: 14px; font-weight: 500; color: var(--text-muted);">
                            Đối chiếu ${comparedProducts.size()} sản phẩm
                        </span>
                    </div>
                    
                    <div class="compare-table-wrapper">
                        <table class="compare-table">
                            <thead>
                                <tr>
                                    <th class="feature-title-col">Thông số</th>
                                    <c:forEach var="p" items="${comparedProducts}">
                                        <th>
                                            <div class="compare-header-card">
                                                <button class="btn-remove-compare" onclick="removeProductFromCompare(${p.productId})">✕</button>
                                                <a href="${pageContext.request.contextPath}/product?id=${p.productId}" style="text-decoration: none; color: inherit;">
                                                    <img class="compare-table-img" src="${pageContext.request.contextPath}/images/${p.imageUrl}" alt="${p.name}">
                                                    <div style="font-weight: 700; font-size: 14px; margin-bottom: 4px; line-height: 1.3; color: var(--text-main);"><c:out value="${p.name}"/></div>
                                                </a>
                                                <div class="compare-table-price">
                                                    <fmt:formatNumber value="${p.price}" type="number" groupingUsed="true"/> ₫
                                                </div>
                                                <div class="compare-table-rating">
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
                                        </th>
                                    </c:forEach>
                                </tr>
                            </thead>
                            <tbody>
                                <tr class="specs-group-row">
                                    <td colspan="${comparedProducts.size() + 1}">Thông số kỹ thuật chi tiết</td>
                                </tr>
                                <tr>
                                    <td class="feature-title">Màn hình</td>
                                    <c:forEach var="p" items="${comparedProducts}">
                                        <td class="spec-val-cell"><c:out value="${p.screenSize != null ? p.screenSize : '-'}"/></td>
                                    </c:forEach>
                                </tr>
                                <tr>
                                    <td class="feature-title">Hệ điều hành</td>
                                    <c:forEach var="p" items="${comparedProducts}">
                                        <td class="spec-val-cell"><c:out value="${p.os != null ? p.os : '-'}"/></td>
                                    </c:forEach>
                                </tr>
                                <tr>
                                    <td class="feature-title">Camera sau</td>
                                    <c:forEach var="p" items="${comparedProducts}">
                                        <td class="spec-val-cell"><c:out value="${p.rearCamera != null ? p.rearCamera : '-'}"/></td>
                                    </c:forEach>
                                </tr>
                                <tr>
                                    <td class="feature-title">Camera trước</td>
                                    <c:forEach var="p" items="${comparedProducts}">
                                        <td class="spec-val-cell"><c:out value="${p.frontCamera != null ? p.frontCamera : '-'}"/></td>
                                    </c:forEach>
                                </tr>
                                <tr>
                                    <td class="feature-title">Vi xử lý (CPU)</td>
                                    <c:forEach var="p" items="${comparedProducts}">
                                        <td class="spec-val-cell"><c:out value="${p.cpu != null ? p.cpu : '-'}"/></td>
                                    </c:forEach>
                                </tr>
                                <tr>
                                    <td class="feature-title">Bộ nhớ RAM</td>
                                    <c:forEach var="p" items="${comparedProducts}">
                                        <td class="spec-val-cell" style="font-weight: 700;"><c:out value="${p.ram != null ? p.ram : '-'}"/></td>
                                    </c:forEach>
                                </tr>
                                <tr>
                                    <td class="feature-title">Bộ nhớ trong (ROM)</td>
                                    <c:forEach var="p" items="${comparedProducts}">
                                        <td class="spec-val-cell" style="font-weight: 700;"><c:out value="${p.rom != null ? p.rom : '-'}"/></td>
                                    </c:forEach>
                                </tr>
                                <tr>
                                    <td class="feature-title">Dung lượng Pin, Sạc</td>
                                    <c:forEach var="p" items="${comparedProducts}">
                                        <td class="spec-val-cell"><c:out value="${p.battery != null ? p.battery : '-'}"/></td>
                                    </c:forEach>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <script>
        function removeProductFromCompare(id) {
            var comparedList = JSON.parse(localStorage.getItem('comparedProducts') || '[]');
            comparedList = comparedList.filter(function(item) { return item != id; });
            localStorage.setItem('comparedProducts', JSON.stringify(comparedList));
            
            if (comparedList.length === 0) {
                window.location.href = window.contextPath + '/compare';
            } else {
                var url = window.contextPath + '/compare?ids=' + comparedList.join(',');
                window.location.href = url;
            }
        }
        </script>

        <%-- ========== FOOTER ========== --%>
        <jsp:include page="includes/footer.jsp" />
    </body>
</html>

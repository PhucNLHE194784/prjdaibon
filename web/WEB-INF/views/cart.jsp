<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, model.CartItem, model.User" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Giỏ hàng của bạn - NovaTech</title>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/css/common.css?v=2">
        <style>
            .cart-container {
                display: grid;
                grid-template-columns: 2fr 1fr;
                gap: 24px;
                margin-top: 24px;
            }
            @media (max-width: 900px) {
                .cart-container {
                    grid-template-columns: 1fr;
                }
            }
            .cart-items-table {
                width: 100%;
                border-collapse: collapse;
                text-align: left;
                font-size: 14px;
            }
            .cart-items-table th {
                background: #f8f9fa;
                padding: 14px;
                font-weight: 600;
                color: var(--text-muted);
                border-bottom: 1px solid var(--border);
            }
            .cart-items-table td {
                padding: 14px;
                border-bottom: 1px solid var(--border);
                vertical-align: middle;
            }
            .cart-product-cell {
                display: flex;
                align-items: center;
                gap: 12px;
            }
            .cart-product-cell img {
                width: 50px;
                height: 50px;
                object-fit: contain;
                border-radius: var(--radius-sm);
                border: 1px solid var(--border);
            }
            .cart-product-name {
                font-weight: 600;
                color: var(--text-main);
                text-decoration: none;
            }
            .cart-product-name:hover {
                color: var(--primary);
            }
            .qty-control {
                display: inline-flex;
                align-items: center;
                border: 1px solid var(--border);
                border-radius: 4px;
                overflow: hidden;
            }
            .qty-btn {
                background: #f1f3f4;
                border: none;
                width: 28px;
                height: 28px;
                font-size: 16px;
                cursor: pointer;
                display: flex;
                align-items: center;
                justify-content: center;
                font-weight: bold;
            }
            .qty-btn:hover {
                background: #e8eaed;
            }
            .qty-input {
                width: 40px;
                height: 28px;
                border: none;
                border-left: 1px solid var(--border);
                border-right: 1px solid var(--border);
                text-align: center;
                font-size: 13px;
                outline: none;
            }
            .btn-remove {
                background: transparent;
                border: none;
                color: #f44336;
                cursor: pointer;
                font-size: 13px;
                font-weight: 500;
            }
            .btn-remove:hover {
                text-decoration: underline;
            }
            .checkout-card {
                padding: 20px;
            }
            .checkout-title {
                font-size: 18px;
                font-weight: 700;
                color: var(--text-main);
                margin-top: 0;
                margin-bottom: 18px;
                border-bottom: 1px solid var(--border);
                padding-bottom: 10px;
            }
            .checkout-summary-row {
                display: flex;
                justify-content: space-between;
                font-size: 14px;
                margin-bottom: 12px;
            }
            .checkout-total-row {
                display: flex;
                justify-content: space-between;
                font-size: 16px;
                font-weight: 700;
                color: var(--secondary);
                border-top: 1px solid var(--border);
                margin-top: 12px;
                padding-top: 12px;
            }
            .checkout-form-group {
                margin-top: 16px;
            }
            .checkout-form-label {
                display: block;
                font-size: 13px;
                font-weight: 600;
                color: var(--text-muted);
                margin-bottom: 6px;
            }
            .checkout-form-input {
                width: 100%;
                padding: 10px;
                border: 1px solid var(--border);
                border-radius: 6px;
                font-size: 13px;
                background: #f8f9fa;
                color: var(--text-main);
                outline: none;
            }
            .checkout-form-input:focus {
                border-color: var(--primary);
                background: #ffffff;
            }
            .btn-checkout-submit {
                width: 100%;
                background: var(--primary);
                color: white;
                border: none;
                padding: 12px;
                border-radius: 6px;
                font-size: 14px;
                font-weight: 700;
                cursor: pointer;
                margin-top: 20px;
                transition: background 0.2s;
            }
            .btn-checkout-submit:hover {
                background: var(--primary-dark);
            }
            
            /* Delivery & Payment Selection Styling (TGDD style) */
            .payment-methods {
                display: grid;
                grid-template-columns: 1fr 1fr;
                gap: 10px;
                margin-top: 6px;
            }
            .payment-option {
                border: 1px solid var(--border);
                border-radius: 6px;
                padding: 10px;
                text-align: center;
                font-size: 13px;
                font-weight: 600;
                cursor: pointer;
                transition: all 0.2s;
                background: #f8f9fa;
            }
            .payment-option.selected {
                border-color: var(--primary);
                background: rgba(242, 137, 2, 0.05);
                color: var(--primary);
            }
            .payment-option input {
                display: none;
            }

            .promo-input-container {
                display: flex;
                gap: 8px;
                margin-top: 6px;
            }
            .btn-promo-apply {
                padding: 10px 16px;
                background: #2d3e50;
                color: white;
                border: none;
                border-radius: 6px;
                font-size: 13px;
                font-weight: 700;
                cursor: pointer;
            }
            .btn-promo-apply:hover {
                background: #1b2838;
            }
            
            .qr-code-box {
                margin-top: 14px;
                border: 1px dashed var(--primary);
                border-radius: 8px;
                padding: 14px;
                text-align: center;
                background: rgba(242, 137, 2, 0.02);
                display: none;
            }
        </style>
    </head>
    <body>
        <%-- ========== HEADER ========== --%>
        <jsp:include page="includes/header.jsp" />

        <div class="page">
            <div class="breadcrumb-bar">
                <a href="<%= request.getContextPath() %>/home">Trang chủ</a> &gt;
                <span>Giỏ hàng</span>
            </div>

            <h2>Giỏ hàng của bạn</h2>

            <c:choose>
                <c:when test="${not empty cart}">
                    <div class="cart-container">
                        <%-- Danh sách sản phẩm trong giỏ --%>
                        <div class="card" style="padding: 0; overflow: hidden; align-self: start;">
                            <table class="cart-items-table">
                                <thead>
                                    <tr>
                                        <th>Sản phẩm</th>
                                        <th style="width: 110px;">Đơn giá</th>
                                        <th style="width: 130px; text-align: center;">Số lượng</th>
                                        <th style="width: 120px;">Thành tiền</th>
                                        <th style="width: 80px; text-align: center;">Xóa</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:set var="totalCartPrice" value="0"/>
                                    <c:forEach var="item" items="${cart}">
                                        <c:set var="itemTotalPrice" value="${item.product.price * item.quantity}"/>
                                        <c:set var="totalCartPrice" value="${totalCartPrice + itemTotalPrice}"/>
                                        <tr>
                                            <td>
                                                <div class="cart-product-cell">
                                                    <c:choose>
                                                        <c:when test="${item.product.imageUrl != null && !item.product.imageUrl.isEmpty()}">
                                                            <img src="<%= request.getContextPath() %>/images/${item.product.imageUrl}" alt="">
                                                        </c:when>
                                                        <c:otherwise>
                                                            <img src="https://via.placeholder.com/50" alt="">
                                                        </c:otherwise>
                                                    </c:choose>
                                                    <a href="<%= request.getContextPath() %>/product?id=${item.product.productId}" class="cart-product-name">
                                                        ${item.product.name}
                                                    </a>
                                                </div>
                                            </td>
                                            <td style="font-weight: 600;">
                                                <fmt:formatNumber value="${item.product.price}" type="number" groupingUsed="true"/> ₫
                                            </td>
                                            <td style="text-align: center;">
                                                <div class="qty-control">
                                                    <form method="post" action="<%= request.getContextPath() %>/cart/update" style="margin: 0; display: inline;">
                                                        <input type="hidden" name="productId" value="${item.product.productId}">
                                                        <input type="hidden" name="quantity" value="${item.quantity - 1}">
                                                        <button type="submit" class="qty-btn" ${item.quantity <= 1 ? 'disabled' : ''}>-</button>
                                                    </form>
                                                    <input type="text" class="qty-input" value="${item.quantity}" readonly>
                                                    <form method="post" action="<%= request.getContextPath() %>/cart/update" style="margin: 0; display: inline;">
                                                        <input type="hidden" name="productId" value="${item.product.productId}">
                                                        <input type="hidden" name="quantity" value="${item.quantity + 1}">
                                                        <button type="submit" class="qty-btn">+</button>
                                                    </form>
                                                </div>
                                            </td>
                                            <td style="font-weight: 700; color: var(--secondary);">
                                                <fmt:formatNumber value="${itemTotalPrice}" type="number" groupingUsed="true"/> ₫
                                            </td>
                                            <td style="text-align: center;">
                                                <form method="post" action="<%= request.getContextPath() %>/cart/remove" style="margin: 0;">
                                                    <input type="hidden" name="productId" value="${item.product.productId}">
                                                    <button type="submit" class="btn-remove">Xóa</button>
                                                </form>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>

                        <%-- Tóm tắt & Thanh toán (TGDD style) --%>
                        <div class="card checkout-card" style="align-self: start;">
                            <div class="checkout-title">Thông tin thanh toán</div>
                            <div class="checkout-summary-row">
                                <span>Tạm tính:</span>
                                <strong><span id="subtotalPrice" data-val="${totalCartPrice}"><fmt:formatNumber value="${totalCartPrice}" type="number" groupingUsed="true"/></span> ₫</strong>
                            </div>
                            <div class="checkout-summary-row">
                                <span>Giảm giá:</span>
                                <strong style="color: var(--secondary);"><span id="discountVal">0</span> ₫</strong>
                            </div>
                            <div class="checkout-summary-row">
                                <span>Phí vận chuyển:</span>
                                <strong style="color: #4caf50;">Miễn phí</strong>
                            </div>
                            <div class="checkout-total-row">
                                <span>Tổng số tiền:</span>
                                <span><span id="finalTotalPrice"><fmt:formatNumber value="${totalCartPrice}" type="number" groupingUsed="true"/></span> ₫</span>
                            </div>

                            <%-- Form thanh toán --%>
                            <c:choose>
                                <c:when test="${not empty currentUser}">
                                    <form method="post" action="<%= request.getContextPath() %>/cart/checkout" style="margin-top: 16px;">
                                        <!-- Khách hàng nhận hàng -->
                                        <div class="checkout-form-group">
                                            <label class="checkout-form-label">Tên người nhận hàng *</label>
                                            <input type="text" name="fullName" class="checkout-form-input" required 
                                                   value="${currentUser.fullName}" placeholder="Nhập họ tên đầy đủ">
                                        </div>
                                        <div class="checkout-form-group">
                                            <label class="checkout-form-label">Số điện thoại nhận hàng *</label>
                                            <input type="tel" name="phone" class="checkout-form-input" required placeholder="Nhập số điện thoại liên hệ">
                                        </div>
                                        <div class="checkout-form-group">
                                            <label class="checkout-form-label">Địa chỉ nhận hàng chi tiết *</label>
                                            <textarea name="address" class="checkout-form-input" rows="3" required placeholder="Số nhà, tên đường, phường/xã, quận/huyện..."></textarea>
                                        </div>

                                        <!-- Promo code section -->
                                        <div class="checkout-form-group">
                                            <label class="checkout-form-label">Nhập mã ưu đãi (Discount Code)</label>
                                            <div class="promo-input-container">
                                                <input type="text" name="promoCode" id="promoInput" class="checkout-form-input" style="flex:1;" placeholder="VD: NOVA2026">
                                                <button type="button" class="btn-promo-apply" onclick="applyPromoCode()">Áp dụng</button>
                                            </div>
                                            <div id="promoMessage" style="font-size:12px; margin-top:6px; font-weight:600;"></div>
                                        </div>

                                        <!-- Payment methods (TGDD style) -->
                                        <div class="checkout-form-group">
                                            <label class="checkout-form-label">Phương thức thanh toán</label>
                                            <div class="payment-methods">
                                                <label class="payment-option selected" id="optCOD" onclick="selectPayment('COD')">
                                                    💵 COD (Nhận hàng trả tiền)
                                                    <input type="radio" name="paymentMethod" value="COD" checked>
                                                </label>
                                                <label class="payment-option" id="optBank" onclick="selectPayment('Bank')">
                                                    💳 Chuyển khoản QR
                                                    <input type="radio" name="paymentMethod" value="Chuyển khoản">
                                                </label>
                                            </div>
                                        </div>

                                        <!-- QR code display box -->
                                        <div class="qr-code-box" id="bankQrBox">
                                            <div style="font-weight:700; font-size:12px; margin-bottom:8px; color:var(--primary);">QUÉT MÃ QR ĐỂ CHUYỂN KHOẢN</div>
                                            <img src="https://api.vietqr.io/image/970422-123456789-f0h7gD.jpg?amount=0&addInfo=NovaTech%20Order" id="qrImg" alt="VietQR code" style="max-width:150px; border-radius:6px;">
                                            <div style="font-size:11px; color:#666; margin-top:8px; line-height:1.4;">
                                                Ngân hàng MB Bank (970422)<br>
                                                STK: <strong>123456789</strong><br>
                                                Chủ TK: <strong>CONG TY NOVATECH</strong>
                                            </div>
                                        </div>

                                        <button type="submit" class="btn-checkout-submit">XÁC NHẬN ĐẶT HÀNG</button>
                                    </form>
                                </c:when>
                                <c:otherwise>
                                    <div style="margin-top: 24px; padding: 14px; background: #fff3cd; border: 1px solid #ffc107; border-radius: 6px; font-size: 13px; color: #856404; text-align: center; line-height: 1.5;">
                                        Bạn cần <a href="<%= request.getContextPath() %>/login" style="color: var(--primary); font-weight: 600; text-decoration: underline;">đăng nhập</a> để tiến hành đặt hàng thanh toán.
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="card" style="text-align: center; padding: 48px; border: 1px dashed var(--border);">
                        <div style="font-size: 48px; margin-bottom: 16px;">🛒</div>
                        <p style="color: var(--text-muted); font-size: 15px; margin-bottom: 24px;">Giỏ hàng của bạn đang trống!</p>
                        <a href="<%= request.getContextPath() %>/products" class="btn-primary" style="text-decoration: none; display: inline-block;">Quay lại mua sắm</a>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <script>
            function selectPayment(method) {
                document.querySelectorAll('.payment-option').forEach(function(opt) {
                    opt.classList.remove('selected');
                });
                
                var qrBox = document.getElementById('bankQrBox');
                if (method === 'COD') {
                    document.getElementById('optCOD').classList.add('selected');
                    document.getElementById('optCOD').querySelector('input').checked = true;
                    if(qrBox) qrBox.style.display = 'none';
                } else {
                    document.getElementById('optBank').classList.add('selected');
                    document.getElementById('optBank').querySelector('input').checked = true;
                    if(qrBox) qrBox.style.display = 'block';
                    updateQrCodeAmount();
                }
            }

            function applyPromoCode() {
                var code = document.getElementById('promoInput').value.trim();
                var msgDiv = document.getElementById('promoMessage');
                
                if (!code) {
                    msgDiv.style.color = 'red';
                    msgDiv.textContent = 'Vui lòng nhập mã giảm giá!';
                    return;
                }

                fetch('<%= request.getContextPath() %>/cart/discount?code=' + encodeURIComponent(code))
                    .then(function(res) { return res.json(); })
                    .then(function(data) {
                        if (data.success) {
                            msgDiv.style.color = '#2e7d32';
                            msgDiv.textContent = data.message;
                            
                            // Re-calculate totals
                            var subtotal = parseFloat(document.getElementById('subtotalPrice').getAttribute('data-val'));
                            var discountPercent = data.percent;
                            var maxDiscount = data.maxDiscount;
                            
                            var calculatedDiscount = subtotal * (discountPercent / 100);
                            if (calculatedDiscount > maxDiscount) {
                                calculatedDiscount = maxDiscount;
                            }
                            
                            var finalPrice = subtotal - calculatedDiscount;
                            if (finalPrice < 0) finalPrice = 0;
                            
                            // Update UI
                            document.getElementById('discountVal').textContent = calculatedDiscount.toLocaleString('vi-VN');
                            document.getElementById('finalTotalPrice').textContent = finalPrice.toLocaleString('vi-VN');
                            
                            // Update QR code amount if banking selected
                            updateQrCodeAmount(finalPrice);
                        } else {
                            msgDiv.style.color = 'red';
                            msgDiv.textContent = data.message;
                            
                            // Reset UI
                            var subtotal = parseFloat(document.getElementById('subtotalPrice').getAttribute('data-val'));
                            document.getElementById('discountVal').textContent = '0';
                            document.getElementById('finalTotalPrice').textContent = subtotal.toLocaleString('vi-VN');
                            
                            updateQrCodeAmount(subtotal);
                        }
                    })
                    .catch(function(err) {
                        console.error('Lỗi check discount:', err);
                    });
            }

            function updateQrCodeAmount(amountVal) {
                var finalTotalSpan = document.getElementById('finalTotalPrice');
                var val = amountVal;
                if (!val) {
                    var subtotal = document.getElementById('subtotalPrice').getAttribute('data-val');
                    var discount = parseFloat(document.getElementById('discountVal').textContent.replace(/\./g, '')) || 0;
                    val = parseFloat(subtotal) - discount;
                }
                var qrImg = document.getElementById('qrImg');
                if (qrImg) {
                    qrImg.src = 'https://api.vietqr.io/image/970422-123456789-f0h7gD.jpg?amount=' + val + '&addInfo=NovaTech%20Order';
                }
            }
        </script>

        <%-- ========== FOOTER ========== --%>
        <jsp:include page="includes/footer.jsp" />
    </body>
</html>

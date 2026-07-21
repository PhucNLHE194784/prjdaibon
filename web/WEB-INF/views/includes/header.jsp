<%-- 
    Header chung cho các trang
    Bao gồm: logo, search box, user menu
    Chỉ hiển thị replyBox khi có product (cho trang product-detail)
--%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.User, model.Product, java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    Product product = (Product) request.getAttribute("product");
%>
<header>
    <a href="<%= request.getContextPath() %>/home" class="logo">
        <div class="logo-icon">N</div>
        <span>NovaTech</span>
    </a>
    
    <div class="search-box">
        <form method="get" action="<%= request.getContextPath() %>/products" class="search-form" id="globalSearchForm">
            <input type="text" name="q" id="globalSearchInput" placeholder="Bạn muốn tìm gì hôm nay? (tên sản phẩm, hãng...)" class="search-input" value="<%= request.getParameter("q") != null ? request.getParameter("q") : "" %>" autocomplete="off">
            <button type="submit" class="search-btn">Tìm kiếm</button>
        </form>
        <div class="search-suggestions-dropdown" id="searchSuggestionsPanel"></div>
    </div>
    
    <div class="top-actions">
        <a href="<%= request.getContextPath() %>/cart" style="display: flex; align-items: center; gap: 6px; text-decoration: none; color: var(--text-main); font-weight: 600; margin-right: 18px; font-size: 14px;">
            🛒 Giỏ hàng
            <%
                List<model.CartItem> hCart = (List<model.CartItem>) session.getAttribute("cart");
                int cartCount = (hCart != null) ? hCart.stream().mapToInt(model.CartItem::getQuantity).sum() : 0;
            %>
            <span style="background: var(--secondary); color: white; border-radius: 50%; width: 18px; height: 18px; display: flex; align-items: center; justify-content: center; font-size: 10px;" id="cartBadgeCount"><%= cartCount %></span>
        </a>
        <%
            if (currentUser != null) {
                String displayName = currentUser.getFullName() != null && !currentUser.getFullName().isEmpty()
                        ? currentUser.getFullName()
                        : currentUser.getUsername();
                char initial = (displayName != null && !displayName.isEmpty())
                        ? Character.toUpperCase(displayName.charAt(0))
                        : 'U';
        %>
            <span class="welcome-text">Xin chào, <strong><%= displayName %></strong></span>
            <%
                if ("ADMIN".equalsIgnoreCase(currentUser.getRole())) {
            %>
                <span class="divider">|</span>
                <a href="<%= request.getContextPath() %>/admin/home" class="admin-link">Trang quản lý</a>
            <%
                }
            %>
            <div class="user-menu">
                <div class="user-icon"><%= initial %></div>
                <div class="user-dropdown">
                    <div class="user-dropdown-row"><strong>Tài khoản:</strong> <%= displayName %></div>
                    <a href="<%= request.getContextPath() %>/profile" style="display: block; padding: 8px 12px; text-decoration: none; color: var(--text-main); font-size: 13px; font-weight: 500; border-bottom: 1px solid var(--border);">👤 Trang cá nhân</a>
                    <a class="logout-btn" href="<%= request.getContextPath() %>/logout" style="margin-top: 4px;">Đăng xuất</a>
                </div>
            </div>
        <%
            } else {
        %>
            <a href="<%= request.getContextPath() %>/login" class="login-link-btn">Đăng nhập</a>
        <%
            }
        %>
    </div>

    <%-- Hộp trả lời bình luận - chỉ hiển thị khi có product (trang product-detail) --%>
    <% if (product != null) { %>
    <div id="replyBox" style="display:none;">
        <form class="quick-comment-row" method="post" action="<%= request.getContextPath() %>/comment/submit">
            <div class="quick-comment-input-wrapper">
                <input type="hidden" name="productId" value="<%= product.getProductId() %>">
                <input type="hidden" name="parentCommentId" id="replyParentId">
                <div style="font-size:12px;color:#757575;margin-bottom:4px;" id="replyToLabel"></div>
                <input type="text" id="replyContentInput" name="content" class="quick-comment-input"
                       maxlength="3000"
                       placeholder="Nhập nội dung bình luận...">
                <div class="quick-comment-count" id="replyCommentCount">0/3000</div>
            </div>
            <button type="submit" class="quick-comment-btn">Gửi</button>
        </form>
    </div>
    
    <%-- Hộp trả lời đánh giá - chỉ hiển thị khi có product (trang product-detail) --%>
    <div id="replyReviewBox" style="display:none;">
        <form class="quick-comment-row" method="post" action="<%= request.getContextPath() %>/review/submit">
            <div class="quick-comment-input-wrapper">
                <input type="hidden" name="productId" value="<%= product.getProductId() %>">
                <input type="hidden" name="parentReviewId" id="replyReviewParentId">
                <input type="hidden" name="rating" value="5">
                <div style="font-size:12px;color:#757575;margin-bottom:4px;" id="replyReviewToLabel"></div>
                <input type="text" id="replyReviewContentInput" name="comment" class="quick-comment-input"
                       maxlength="3000"
                       placeholder="Nhập nội dung trả lời đánh giá...">
                <div class="quick-comment-count" id="replyReviewCount">0/3000</div>
            </div>
            <button type="submit" class="quick-comment-btn">Gửi</button>
        </form>
    </div>
    <% } %>
</header>

<%-- JavaScript cho user menu dropdown - chỉ load một lần --%>
<script>
    (function() {
        var menu = document.querySelector('.user-menu');
        if (!menu) return;
        var icon = menu.querySelector('.user-icon');
        if (!icon) return;

        icon.addEventListener('click', function (e) {
            e.stopPropagation();
            menu.classList.toggle('open');
        });

        document.addEventListener('click', function () {
            menu.classList.remove('open');
        });
    })();
</script>

<!-- Thanh so sánh nổi (Floating Compare Bar) -->
<div class="compare-floating-bar" id="compareFloatingBar">
    <div class="compare-items-container" id="compareItemsContainer">
        <!-- Rendered dynamically by compare.js -->
    </div>
    <button class="compare-action-btn" onclick="goToComparePage()">So sánh ngay</button>
</div>

<script>
    window.contextPath = '<%= request.getContextPath() %>';
    
    // Autocomplete Search Suggest
    document.addEventListener("DOMContentLoaded", function() {
        var searchInput = document.getElementById("globalSearchInput");
        var panel = document.getElementById("searchSuggestionsPanel");
        if (!searchInput || !panel) return;
        
        searchInput.addEventListener("input", function() {
            var q = searchInput.value.trim();
            if (q.length < 2) {
                panel.style.display = "none";
                panel.innerHTML = "";
                return;
            }
            
            fetch(window.contextPath + "/search/suggest?q=" + encodeURIComponent(q))
                .then(function(res) { return res.json(); })
                .then(function(data) {
                    panel.innerHTML = "";
                    if ((!data.suggestions || data.suggestions.length === 0) && 
                        (!data.products || data.products.length === 0)) {
                        panel.style.display = "none";
                        return;
                    }
                    
                    panel.style.display = "flex";
                    
                    // Suggestions section
                    if (data.suggestions && data.suggestions.length > 0) {
                        var sect1 = document.createElement("div");
                        sect1.classList.add("suggest-section");
                        sect1.innerHTML = '<div class="suggest-section-title">Có phải bạn muốn tìm</div>';
                        data.suggestions.forEach(function(term) {
                            var link = document.createElement("a");
                            link.classList.add("suggest-term-link");
                            link.textContent = term;
                            link.href = window.contextPath + "/products?q=" + encodeURIComponent(term);
                            sect1.appendChild(link);
                        });
                        panel.appendChild(sect1);
                    }
                    
                    // Products section
                    if (data.products && data.products.length > 0) {
                        var sect2 = document.createElement("div");
                        sect2.classList.add("suggest-section");
                        sect2.innerHTML = '<div class="suggest-section-title">Sản phẩm gợi ý</div>';
                        data.products.forEach(function(p) {
                            var pItem = document.createElement("a");
                            pItem.classList.add("suggest-product-item");
                            pItem.href = window.contextPath + "/product?id=" + p.id;
                            
                            var imgUrl = p.imageUrl ? (window.contextPath + "/images/" + p.imageUrl) : "https://via.placeholder.com/48";
                            pItem.innerHTML = 
                                '<img src="' + imgUrl + '">' +
                                '<div class="suggest-product-info">' +
                                '   <div class="suggest-product-name">' + p.name + '</div>' +
                                '   <div class="suggest-product-price">' + p.formattedPrice + '</div>' +
                                '</div>';
                            sect2.appendChild(pItem);
                        });
                        panel.appendChild(sect2);
                    }
                })
                .catch(function(err) {
                    console.error("Lỗi search suggest:", err);
                });
        });
        
        // Hide panel when click outside
        document.addEventListener("click", function(e) {
            if (e.target !== searchInput && e.target !== panel && !panel.contains(e.target)) {
                panel.style.display = "none";
            }
        });
        
        searchInput.addEventListener("focus", function() {
            if (searchInput.value.trim().length >= 2) {
                panel.style.display = "flex";
            }
        });
    });
</script>
<script src="<%= request.getContextPath() %>/js/compare.js?v=2"></script>


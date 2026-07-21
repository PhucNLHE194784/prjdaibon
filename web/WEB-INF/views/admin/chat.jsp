<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, model.User" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Hộp thư hỗ trợ khách hàng - NovaTech</title>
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
            
            /* Chat dashboard layout */
            .main-content {
                flex: 1;
                display: grid;
                grid-template-columns: 320px 1fr;
                background: var(--background);
                min-height: calc(100vh - 60px);
            }
            .chat-partners-list {
                border-right: 1px solid var(--border);
                background: var(--surface);
                overflow-y: auto;
            }
            .chat-partner-item {
                display: flex;
                align-items: center;
                gap: 12px;
                padding: 16px;
                border-bottom: 1px solid var(--border);
                cursor: pointer;
                transition: background 0.2s;
            }
            .chat-partner-item:hover {
                background: var(--background);
            }
            .chat-partner-item.active {
                background: rgba(26, 115, 232, 0.05);
            }
            .partner-avatar {
                width: 42px;
                height: 42px;
                border-radius: 50%;
                background: linear-gradient(135deg, var(--primary), #8ab4f8);
                color: white;
                font-weight: bold;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 18px;
            }
            .partner-info {
                display: flex;
                flex-direction: column;
                gap: 4px;
                overflow: hidden;
            }
            .partner-name {
                font-weight: 600;
                font-size: 13px;
                color: var(--text-main);
                margin: 0;
            }
            .partner-last-msg {
                font-size: 12px;
                color: var(--text-muted);
                white-space: nowrap;
                overflow: hidden;
                text-overflow: ellipsis;
                margin: 0;
            }
            
            /* Chat window */
            .chat-window {
                display: flex;
                flex-direction: column;
                background: var(--surface);
            }
            .chat-header {
                padding: 16px 24px;
                border-bottom: 1px solid var(--border);
                font-weight: bold;
                font-size: 15px;
                color: var(--text-main);
                display: flex;
                align-items: center;
                gap: 10px;
            }
            .chat-messages-stream {
                flex: 1;
                padding: 24px;
                overflow-y: auto;
                background: #f8f9fa;
                display: flex;
                flex-direction: column;
                gap: 14px;
            }
            .message-bubble {
                max-width: 60%;
                padding: 12px 16px;
                border-radius: 12px;
                font-size: 13px;
                line-height: 1.5;
            }
            .message-bubble.incoming {
                background: white;
                color: var(--text-main);
                align-self: flex-start;
                border-bottom-left-radius: 2px;
                border: 1px solid var(--border);
            }
            .message-bubble.outgoing {
                background: var(--primary);
                color: white;
                align-self: flex-end;
                border-bottom-right-radius: 2px;
            }
            .chat-footer {
                padding: 16px 24px;
                border-top: 1px solid var(--border);
                background: var(--surface);
            }
            .chat-input-row {
                display: flex;
                gap: 12px;
            }
            .chat-input {
                flex: 1;
                padding: 12px;
                border: 1px solid var(--border);
                border-radius: 6px;
                outline: none;
                font-size: 13px;
                background: var(--background);
                color: var(--text-main);
            }
            .chat-input:focus {
                border-color: var(--primary);
            }
            .btn-send {
                background: var(--primary);
                color: white;
                border: none;
                padding: 0 20px;
                border-radius: 6px;
                font-weight: 600;
                font-size: 13px;
                cursor: pointer;
            }
            .btn-send:hover {
                opacity: 0.9;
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
                    <li class="sidebar-menu-item">
                        <a href="<%= request.getContextPath() %>/admin/users">Quản lý tài khoản</a>
                    </li>
                    <li class="sidebar-menu-item active">
                        <a href="<%= request.getContextPath() %>/admin/chat">Hộp thư hỗ trợ</a>
                    </li>
                </ul>
            </aside>

            <main class="main-content">
                <%-- Trái: Danh sách người nhắn tin --%>
                <div class="chat-partners-list">
                    <div style="padding: 16px; font-weight: 700; border-bottom: 1px solid var(--border); font-size: 14px;">Cuộc trò chuyện</div>
                    <div id="partnersContainer">
                        <c:forEach var="u" items="${chatPartners}">
                            <div class="chat-partner-item" data-id="${u.userId}" onclick="selectPartner(${u.userId}, '${u.fullName}')">
                                <div class="partner-avatar">${u.username.substring(0,1).toUpperCase()}</div>
                                <div class="partner-info">
                                    <div class="partner-name">${u.fullName}</div>
                                    <div class="partner-last-msg">${u.email}</div> <%-- Note: email here stores the last message --%>
                                </div>
                            </div>
                        </c:forEach>
                        <c:if test="${empty chatPartners}">
                            <div style="padding: 24px; text-align: center; color: var(--text-muted); font-size: 12px;">Chưa có hội thoại nào.</div>
                        </c:if>
                    </div>
                </div>

                <%-- Phải: Cửa sổ chat --%>
                <div class="chat-window">
                    <div class="chat-header" id="chatHeaderTitle">Chọn một cuộc trò chuyện để bắt đầu hỗ trợ</div>
                    <div class="chat-messages-stream" id="chatStream">
                        <div style="text-align: center; margin-top: 100px; color: var(--text-muted); font-size: 13px;">Hãy chọn khách hàng cần phản hồi tin nhắn bên menu trái.</div>
                    </div>
                    <div class="chat-footer" style="display: none;" id="chatFooterPanel">
                        <div class="chat-input-row">
                            <input type="text" id="chatInput" class="chat-input" placeholder="Nhập tin nhắn hỗ trợ..." onkeydown="if(event.key==='Enter') sendMessage()">
                            <button type="button" class="btn-send" onclick="sendMessage()">Gửi</button>
                        </div>
                    </div>
                </div>
            </main>
        </div>

        <script>
            var selectedPartnerId = null;
            var pollInterval = null;

            function selectPartner(userId, fullName) {
                selectedPartnerId = userId;
                
                // Active class highlight
                document.querySelectorAll('.chat-partner-item').forEach(function(item) {
                    item.classList.remove('active');
                });
                var activeItem = document.querySelector('.chat-partner-item[data-id="' + userId + '"]');
                if (activeItem) activeItem.classList.add('active');
                
                // Show panels
                document.getElementById('chatHeaderTitle').textContent = 'Hỗ trợ khách hàng: ' + fullName;
                document.getElementById('chatFooterPanel').style.display = 'block';
                
                // Fetch & Polling
                loadMessages();
                if (pollInterval) clearInterval(pollInterval);
                pollInterval = setInterval(loadMessages, 3000);
            }

            function loadMessages() {
                if (!selectedPartnerId) return;
                fetch('<%= request.getContextPath() %>/chat/history?partnerId=' + selectedPartnerId)
                    .then(function(res) { return res.json(); })
                    .then(function(data) {
                        var stream = document.getElementById('chatStream');
                        stream.innerHTML = '';
                        data.forEach(function(msg) {
                            var bubble = document.createElement('div');
                            bubble.classList.add('message-bubble');
                            if (msg.senderId === selectedPartnerId) {
                                bubble.classList.add('incoming');
                            } else {
                                bubble.classList.add('outgoing');
                            }
                            bubble.textContent = msg.content;
                            stream.appendChild(bubble);
                        });
                        stream.scrollTop = stream.scrollHeight;
                    })
                    .catch(function(err) {
                        console.error('Lỗi tải tin nhắn:', err);
                    });
            }

            function sendMessage() {
                var input = document.getElementById('chatInput');
                var text = input.value.trim();
                if (!text || !selectedPartnerId) return;
                
                var params = new URLSearchParams();
                params.append('partnerId', selectedPartnerId);
                params.append('content', text);
                
                fetch('<%= request.getContextPath() %>/chat/send', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    body: params
                })
                .then(function(res) { return res.json(); })
                .then(function(data) {
                    if (data.success) {
                        input.value = '';
                        loadMessages();
                    }
                })
                .catch(function(err) {
                    console.error('Lỗi gửi tin nhắn:', err);
                });
            }
        </script>
    </body>
</html>

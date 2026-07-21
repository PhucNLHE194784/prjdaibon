<%-- 
    Footer chung cho các trang
--%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.User" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
%>
<footer class="footer">
    <div class="footer-top">
        <div>
            <div class="footer-title">Tổng đài hỗ trợ</div>
            <ul class="footer-list">
                <li>Bán hàng: <strong>12345678</strong> (8:00 - 21:00)</li>
                <li>Hỗ trợ kỹ thuật: <strong>12345678</strong></li>
                <li>Phản ánh chất lượng dịch vụ: <strong>12345678</strong></li>
            </ul>
        </div>
        <div>
            <div class="footer-title">Chính sách & hỗ trợ</div>
            <ul class="footer-list">
                <li>Chính sách bảo hành</li>
                <li>Chính sách mua hàng online</li>
                <li>Chính sách bảo mật thông tin khách hàng</li>
            </ul>
        </div>
        <div>
            <div class="footer-title">Kết nối với NovaTech</div>
            <ul class="footer-list">
                <li>Facebook, Zalo, YouTube...</li>
                <li>Địa chỉ: Hà Nội - Việt Nam</li>
            </ul>
        </div>
    </div>
    <div class="footer-bottom">
        <span>© 2026 - NovaTech. All rights reserved.</span>
    </div>
</footer>

<!-- Khung Chat Bóng Nổi (Live Chat Bubble) -->
<div class="chat-bubble" id="liveChatBubble" onclick="toggleChatWidget()">💬</div>

<div class="chat-widget-card" id="liveChatWidget">
    <div style="background: var(--primary); color: white; padding: 12px 16px; font-weight: 700; font-size: 14px; display: flex; justify-content: space-between; align-items: center;">
        <span>Hỗ trợ trực tuyến NovaTech</span>
        <span style="cursor: pointer; font-size: 16px;" onclick="toggleChatWidget()">✕</span>
    </div>
    
    <%-- Chat Stream --%>
    <div id="widgetChatStream" style="flex: 1; padding: 12px; overflow-y: auto; background: #f8f9fa; display: flex; flex-direction: column; gap: 8px; font-size: 12px;">
        <% if (currentUser == null) { %>
            <div style="text-align: center; margin-top: 100px; color: var(--text-muted);">
                Bạn cần <a href="<%= request.getContextPath() %>/login" style="color: var(--primary); font-weight: 600; text-decoration: underline;">đăng nhập</a> để nhắn tin với hỗ trợ viên.
            </div>
        <% } else { %>
            <div style="text-align: center; color: var(--text-muted); font-size: 11px;">Đang kết nối với tư vấn viên...</div>
        <% } %>
    </div>
    
    <% if (currentUser != null) { %>
        <div style="padding: 10px; border-top: 1px solid var(--border); background: white; display: flex; gap: 8px;">
            <input type="text" id="widgetChatInput" placeholder="Nhập tin nhắn..." style="flex: 1; padding: 8px; border: 1px solid var(--border); border-radius: 4px; outline: none; font-size: 12px;" onkeydown="if(event.key==='Enter') sendWidgetMessage()">
            <button type="button" onclick="sendWidgetMessage()" style="background: var(--primary); color: white; border: none; padding: 6px 12px; border-radius: 4px; font-size: 12px; font-weight: bold; cursor: pointer;">Gửi</button>
        </div>
    <% } %>
</div>

<style>
    .chat-bubble {
        position: fixed;
        bottom: 24px;
        right: 24px;
        width: 56px;
        height: 56px;
        border-radius: 50%;
        background: var(--primary);
        box-shadow: 0 4px 16px rgba(0,0,0,0.2);
        display: flex;
        align-items: center;
        justify-content: center;
        color: white;
        font-size: 24px;
        cursor: pointer;
        z-index: 9999;
        transition: transform 0.2s;
    }
    .chat-bubble:hover {
        transform: scale(1.1);
    }
    .chat-widget-card {
        position: fixed;
        bottom: 90px;
        right: 24px;
        width: 320px;
        height: 400px;
        background: white;
        border: 1px solid var(--border);
        border-radius: 8px;
        box-shadow: var(--shadow-lg);
        display: none;
        flex-direction: column;
        z-index: 9999;
        overflow: hidden;
    }
    .widget-bubble {
        max-width: 80%;
        padding: 8px 12px;
        border-radius: 8px;
        line-height: 1.4;
    }
    .widget-bubble.incoming {
        background: white;
        color: var(--text-main);
        align-self: flex-start;
        border-bottom-left-radius: 2px;
        border: 1px solid var(--border);
    }
    .widget-bubble.outgoing {
        background: var(--primary);
        color: white;
        align-self: flex-end;
        border-bottom-right-radius: 2px;
    }
</style>

<script>
    var widgetPollInterval = null;
    var isWidgetOpen = false;

    function toggleChatWidget() {
        var card = document.getElementById('liveChatWidget');
        if (!card) return;
        
        isWidgetOpen = !isWidgetOpen;
        if (isWidgetOpen) {
            card.style.display = 'flex';
            loadWidgetMessages();
            <% if (currentUser != null) { %>
                if (widgetPollInterval) clearInterval(widgetPollInterval);
                widgetPollInterval = setInterval(loadWidgetMessages, 3000);
            <% } %>
        } else {
            card.style.display = 'none';
            if (widgetPollInterval) clearInterval(widgetPollInterval);
        }
    }

    function loadWidgetMessages() {
        <% if (currentUser == null) { return; } %>
        fetch('<%= request.getContextPath() %>/chat/history?partnerId=1') // ID 1 is Admin
            .then(function(res) { return res.json(); })
            .then(function(data) {
                var stream = document.getElementById('widgetChatStream');
                if (!stream) return;
                stream.innerHTML = '';
                
                if (data.length === 0) {
                    var tip = document.createElement('div');
                    tip.style.textAlign = 'center';
                    tip.style.color = '#757575';
                    tip.textContent = 'Chào bạn! Hãy đặt câu hỏi để chúng tôi hỗ trợ nhé.';
                    stream.appendChild(tip);
                }
                
                data.forEach(function(msg) {
                    var bubble = document.createElement('div');
                    bubble.classList.add('widget-bubble');
                    if (msg.senderId === 1) { // from admin
                        bubble.classList.add('incoming');
                    } else { // from user
                        bubble.classList.add('outgoing');
                    }
                    bubble.textContent = msg.content;
                    stream.appendChild(bubble);
                });
                stream.scrollTop = stream.scrollHeight;
            })
            .catch(function(err) {
                console.error('Lỗi load chat widget:', err);
            });
    }

    function sendWidgetMessage() {
        var input = document.getElementById('widgetChatInput');
        if (!input) return;
        var text = input.value.trim();
        if (!text) return;
        
        var params = new URLSearchParams();
        params.append('partnerId', 1);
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
                loadWidgetMessages();
            }
        })
        .catch(function(err) {
            console.error('Lỗi gửi chat widget:', err);
        });
    }
</script>


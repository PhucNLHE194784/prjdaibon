<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Đăng ký - NovaTech</title>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/css/common.css?v=2">
        <style>
            * { box-sizing: border-box; }
            body {
                font-family: 'Inter', sans-serif;
                margin: 0;
                padding: 0;
                min-height: 100vh;
                display: flex;
                align-items: center;
                justify-content: center;
                background: linear-gradient(135deg, #1a73e8, #8ab4f8, #e8f0fe);
                background-size: 200% 200%;
                animation: bgMove 10s ease infinite;
            }

            @keyframes bgMove {
                0% { background-position: 0% 50%; }
                50% { background-position: 100% 50%; }
                100% { background-position: 0% 50%; }
            }

            .container {
                width: 100%;
                max-width: 440px;
                margin: 40px 16px;
                background: rgba(255, 255, 255, 0.95);
                backdrop-filter: blur(10px);
                padding: 32px;
                border-radius: var(--radius-md);
                box-shadow: var(--shadow-lg);
                border: 1px solid var(--border);
                position: relative;
            }

            h2 {
                margin: 0 0 6px;
                text-align: center;
                font-size: 24px;
                color: var(--text-main);
                font-weight: 800;
                letter-spacing: -0.5px;
            }

            .subtitle {
                text-align: center;
                font-size: 14px;
                color: var(--text-muted);
                margin-bottom: 24px;
            }

            label {
                display: block;
                margin-top: 16px;
                font-size: 13px;
                color: var(--text-main);
                font-weight: 600;
            }

            .field {
                position: relative;
                margin-top: 6px;
            }

            .field input {
                width: 100%;
                padding: 10px 14px;
                border-radius: var(--radius-sm);
                border: 1px solid var(--border);
                font-size: 14px;
                background: var(--background);
                color: var(--text-main);
                outline: none;
                transition: all 0.2s ease;
            }

            .field input:focus {
                border-color: var(--primary);
                background: #ffffff;
                box-shadow: 0 0 0 4px rgba(26, 115, 232, 0.1);
            }

            button {
                width: 100%;
                padding: 12px;
                margin-top: 24px;
                border: none;
                border-radius: 999px;
                background: var(--primary);
                color: white;
                font-weight: 700;
                cursor: pointer;
                font-size: 14px;
                box-shadow: var(--shadow-sm);
                transition: all 0.2s ease;
            }

            button:hover {
                background: var(--primary-dark);
                transform: translateY(-1px);
                box-shadow: var(--shadow-md);
            }

            .error {
                color: #d93025;
                margin-top: 14px;
                text-align: center;
                font-size: 13px;
                background: #fce8e6;
                padding: 10px;
                border-radius: var(--radius-sm);
                border: 1px solid #fad2cf;
                font-weight: 500;
            }

            .link {
                text-align: center;
                margin-top: 18px;
                font-size: 13px;
                color: var(--text-muted);
            }

            a {
                color: var(--primary);
                text-decoration: none;
                font-weight: 600;
            }

            a:hover {
                text-decoration: underline;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <h2>Đăng ký</h2>
            <div class="subtitle">Tạo tài khoản mới tại NovaTech</div>
            <form method="post" action="${pageContext.request.contextPath}/register">
                <label>Tên đăng nhập *</label>
                <div class="field">
                    <input type="text" name="username" required autocomplete="username">
                </div>

                <label>Họ và tên</label>
                <div class="field">
                    <input type="text" name="fullName" autocomplete="name">
                </div>

                <label>Email</label>
                <div class="field">
                    <input type="email" name="email" autocomplete="email">
                </div>

                <label>Mật khẩu *</label>
                <div class="field">
                    <input type="password" name="password" required minlength="6" autocomplete="new-password">
                </div>

                <label>Xác nhận mật khẩu *</label>
                <div class="field">
                    <input type="password" name="confirmPassword" required minlength="6" autocomplete="new-password">
                </div>

                <button type="submit">Đăng ký</button>

                <%
                    String error = (String) request.getAttribute("error");
                    if (error != null && !error.isEmpty()) {
                %>
                    <div class="error"><%= error %></div>
                <%
                    }
                %>

                <div class="link">
                    Đã có tài khoản? <a href="${pageContext.request.contextPath}/login">Đăng nhập</a>
                </div>
            </form>
        </div>
    </body>
</html>


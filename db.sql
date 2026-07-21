CREATE DATABASE dai;
GO

USE dai;
GO

-- 1. Bảng Users (Người dùng)
CREATE TABLE Users (
    user_id INT PRIMARY KEY IDENTITY(1,1),
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL, 
    full_name NVARCHAR(100),
    email VARCHAR(100) UNIQUE,
    role VARCHAR(20) DEFAULT 'USER',
    created_at DATETIME DEFAULT GETDATE()
);
GO

-- 2. Bảng Categories (Danh mục)
CREATE TABLE Categories (
    category_id INT PRIMARY KEY IDENTITY(1,1),
    name NVARCHAR(100) NOT NULL UNIQUE,
    description NVARCHAR(MAX)
);
GO

-- 3. Bảng Products (Sản phẩm với thông số cấu hình TGDD)
CREATE TABLE Products (
    product_id INT PRIMARY KEY IDENTITY(1,1),
    name NVARCHAR(200) NOT NULL,
    price DECIMAL(10, 2) NOT NULL CHECK (price >= 0), 
    description NVARCHAR(MAX),
    image_url VARCHAR(255),
    category_id INT,
    created_at DATETIME DEFAULT GETDATE(),
    -- Cột thông số kỹ thuật (Specs)
    screen_size NVARCHAR(100) NULL,
    os NVARCHAR(100) NULL,
    rear_camera NVARCHAR(100) NULL,
    front_camera NVARCHAR(100) NULL,
    cpu NVARCHAR(100) NULL,
    ram NVARCHAR(50) NULL,
    rom NVARCHAR(50) NULL,
    battery NVARCHAR(100) NULL,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id) ON DELETE SET NULL
);
GO

-- 4. Bảng Reviews (Đánh giá sao)
CREATE TABLE Reviews (
    review_id INT PRIMARY KEY IDENTITY(1,1),
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment NVARCHAR(MAX),
    parent_review_id INT NULL, 
    like_count INT DEFAULT 0,
    created_at DATETIME DEFAULT GETDATE(),
    image_url VARCHAR(255) NULL,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (parent_review_id) REFERENCES Reviews(review_id) ON DELETE NO ACTION
);
GO

-- 5. Bảng Comments (Bình luận/Hỏi đáp)
CREATE TABLE Comments (
    comment_id INT PRIMARY KEY IDENTITY(1,1),
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    parent_comment_id INT NULL, 
    content NVARCHAR(MAX) NOT NULL,
    like_count INT DEFAULT 0,
    created_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (parent_comment_id) REFERENCES Comments(comment_id) ON DELETE NO ACTION 
);
GO

-- 6. Bảng DiscountCodes (Mã giảm giá)
CREATE TABLE DiscountCodes (
    code VARCHAR(50) PRIMARY KEY,
    percent_discount INT NOT NULL CHECK (percent_discount >= 0 AND percent_discount <= 100),
    max_discount DECIMAL(10, 2) NOT NULL DEFAULT 0,
    active BIT DEFAULT 1
);
GO

-- 7. Bảng Orders (Đơn hàng)
CREATE TABLE Orders (
    order_id INT PRIMARY KEY IDENTITY(1,1),
    user_id INT NOT NULL,
    customer_name NVARCHAR(100) NOT NULL,
    customer_phone VARCHAR(20) NOT NULL,
    customer_address NVARCHAR(255) NOT NULL,
    payment_method NVARCHAR(100) DEFAULT N'COD',
    discount_code VARCHAR(50) NULL,
    discount_amount DECIMAL(10, 2) DEFAULT 0,
    total_price DECIMAL(10, 2) NOT NULL,
    order_date DATETIME DEFAULT GETDATE(),
    status NVARCHAR(50) DEFAULT N'Chờ xử lý',
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (discount_code) REFERENCES DiscountCodes(code) ON DELETE SET NULL
);
GO

-- 8. Bảng OrderDetails (Chi tiết đơn hàng)
CREATE TABLE OrderDetails (
    detail_id INT PRIMARY KEY IDENTITY(1,1),
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE
);
GO

-- 9. Bảng Messages (Tin nhắn chat)
CREATE TABLE Messages (
    message_id INT PRIMARY KEY IDENTITY(1,1),
    sender_id INT NOT NULL,
    receiver_id INT NOT NULL,
    content NVARCHAR(MAX) NOT NULL,
    is_read BIT DEFAULT 0,
    created_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (sender_id) REFERENCES Users(user_id) ON DELETE NO ACTION,
    FOREIGN KEY (receiver_id) REFERENCES Users(user_id) ON DELETE NO ACTION
);
GO


-- --- THÊM DỮ LIỆU MẪU (INSERT DATA) ---

-- 1. Thêm Users
INSERT INTO Users (username, password, full_name, email, role) VALUES 
('admin', 'admin123', N'Quản Trị Viên', 'admin@system.com', 'ADMIN'),
('nguyenvana', '123456', N'Nguyễn Văn A', 'vana@gmail.com', 'USER'),
('lethib', '123456', N'Lê Thị B', 'lethib@gmail.com', 'USER');
GO

-- 2. Thêm Categories
INSERT INTO Categories (name, description) VALUES 
(N'Apple', N'Các dòng iPhone chính hãng VN/A'), 
(N'Samsung', N'Samsung Galaxy dòng S, A, Z'),
(N'Xiaomi', N'Điện thoại cấu hình cao giá rẻ'),
(N'Oppo', N'Chuyên gia selfie, thiết kế đẹp');
GO

-- 3. Thêm Products (Với thông số cấu hình chi tiết)
INSERT INTO Products (name, price, image_url, category_id, description, screen_size, os, rear_camera, front_camera, cpu, ram, rom, battery) VALUES 
-- Apple
(N'iPhone 15 Pro Max', 34000000, 'iphone15promax.jpg', 1, N'iPhone 15 Pro Max là siêu phẩm mới nhất của Apple với khung viền Titan siêu nhẹ, camera zoom quang học 5x.', N'6.7 inch, Super Retina XDR OLED', N'iOS 17', N'Chính 48 MP & Phụ 12 MP, 12 MP', N'12 MP', N'Apple A17 Pro 6 nhân', N'8 GB', N'256 GB', N'4422 mAh, Sạc nhanh 20W'),
(N'iPhone 15 Plus', 26000000, 'iphone15plus.jpg', 1, N'iPhone 15 Plus sở hữu màn hình Dynamic Island lớn 6.7 inch và dung lượng pin vượt trội cho cả ngày dài.', N'6.7 inch, Super Retina XDR OLED', N'iOS 17', N'Chính 48 MP & Phụ 12 MP', N'12 MP', N'Apple A16 Bionic 6 nhân', N'6 GB', N'128 GB', N'4383 mAh, Sạc nhanh 20W'),
(N'iPhone 14', 19000000, 'iphone14.jpg', 1, N'iPhone 14 là sự lựa chọn tối ưu với camera kép sắc nét, hiệu năng mạnh mẽ ổn định lâu dài.', N'6.1 inch, Super Retina XDR OLED', N'iOS 16', N'Chính 12 MP & Phụ 12 MP', N'12 MP', N'Apple A15 Bionic 6 nhân', N'6 GB', N'128 GB', N'3279 mAh, Sạc nhanh 20W'),
(N'iPhone 13', 14000000, 'apple-iphone-13-128gb-chinh-hang-vn-ahtml-3946-nssa-1024x1024-138922.jpg', 1, N'iPhone 13 mang lại hiệu năng đỉnh cao trong phân khúc giá hấp dẫn và cụm camera chéo độc đáo.', N'6.1 inch, Super Retina XDR OLED', N'iOS 15', N'Chính 12 MP & Phụ 12 MP', N'12 MP', N'Apple A15 Bionic 6 nhân', N'4 GB', N'128 GB', N'3240 mAh, Sạc nhanh 20W'),
(N'iPhone 16 Pro Max', 34990000, 'iphone-16-pro-max-1219-cycq-1024x1024-217855.jpg', 1, N'iPhone 16 Pro Max thiết kế Titan sa mạc mới, màn hình lớn hơn, nút Camera Control đột phá.', N'6.9 inch, Super Retina XDR OLED, 120Hz', N'iOS 18', N'Chính 48 MP & Phụ 48 MP, 12 MP', N'12 MP', N'Apple A18 Pro 6 nhân', N'8 GB', N'256 GB', N'4685 mAh, Sạc nhanh 25W'),
(N'iPhone 16 Plus', 25990000, 'iphone-15-256gbhtml-8046-kyub-1024x1024-197356.jpg', 1, N'iPhone 16 Plus sở hữu màn hình Dynamic Island lớn 6.7 inch và nút Điều khiển Camera tiện lợi.', N'6.7 inch, Super Retina XDR OLED', N'iOS 18', N'Chính 48 MP & Phụ 12 MP', N'12 MP', N'Apple A18 Bionic 6 nhân', N'8 GB', N'128 GB', N'4561 mAh, Sạc nhanh 20W'),
(N'iPhone 15 Pro', 24990000, 'iphone15pro.jpg', 1, N'iPhone 15 Pro viền Titan siêu nhẹ, nút Action thông minh, hiệu năng đồ họa cực đỉnh.', N'6.1 inch, Super Retina XDR OLED, 120Hz', N'iOS 17', N'Chính 48 MP & Phụ 12 MP, 12 MP', N'12 MP', N'Apple A17 Pro 6 nhân', N'8 GB', N'128 GB', N'3274 mAh, Sạc nhanh 20W'),
(N'iPhone 14 Pro Max', 26990000, 'iphone14promax.jpg', 1, N'iPhone 14 Pro Max đột phá với Dynamic Island độc đáo, camera 48 MP siêu nét.', N'6.7 inch, Super Retina XDR OLED, 120Hz', N'iOS 16', N'Chính 48 MP & Phụ 12 MP, 12 MP', N'12 MP', N'Apple A16 Bionic 6 nhân', N'6 GB', N'128 GB', N'4323 mAh, Sạc nhanh 20W'),

-- Samsung
(N'Samsung Galaxy S24 Ultra', 30000000, 's24ultra.jpg', 2, N'Samsung Galaxy S24 Ultra định nghĩa lại di động với quyền năng Galaxy AI thế hệ mới, camera 200 MP.', N'6.8 inch, Dynamic AMOLED 2X, QHD+', N'Android 14', N'Chính 200 MP & Phụ 50 MP, 12 MP, 10 MP', N'12 MP', N'Snapdragon 8 Gen 3 for Galaxy 8 nhân', N'12 GB', N'256 GB', N'5000 mAh, Sạc nhanh 45W'),
(N'Samsung Galaxy Z Fold 5', 35000000, 'zfold5.jpg', 2, N'Galaxy Z Fold5 mở ra kỷ nguyên gập đỉnh cao, hỗ trợ đắc lực đa nhiệm công việc với bút S-Pen.', N'Màn hình chính 7.6 inch, Dynamic AMOLED 2X', N'Android 13', N'Chính 50 MP & Phụ 12 MP, 10 MP', N'Màn hình ngoài 10 MP & Trong 4 MP', N'Snapdragon 8 Gen 2 for Galaxy 8 nhân', N'12 GB', N'256 GB', N'4400 mAh, Sạc nhanh 25W'),
(N'Samsung Galaxy A54 5G', 8500000, 'a54.jpg', 2, N'Galaxy A54 5G là đại diện xuất sắc của dòng A với thiết kế mặt lưng kính cao cấp, màn hình 120Hz mượt mà.', N'6.4 inch, Super AMOLED, Full HD+', N'Android 13', N'Chính 50 MP & Phụ 12 MP, 5 MP', N'32 MP', N'Exynos 1380 8 nhân', N'8 GB', N'128 GB', N'5000 mAh, Sạc nhanh 25W'),
(N'Samsung Galaxy S24 Plus', 22990000, 's24plus.jpg', 2, N'Samsung Galaxy S24+ nâng cấp màn hình QHD+ sắc nét, dung lượng pin lớn hơn cùng Galaxy AI.', N'6.7 inch, Dynamic AMOLED 2X, QHD+', N'Android 14', N'Chính 50 MP & Phụ 12 MP, 10 MP', N'12 MP', N'Exynos 2400 10 nhân', N'12 GB', N'256 GB', N'4900 mAh, Sạc nhanh 45W'),
(N'Samsung Galaxy S23 Ultra', 21990000, 's23ultra.jpg', 2, N'Siêu phẩm camera 200 MP và Zoom 100x đỉnh cao cùng hiệu năng bền bỉ từ Snapdragon 8 Gen 2.', N'6.8 inch, Dynamic AMOLED 2X, QHD+', N'Android 13', N'Chính 200 MP & Phụ 12 MP, 10 MP, 10 MP', N'12 MP', N'Snapdragon 8 Gen 2 for Galaxy', N'8 GB', N'256 GB', N'5000 mAh, Sạc nhanh 45W'),
(N'Samsung Galaxy Z Flip 5', 15990000, 'zflip5.jpg', 2, N'Điện thoại màn hình gập thời trang với màn hình ngoài Flex Window lớn 3.4 inch độc đáo.', N'Màn hình chính 6.7 inch, phụ 3.4 inch, Dynamic AMOLED 2X', N'Android 13', N'Chính 12 MP & Phụ 12 MP', N'10 MP', N'Snapdragon 8 Gen 2 for Galaxy', N'8 GB', N'256 GB', N'3700 mAh, Sạc nhanh 25W'),
(N'Samsung Galaxy A35 5G', 7990000, 'a35.jpg', 2, N'Galaxy A35 sở hữu mặt lưng kính cao cấp, camera chống rung OIS và màn hình Super AMOLED 120Hz.', N'6.6 inch, Super AMOLED, Full HD+', N'Android 14', N'Chính 50 MP & Phụ 8 MP, 5 MP', N'13 MP', N'Exynos 1380 8 nhân', N'8 GB', N'128 GB', N'5000 mAh, Sạc nhanh 25W'),
(N'Samsung Galaxy M54 5G', 10490000, 'm54.jpg', 2, N'Galaxy M54 nổi bật với camera 108 MP siêu sắc nét và dung lượng pin khổng lồ 6000 mAh.', N'6.7 inch, Super AMOLED Plus, 120Hz', N'Android 13', N'Chính 108 MP & Phụ 8 MP, 2 MP', N'32 MP', N'Exynos 1380 8 nhân', N'8 GB', N'256 GB', N'6000 mAh, Sạc nhanh 25W'),

-- Xiaomi
(N'Xiaomi 14', 21000000, 'xiaomi14.jpg', 3, N'Xiaomi 14 nâng cấp camera Leica Summilux đỉnh cao cùng vi xử lý siêu mạnh Snapdragon 8 Gen 3.', N'6.36 inch, AMOLED, 1.5K', N'Xiaomi HyperOS (Android 14)', N'Chính 50 MP & Phụ 50 MP, 50 MP', N'32 MP', N'Snapdragon 8 Gen 3 8 nhân', N'12 GB', N'512 GB', N'4610 mAh, Sạc nhanh 90W'),
(N'Redmi Note 13 Pro', 7000000, 'redminote13.jpg', 3, N'Redmi Note 13 Pro đem lại trải nghiệm camera 200 MP siêu độ phân giải trong mức giá cực kỳ dễ tiếp cận.', N'6.67 inch, AMOLED, Full HD+', N'Android 13', N'Chính 200 MP & Phụ 8 MP, 2 MP', N'16 MP', N'MediaTek Helio G99-Ultra 8 nhân', N'8 GB', N'128 GB', N'5000 mAh, Sạc nhanh 67W'),
(N'Xiaomi 14 Ultra', 29990000, 'xiaomi14ultra.jpg', 3, N'Flagship nhiếp ảnh Leica đỉnh cao với cảm biến 1 inch thay đổi khẩu độ vô cấp và 4 ống kính 50 MP.', N'6.73 inch, LTPO AMOLED, WQHD+', N'Xiaomi HyperOS (Android 14)', N'Chính 50 MP & Phụ 50 MP, 50 MP, 50 MP', N'32 MP', N'Snapdragon 8 Gen 3 8 nhân', N'16 GB', N'512 GB', N'5000 mAh, Sạc nhanh 90W'),
(N'Xiaomi Redmi Note 13 Pro+ 5G', 9990000, 'redminote13proplus.jpg', 3, N'Thiết kế màn hình cong sang trọng, chuẩn kháng nước IP68 và camera 200 MP sắc nét.', N'6.67 inch, AMOLED, 1.5K, 120Hz', N'Android 13', N'Chính 200 MP & Phụ 8 MP, 2 MP', N'16 MP', N'MediaTek Dimensity 7200-Ultra', N'8 GB', N'256 GB', N'5000 mAh, Sạc nhanh 120W'),
(N'Xiaomi POCO F6', 11490000, 'pocof6.jpg', 3, N'Quái thú hiệu năng phân khúc tầm trung với chip Snapdragon 8s Gen 3, màn hình AMOLED 1.5K.', N'6.67 inch, Flow AMOLED, 1.5K, 120Hz', N'Xiaomi HyperOS', N'Chính 50 MP & Phụ 8 MP', N'20 MP', N'Snapdragon 8s Gen 3 8 nhân', N'12 GB', N'256 GB', N'5000 mAh, Sạc nhanh 90W'),
(N'Xiaomi Redmi 13C', 3090000, 'redmi13c.jpg', 3, N'Điện thoại giá rẻ quốc dân với thiết kế vuông vắn, màn hình lớn 90Hz mượt mà.', N'6.74 inch, IPS LCD, 90Hz', N'Android 13', N'Chính 50 MP & Phụ 2 MP', N'8 MP', N'MediaTek Helio G85 8 nhân', N'4 GB', N'128 GB', N'5000 mAh, Sạc nhanh 18W'),

-- Oppo
(N'Oppo Reno 11 F', 9000000, 'reno11f.jpg', 4, N'OPPO Reno11 F 5G gây ấn tượng mạnh nhờ thiết kế vân kim sa lấp lánh và chuyên gia chụp ảnh selfie đẹp tự nhiên.', N'6.7 inch, AMOLED, Full HD+', N'Android 14 (ColorOS 14)', N'Chính 64 MP & Phụ 8 MP, 2 MP', N'32 MP', N'MediaTek Dimensity 7050 8 nhân', N'8 GB', N'256 GB', N'5000 mAh, Sạc nhanh 67W'),
(N'Oppo Find N3 5G', 41990000, 'findn3.jpg', 4, N'Siêu phẩm màn hình gập mỏng nhẹ nhất thế giới, camera Hasselblad cao cấp vượt giới hạn.', N'Màn hình chính 7.82 inch, phụ 6.31 inch, OLED', N'Android 13 (ColorOS 13)', N'Chính 48 MP & Phụ 48 MP, 64 MP', N'Màn hình ngoài 32 MP & Trong 20 MP', N'Snapdragon 8 Gen 2 8 nhân', N'16 GB', N'512 GB', N'4805 mAh, Sạc nhanh 67W'),
(N'Oppo Reno 11 Pro 5G', 12990000, 'reno11pro.jpg', 4, N'Chuyên gia nhiếp ảnh chân dung với cụm camera 50 MP cảm biến Sony cao cấp và sạc siêu tốc SuperVOOC.', N'6.7 inch, AMOLED, Full HD+, 120Hz', N'Android 14', N'Chính 50 MP & Phụ 32 MP, 8 MP', N'32 MP', N'MediaTek Dimensity 8200 8 nhân', N'12 GB', N'512 GB', N'4600 mAh, Sạc nhanh 80W'),
(N'Oppo A78', 6290000, 'oppoa78.jpg', 4, N'Điện thoại phổ thông thiết kế thời thượng mặt lưng chuyển màu, hỗ trợ sạc nhanh 67W.', N'6.43 inch, AMOLED, 90Hz', N'Android 13', N'Chính 50 MP & Phụ 2 MP', N'8 MP', N'Snapdragon 680 8 nhân', N'8 GB', N'256 GB', N'5000 mAh, Sạc nhanh 67W'),
(N'Oppo A58', 4990000, 'oppoa58.jpg', 4, N'Thiết kế gọn gàng, loa kép âm lượng lớn 300% và dung lượng pin dùng cực lâu.', N'6.72 inch, LTPS LCD, Full HD+', N'Android 13', N'Chính 50 MP & Phụ 2 MP', N'8 MP', N'MediaTek Helio G85 8 nhân', N'6 GB', N'128 GB', N'5000 mAh, Sạc nhanh 33W');
GO

-- 4. Thêm DiscountCodes
INSERT INTO DiscountCodes (code, percent_discount, max_discount, active) VALUES 
('NOVA2026', 10, 500000, 1),
('SALETGDD', 15, 1000000, 1),
('HELLOWORLD', 5, 200000, 1);
GO

-- 5. Cập nhật Reviews (khớp ID sản phẩm mới)
INSERT INTO Reviews (user_id, product_id, rating, comment, parent_review_id, like_count) VALUES 
(2, 1, 5, N'Đắt xắt ra miếng, màu titan quá đẹp!', NULL, 3),
(2, 5, 4, N'Chụp ảnh mặt trăng siêu nét, nhưng máy hơi to.', NULL, 5),
(2, 9, 5, N'Redmi Note 13 quá ngon trong tầm giá 7 triệu.', NULL, 8),
(1, 1, 5, N'Cảm ơn bạn đã đánh giá! Sản phẩm này đang rất được ưa chuộng.', 1, 2), 
(3, 5, 5, N'Mình cũng thấy camera rất tốt, đặc biệt là chế độ chụp đêm.', 2, 1); 
GO

-- 6. Thêm Comments
INSERT INTO Comments (user_id, product_id, content, parent_comment_id) VALUES 
(2, 2, N'Sản phẩm này có màu xám không shop?', NULL), 
(1, 2, N'Dạ bên em còn màu xám anh nhé.', 1);       
GO

-- 7. Thêm Orders mẫu
INSERT INTO Orders (user_id, customer_name, customer_phone, customer_address, payment_method, discount_code, discount_amount, total_price, status) VALUES
(2, N'Nguyễn Văn A', '0912345678', N'123 Đường Láng, Hà Nội', N'COD', 'NOVA2026', 500000, 33500000, N'Đã hoàn thành'),
(3, N'Lê Thị B', '0987654321', N'456 Lê Lợi, TP. Hồ Chí Minh', N'Chuyển khoản', NULL, 0, 19000000, N'Chờ xử lý');
GO

-- 8. Thêm OrderDetails mẫu
INSERT INTO OrderDetails (order_id, product_id, quantity, price) VALUES
(1, 1, 1, 34000000),
(2, 3, 1, 19000000);
GO

-- 9. Thêm tin nhắn mẫu
INSERT INTO Messages (sender_id, receiver_id, content, is_read) VALUES
(2, 1, N'Xin chào, tôi cần được tư vấn về chính sách mua iPhone trả góp.', 1),
(1, 2, N'Chào anh A, dạ thủ tục trả góp bên em cực kỳ đơn giản, chỉ cần CCCD thôi ạ.', 1),
(2, 1, N'Có cần chứng minh thu nhập không shop?', 0);
GO

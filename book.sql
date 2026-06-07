-- 1. Tạo Database tên là book
-- DROP DATABASE book;
CREATE DATABASE IF NOT EXISTS book;
USE book;

-- =========================================================================
-- KHỐI 1: SẢN PHẨM (SÁCH) & DANH MỤC (THỂ LOẠI)
-- =========================================================================

-- Bảng Danh mục / Thể loại sách (Ví dụ: Tiểu thuyết, Kỹ năng, Giáo trình...)
CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Bảng Sách (Thay thế cho products thông thường)
CREATE TABLE products (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    category_id INT,
    name VARCHAR(255) NOT NULL,       -- Tên sách
    image_url VARCHAR(500),          -- Ảnh bìa sách
    description TEXT,                -- Tóm tắt nội dung sách
    price DECIMAL(15, 2) NOT NULL DEFAULT 0.00, -- Giá bán lẻ trên web
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_product_category FOREIGN KEY (category_id) 
        REFERENCES categories(id) ON DELETE SET NULL
);
SELECT * FROM book.products where id = 1;
-- =========================================================================
-- KHỐI 2: QUẢN LÝ KHO SÁCH
-- =========================================================================

-- Bảng Nhà cung cấp / Nhà xuất bản / Đối tác cung ứng sách
CREATE TABLE suppliers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Bảng Quản lý tồn kho thực tế (Mỗi cuốn sách có 1 dòng tồn kho riêng)
CREATE TABLE inventories (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT UNIQUE NOT NULL,
    quantity INT NOT NULL DEFAULT 0,       -- Số lượng sách hiện còn trong kho
    minimum_stock INT NOT NULL DEFAULT 5,  -- Dưới số này hệ thống sẽ báo tồn kho sắp hết
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_inventory_product FOREIGN KEY (product_id) 
        REFERENCES products(id) ON DELETE CASCADE
);
SELECT * FROM inventories WHERE product_id = 1;
-- Bảng Đơn nhập hàng (Nhập sách từ Nhà xuất bản / Nhà cung cấp)
CREATE TABLE purchase_orders (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    supplier_id INT,
    total_amount DECIMAL(15, 2) NOT NULL DEFAULT 0.00, -- Tổng tiền đơn nhập
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_po_supplier FOREIGN KEY (supplier_id) 
        REFERENCES suppliers(id) ON DELETE RESTRICT
);

-- Bảng Chi tiết đơn nhập sách
CREATE TABLE purchase_order_details (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    purchase_order_id BIGINT NOT NULL,
    product_id BIGINT,
    quantity INT NOT NULL,          -- Số lượng cuốn sách nhập vào
    import_price DECIMAL(15, 2) NOT NULL, -- Giá vốn nhập sách (Dùng tính lợi nhuận)
    CONSTRAINT fk_pod_order FOREIGN KEY (purchase_order_id) 
        REFERENCES purchase_orders(id) ON DELETE CASCADE,
    CONSTRAINT fk_pod_product FOREIGN KEY (product_id) 
        REFERENCES products(id) ON DELETE SET NULL
);

-- =========================================================================
-- KHỐI 3: ĐƠN HÀNG (MUA SÁCH KHÔNG CẦN ĐĂNG NHẬP)
-- =========================================================================

-- Bảng Đơn đặt hàng từ Website
CREATE TABLE orders (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(255) NOT NULL,
    customer_phone VARCHAR(20) NOT NULL,
    customer_address VARCHAR(500) NOT NULL,
    total_price DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    order_status VARCHAR(50) NOT NULL DEFAULT 'PENDING',
    -- PENDING, PAID, DELIVERED, CANCELLED, FAILED
    payment_method VARCHAR(20) DEFAULT NULL,
    -- COD, VNPAY
    txn_ref VARCHAR(100) UNIQUE,
    -- mã giao dịch VNPay dùng để callback mapping
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
SELECT * FROM orders;
-- Bảng Chi tiết đơn đặt hàng (Các cuốn sách khách đã mua trong đơn đó)
CREATE TABLE order_details (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT NOT NULL,
    product_id BIGINT,
    quantity INT NOT NULL,          -- Số lượng sách khách mua
    price DECIMAL(15, 2) NOT NULL, -- Giá bán thực tế tại thời điểm mua
    CONSTRAINT fk_od_order FOREIGN KEY (order_id) 
        REFERENCES orders(id) ON DELETE CASCADE,
    CONSTRAINT fk_od_product FOREIGN KEY (product_id) 
        REFERENCES products(id) ON DELETE SET NULL
);


USE book;

-- =========================================================================
-- 1. INSERT DỮ LIỆU BẢNG CATEGORIES (THỂ LOẠI SÁCH)
-- =========================================================================
INSERT INTO categories (id, name) VALUES 
(1, 'Văn học & Tiểu thuyết'),
(2, 'Kinh doanh & Đầu tư'),
(3, 'Kỹ năng sống & Phát triển bản thân'),
(4, 'Sách Giáo khoa & Giáo trình'),
(5, 'Sách Học Ngoại Ngữ'),
(6, 'Truyện Tranh & Manga'),
(7, 'Khoa Học - Công Nghệ'),
(8, 'Lịch Sử - Triết Học'),
(9, 'Truyện Trinh Thám - Kinh Dị'),
(10, 'Sách Thiếu Nhi');


-- =========================================================================
-- 2. INSERT DỮ LIỆU BẢNG PRODUCTS (SÁCH)
-- =========================================================================
-- Lưu ý: imageUrl lưu đường dẫn ảo khớp với cấu hình static folder của Spring Boot
INSERT INTO products (id, category_id, name, image_url, description, price) VALUES 
(1, 1, 'Mắt Biếc - Nguyễn Nhật Ánh', '/images/mat-biec.jpg', 'Một trong những tác phẩm tiêu biểu và lãng mạn nhất của nhà văn Nguyễn Nhật Ánh.', 110000.00),
(2, 1, 'Nhà Giả Kim', '/images/nha-gia-kim.jpg', 'Cuốn sách bán chạy chỉ sau Kinh Thánh, giúp người đọc theo đuổi vận mệnh của mình.', 79000.00),
(3, 2, 'Nghĩ Giàu Và Làm Giàu', '/images/nghi-giau-lam-giau.jpg', 'Cuốn sách chỉ ra những nguyên tắc thành công cốt lõi của Napoleon Hill.', 125000.00),
(4, 3, 'Đắc Nhân Tâm', '/images/dac-nhan-tam.jpg', 'Cuốn sách nghệ thuật ứng xử hàng đầu mọi thời đại.', 86000.00),
(5, 4, 'Giáo trình Giải tích 1', '/images/giai-tich-1.jpg', 'Tài liệu học tập bắt buộc cho sinh viên khối ngành kỹ thuật.', 65000.00),
(6, 1, 'Cho Tôi Xin Một Vé Đi Tuổi Thơ', '/images/cho-toi-xin-mot-ve-di-tuoi-tho.jpg', 'Tác phẩm truyện dài nổi tiếng của Nguyễn Nhật Ánh giúp khơi lại những ký ức tuổi thơ hồn nhiên.', 85000.00),
(7, 1, 'Rừng Na Uy - Haruki Murakami', '/images/rung-na-uy.jpg', 'Một trong những cuốn tiểu thuyết hiện đại sâu sắc và nổi tiếng nhất của văn học Nhật Bản.', 145000.00),
(8, 1, 'Số Đỏ - Vũ Trọng Phụng', '/images/so-do.jpg', 'Tác phẩm văn học hiện thực trào phúng đỉnh cao của văn học Việt Nam trước cách mạng.', 68000.00),
(9, 1, 'Kiêu Hãnh Và Định Kiến', '/images/kieu-hanh-va-dinh-kien.jpg', 'Cuốn tiểu thuyết lãng mạn kinh điển của nữ nhà văn Jane Austen.', 120000.00),
(10, 2, 'Cha Giàu Cha Nghèo (Tập 1)', '/images/cha-giau-cha-ngheo-1.jpg', 'Cuốn sách thay đổi tư duy tài chính, định hình lại cách bạn nhìn nhận về tiền bạc của Robert Kiyosaki.', 98000.00),
(11, 2, 'Nhà Đầu Tư Thông Minh', '/images/nha-dau-tu-thong-minh.jpg', 'Cẩm nang hướng dẫn đầu tư giá trị kinh điển của Benjamin Graham được Warren Buffett khuyên đọc.', 195000.00),
(12, 2, 'Từ Tốt Đến Vĩ Đại - Jim Collins', '/images/tu-tot-den-vi-dai.jpg', 'Cuốn sách quản trị kinh doanh phân tích lý do các công ty bứt phá vượt bậc.', 160000.00),
(13, 2, 'Quốc Gia Khởi Nghiệp', '/images/quoc-gia-khoi-nghiep.jpg', 'Câu chuyện thần kỳ về sự phát triển kinh tế mạnh mẽ của đất nước Israel.', 115000.00),
(14, 3, 'Lối Sống Tối Giản Của Người Nhật', '/images/loi-song-toi-gian.jpg', 'Cách buông bỏ vật chất để tìm lại sự bình yên trong tâm hồn của tác giả Sasaki Fumio.', 75000.00),
(15, 3, 'Tuổi Trẻ Đáng Giá Bao Nhiêu?', '/images/tuoi-tre-dang-gia-bao-nhieu.jpg', 'Cuốn sách truyền cảm hứng học hỏi, trải nghiệm và đi tìm ước mơ của Rosie Nguyễn.', 80000.00),
(16, 3, 'Khéo Ăn Nói Sẽ Được Thiên Hạ', '/images/kheo-an-noi.jpg', 'Sách kỹ năng giao tiếp thực tế giúp bạn làm chủ mọi cuộc hội thoại trong cuộc sống.', 92000.00),
(17, 3, 'Đời Ngắn Đừng Ngủ Dài', '/images/doi-ngan-dung-ngu-dai.jpg', 'Những ghi chép ngắn gọn, súc tích đầy triết lý sống của Robin Sharma.', 85000.00),
(18, 4, 'Giáo trình Đại số tuyến tính', '/images/dai-so-tuyen-tinh.jpg', 'Tài liệu toán học cơ bản cấu trúc ma trận và không gian vector cho sinh viên.', 55000.00),
(19, 4, 'Giáo trình Kinh tế vĩ mô', '/images/kinh-te-vi-mo.jpg', 'Giáo trình cung cấp các kiến thức nền tảng về lạm phát, thất nghiệp, GDP.', 70000.00),
(20, 4, 'Bộ Sách Giáo Khoa Lớp 12', '/images/bo-sgk-12.jpg', 'Trọn bộ sách giáo khoa chuẩn chỉnh phục vụ kỳ thi Tốt nghiệp THPT quốc gia.', 280000.00),
(21, 5, 'Hack Não 1500 Từ Tiếng Anh', '/images/hack-nao-1500.jpg', 'Sách học từ vựng tiếng Anh theo phương pháp âm thanh tương tự thông minh.', 395000.00),
(22, 5, 'Giải Thích Ngữ Pháp Tiếng Anh', '/images/ngu-phap-mai-lan-huong.jpg', 'Cuốn sách gối đầu giường về ngữ pháp của tác giả Mai Lan Hương.', 130000.00),
(23, 5, 'Giáo trình Hán Ngữ Tập 1', '/images/han-ngu-1.jpg', 'Tài liệu học tiếng Trung cơ bản dành cho người mới bắt đầu.', 62000.00),
(24, 6, 'Doraemon Vol 1', '/images/doraemon-1.jpg', 'Huyền thoại chú mèo máy đến từ tương lai của tác giả Fujiko F. Fujio.', 25000.00),
(25, 6, 'Thám Tử Lừng Danh Conan - Tập 100', '/images/conan-100.jpg', 'Tập truyện đánh dấu cột mốc lịch sử trong hành trình phá án của Kudo Shinichi.', 30000.00),
(26, 6, 'One Piece - Tập 101', '/images/one-piece-101.jpg', 'Hành trình chinh phục kho báu vĩ đại của băng hải tặc Mũ Rơm tại đảo Wano.', 35000.00),
(27, 7, 'Lược Sử Thời Gian - Stephen Hawking', '/images/luoc-su-thoi-gian.jpg', 'Cuốn sách khoa học phổ thông nổi tiếng lý giải về vũ trụ, lỗ đen và thời gian.', 115000.00),
(28, 7, 'Clean Code: A Handbook of Agile Software Craftsmanship', '/images/clean-code.jpg', 'Cuốn sách bắt buộc phải đọc dành cho các lập trình viên muốn viết code sạch.', 450000.00),
(29, 7, 'Cuộc Cách Mạng Công Nghiệp Lần Thứ Tư', '/images/cach-mang-40.jpg', 'Bức tranh toàn cảnh về sự bùng nổ của Trí tuệ nhân tạo (AI), IoT và Big Data.', 110000.00),
(30, 8, 'Sapiens: Lược Sử Loài Người', '/images/sapiens.jpg', 'Tác phẩm xuất sắc của Yuval Noah Harari tổng hợp lại toàn bộ hành trình tiến hóa của nhân loại.', 190000.00),
(31, 8, 'Đại Việt Sử Ký Toàn Thư', '/images/dai-viet-su-ky.jpg', 'Bộ chính sử cổ nhất còn lưu giữ nguyên vẹn của nền sử học Việt Nam.', 350000.00),
(32, 8, 'Ý Chí Khống Chế Mọi Thứ - Friedrich Nietzsche', '/images/triet-hoc-nietche.jpg', 'Tuyển tập các tiểu luận sâu sắc về triết học phương Tây.', 140000.00),
(33, 9, 'Phía Sau Nghi Can X', '/images/phia-sau-nghi-can-x.jpg', 'Kiệt tác trinh thám đấu trí nghẹt thở của nhà văn Nhật Bản Higashino Keigo.', 110000.00),
(34, 9, 'Sự Im Lặng Của Bầy Cừu', '/images/su-im-lang-cua-bay-cuu.jpg', 'Cuốn tiểu thuyết trinh thám kinh dị tâm lý tội phạm rùng rợn kinh điển.', 125000.00),
(35, 9, 'Sherlock Holmes (Trọn bộ 3 tập)', '/images/sherlock-holmes-boxset.jpg', 'Bộ tiểu thuyết phá án bất hủ mọi thời đại của Conan Doyle.', 320000.00),
(36, 10, 'Totto-chan Bên Cửa Sổ', '/images/totto-chan.jpg', 'Cuốn sách giáo dục thiếu nhi xuất sắc về ngôi trường mơ ước Tomoe.', 95000.00),
(37, 10, 'Dế Mèn Phiêu Lưu Ký', '/images/de-men.jpg', 'Tác phẩm văn học thiếu nhi kinh điển nuôi dưỡng tâm hồn của Tô Hoài.', 55000.00),
(38, 10, 'Chuyện Con Mèo Dạy Hải Âu Bay', '/images/chuyen-con-meo.jpg', 'Một câu chuyện thấm đẫm tình yêu thương và bài học giữ trọn lời hứa.', 60000.00);

-- =========================================================================
-- 3. INSERT DỮ LIỆU BẢNG SUPPLIERS (NHÀ CUNG CẤP / NHÀ XUẤT BẢN)
-- =========================================================================
INSERT INTO suppliers (id, name, phone) VALUES 
(1, 'Nhà Xuất Bản Trẻ', '02839316289'),
(2, 'Nhà Sách Nhã Nam', '02435146875'),
(3, 'Công ty Cổ phần Sách Alpha (Alpha Books)', '02437226234');

-- =========================================================================
-- 4. INSERT DỮ LIỆU BẢNG INVENTORIES (TỒN KHO THỰC TẾ)
-- =========================================================================
-- Bắt buộc phải có dòng cho đủ 5 sản phẩm trên để hệ thống Spring Boot không bị lỗi trống kho.
INSERT INTO inventories (product_id, quantity, minimum_stock) VALUES 
(1, 50, 5),   -- Mắt Biếc còn nhiều (50 cuốn)
(2, 3, 5),    -- Nhà Giả Kim sắp hết (3 cuốn -> Sẽ bị kích hoạt báo động vì nhỏ hơn minimum_stock)
(3, 12, 5),   -- Nghĩ Giàu Làm Giàu còn 12 cuốn
(4, 2, 5),    -- Đắc Nhân Tâm sắp hết (2 cuốn -> Báo động đỏ)
(5, 0, 5),    -- Giáo trình Giải tích 1 hết sạch hàng (0 cuốn -> Báo động đỏ)
(6, 45, 5),   -- Cho Tôi Xin Một Vé Đi Tuổi Thơ (Còn nhiều)
(7, 15, 5),   -- Rừng Na Uy (Mức trung bình)
(8, 4, 5),    -- Số Đỏ (Sắp hết -> Báo động vì < minimum_stock)
(9, 20, 5),   -- Kiêu Hãnh Và Định Kiến (Còn nhiều)
(10, 60, 10), -- Cha Giàu Cha Nghèo (Còn nhiều, mức tối thiểu yêu cầu cao hơn: 10)
(11, 2, 5),   -- Nhà Đầu Tư Thông Minh (Sắp hết -> Báo động đỏ)
(12, 18, 5),  -- Từ Tốt Đến Vĩ Đại
(13, 0, 5),   -- Quốc Gia Khởi Nghiệp (Hết sạch hàng -> Dùng để test lỗi "Không đủ số lượng")
(14, 30, 5),  -- Lối Sống Tối Giản Của Người Nhật
(15, 75, 10), -- Tuổi Trẻ Đáng Giá Bao Nhiêu? (Sách hot, tồn kho nhiều)
(16, 4, 5),   -- Khéo Ăn Nói Sẽ Được Thiên Hạ (Sắp hết -> Báo động)
(17, 22, 5),  -- Đời Ngắn Đừng Ngủ Dài
(18, 40, 5),  -- Giáo trình Đại số tuyến tính
(19, 15, 5),  -- Giáo trình Kinh tế vĩ mô
(20, 8, 5),   -- Bộ Sách Giáo Khoa Lớp 12
(21, 25, 5),  -- Hack Não 1500 Từ Tiếng Anh
(22, 12, 5),  -- Giải Thích Ngữ Pháp Tiếng Anh
(23, 0, 5),   -- Giáo trình Hán Ngữ Tập 1 (Hết sạch hàng -> Test lỗi)
(24, 100, 15),-- Doraemon Vol 1 (Truyện tranh, số lượng lớn)
(25, 85, 15), -- Thám Tử Lừng Danh Conan - Tập 100
(26, 3, 15),  -- One Piece - Tập 101 (Sắp hết -> Báo động mạnh)
(27, 14, 5),  -- Lược Sử Thời Gian
(28, 6, 5),   -- Clean Code (Sách chuyên ngành IT, tồn kho vừa đủ)
(29, 35, 5),  -- Cuộc Cách Mạng Công Nghiệp Lần Thứ Tư
(30, 19, 5),  -- Sapiens: Lược Sử Loài Người
(31, 5, 5),   -- Đại Việt Sử Ký Toàn Thư (Chạm mốc tối thiểu)
(32, 11, 3),  -- Ý Chí Khống Chế Mọi Thứ
(33, 28, 5),  -- Phía Sau Nghi Can X
(34, 1, 5),   -- Sự Im Lặng Của Bầy Cừu (Chỉ còn đúng 1 cuốn -> Thích hợp để test trường hợp khách mua 2 cuốn bị báo lỗi)
(35, 16, 5),  -- Sherlock Holmes (Trọn bộ 3 tập)
(36, 50, 5),  -- Totto-chan Bên Cửa Sổ
(37, 42, 5),  -- Dế Mèn Phiêu Lưu Ký
(38, 0, 5);   -- Chuyện Con Mèo Dạy Hải Âu Bay (Hết sạch hàng)
select * from book.inventories where product_id = 1;
select * from book.inventories where product_id = 25;
-- =========================================================================
-- 5. INSERT DỮ LIỆU BẢNG PURCHASE_ORDERS (LỊCH SỬ ĐƠN NHẬP SỈ TỪ ĐỐI TÁC)
-- =========================================================================
-- Giả lập 1 đơn nhập hàng từ NXB Trẻ vào ngày hôm nay
INSERT INTO purchase_orders (id, supplier_id, total_amount, created_at) VALUES 
(1, 1, 4150000.00, NOW());
select * from purchase_orders;
-- =========================================================================
-- 6. INSERT DỮ LIỆU BẢNG PURCHASE_ORDER_DETAILS (CHI TIẾT ĐƠN NHẬP SỈ)
-- =========================================================================
-- Đơn nhập số 1 nhập 2 loại sách: Mắt Biếc (Nhập 50 cuốn x giá vốn 65k) và Nhà Giả Kim (Nhập 20 cuốn x giá vốn 45k)
-- Tổng tiền: (50 * 65000) + (20 * 45000) = 3.250.000 + 900.000 = 4.150.000 (Khớp chính xác với total_amount của đơn nhập 1)
INSERT INTO purchase_order_details (purchase_order_id, product_id, quantity, import_price) VALUES 
(1, 1, 50, 65000.00),
(1, 2, 20, 45000.00);
select * from purchase_order_details; 
-- =========================================================================
-- 7. INSERT DỮ LIỆU BẢNG ORDERS (ĐƠN KHÁCH ĐẶT HÀNG TRÊN WEB - KHÔNG ĐĂNG NHẬP)
-- =========================================================================
-- Giả lập 2 đơn hàng lẻ của khách vãng lai mua hàng trên website
-- =========================================
-- ORDERS: THÁNG 1 -> THÁNG 5
-- Mỗi tháng 10 dữ liệu
-- Tổng: 50 orders
-- =========================================

INSERT INTO orders
(id, customer_name, customer_phone, customer_address,
 total_price, order_status, payment_method,
 txn_ref, created_at, updated_at)
VALUES

-- ======================
-- THÁNG 1
-- ======================
(1, 'Nguyễn Văn An', '0901000001', 'Hà Nội', 320000, 'DELIVERED', 'COD', NULL, '2026-01-01 08:00:00', '2026-01-01 10:00:00'),
(2, 'Trần Minh Khoa', '0901000002', 'TP.HCM', 450000, 'DELIVERED', 'VNPAY', 'VNP_20260102_001', '2026-01-02 09:00:00', '2026-01-02 09:05:00'),
(3, 'Lê Thị Hồng', '0901000003', 'Đà Nẵng', 210000, 'PENDING', 'COD', NULL, '2026-01-03 10:00:00', '2026-01-03 10:00:00'),
(4, 'Phạm Gia Bảo', '0901000004', 'Cần Thơ', 390000, 'DELIVERED', 'VNPAY', 'VNP_20260104_001', '2026-01-04 11:00:00', '2026-01-04 11:05:00'),
(5, 'Đỗ Khánh Linh', '0901000005', 'Hải Phòng', 275000, 'SHIPPING', 'COD', NULL, '2026-01-05 12:00:00', '2026-01-05 12:10:00'),
(6, 'Nguyễn Quốc Việt', '0901000006', 'Huế', 520000, 'DELIVERED', 'VNPAY', 'VNP_20260106_001', '2026-01-06 13:00:00', '2026-01-06 13:05:00'),
(7, 'Bùi Thanh Tùng', '0901000007', 'Quảng Ninh', 180000, 'PENDING', 'COD', NULL, '2026-01-07 14:00:00', '2026-01-07 14:00:00'),
(8, 'Ngô Minh Tú', '0901000008', 'Bình Dương', 610000, 'DELIVERED', 'VNPAY', 'VNP_20260108_001', '2026-01-08 15:00:00', '2026-01-08 15:05:00'),
(9, 'Lý Hoàng Phúc', '0901000009', 'Nha Trang', 340000, 'CANCELLED', 'COD', NULL, '2026-01-09 16:00:00', '2026-01-09 16:10:00'),
(10, 'Trịnh Mỹ Duyên', '0901000010', 'Vũng Tàu', 430000, 'DELIVERED', 'VNPAY', 'VNP_20260110_001', '2026-01-10 17:00:00', '2026-01-10 17:05:00'),

-- ======================
-- THÁNG 2
-- ======================
(11, 'Nguyễn Hải Đăng', '0901000011', 'Hà Nội', 295000, 'DELIVERED', 'COD', NULL, '2026-02-01 08:00:00', '2026-02-01 09:00:00'),
(12, 'Phan Tuấn Kiệt', '0901000012', 'TP.HCM', 510000, 'SHIPPING', 'VNPAY', 'VNP_20260202_001', '2026-02-02 10:00:00', '2026-02-02 10:05:00'),
(13, 'Đặng Ngọc Mai', '0901000013', 'Đồng Nai', 220000, 'DELIVERED', 'COD', NULL, '2026-02-03 11:00:00', '2026-02-03 12:00:00'),
(14, 'Võ Thành Công', '0901000014', 'Long An', 365000, 'PENDING', 'COD', NULL, '2026-02-04 12:00:00', '2026-02-04 12:00:00'),
(15, 'Hồ Quỳnh Anh', '0901000015', 'Bắc Ninh', 480000, 'DELIVERED', 'VNPAY', 'VNP_20260205_001', '2026-02-05 13:00:00', '2026-02-05 13:05:00'),
(16, 'Lương Minh Nhật', '0901000016', 'Nam Định', 260000, 'DELIVERED', 'COD', NULL, '2026-02-06 14:00:00', '2026-02-06 14:20:00'),
(17, 'Tạ Thu Hà', '0901000017', 'Hà Nam', 575000, 'SHIPPING', 'VNPAY', 'VNP_20260207_001', '2026-02-07 15:00:00', '2026-02-07 15:05:00'),
(18, 'Nguyễn Bảo Trâm', '0901000018', 'Thanh Hóa', 315000, 'DELIVERED', 'COD', NULL, '2026-02-08 16:00:00', '2026-02-08 16:20:00'),
(19, 'Mai Quốc Huy', '0901000019', 'Nghệ An', 405000, 'DELIVERED', 'VNPAY', 'VNP_20260209_001', '2026-02-09 17:00:00', '2026-02-09 17:05:00'),
(20, 'Trần Gia Hân', '0901000020', 'Bình Thuận', 230000, 'CANCELLED', 'COD', NULL, '2026-02-10 18:00:00', '2026-02-10 18:10:00'),

-- ======================
-- THÁNG 3
-- ======================
(21, 'Lê Minh Đức', '0901000021', 'Hà Nội', 620000, 'DELIVERED', 'VNPAY', 'VNP_20260301_001', '2026-03-01 08:00:00', '2026-03-01 08:05:00'),
(22, 'Nguyễn Thảo Vy', '0901000022', 'TP.HCM', 345000, 'PENDING', 'COD', NULL, '2026-03-02 09:00:00', '2026-03-02 09:00:00'),
(23, 'Đinh Công Hiếu', '0901000023', 'Đà Lạt', 415000, 'DELIVERED', 'VNPAY', 'VNP_20260303_001', '2026-03-03 10:00:00', '2026-03-03 10:05:00'),
(24, 'Phùng Anh Tuấn', '0901000024', 'Quảng Nam', 280000, 'SHIPPING', 'COD', NULL, '2026-03-04 11:00:00', '2026-03-04 11:10:00'),
(25, 'Nguyễn Thanh Bình', '0901000025', 'Huế', 540000, 'DELIVERED', 'VNPAY', 'VNP_20260305_001', '2026-03-05 12:00:00', '2026-03-05 12:05:00'),
(26, 'Lê Phương Nhi', '0901000026', 'Cần Thơ', 195000, 'PENDING', 'COD', NULL, '2026-03-06 13:00:00', '2026-03-06 13:00:00'),
(27, 'Trương Nhật Nam', '0901000027', 'Bình Định', 470000, 'DELIVERED', 'VNPAY', 'VNP_20260307_001', '2026-03-07 14:00:00', '2026-03-07 14:05:00'),
(28, 'Phạm Thị Lan', '0901000028', 'Hải Dương', 310000, 'DELIVERED', 'COD', NULL, '2026-03-08 15:00:00', '2026-03-08 15:20:00'),
(29, 'Nguyễn Văn Khôi', '0901000029', 'Bắc Giang', 255000, 'SHIPPING', 'COD', NULL, '2026-03-09 16:00:00', '2026-03-09 16:10:00'),
(30, 'Đỗ Minh Châu', '0901000030', 'Vĩnh Phúc', 600000, 'DELIVERED', 'VNPAY', 'VNP_20260310_001', '2026-03-10 17:00:00', '2026-03-10 17:05:00'),

-- ======================
-- THÁNG 4
-- ======================
(31, 'Nguyễn Gia Huy', '0901000031', 'Hà Nội', 280000, 'DELIVERED', 'COD', NULL, '2026-04-01 08:00:00', '2026-04-01 09:00:00'),
(32, 'Trần Khả Vy', '0901000032', 'TP.HCM', 520000, 'DELIVERED', 'VNPAY', 'VNP_20260402_001', '2026-04-02 09:00:00', '2026-04-02 09:05:00'),
(33, 'Lê Thành Đạt', '0901000033', 'Đà Nẵng', 240000, 'PENDING', 'COD', NULL, '2026-04-03 10:00:00', '2026-04-03 10:00:00'),
(34, 'Phạm Ngọc Ánh', '0901000034', 'Cần Thơ', 390000, 'DELIVERED', 'VNPAY', 'VNP_20260404_001', '2026-04-04 11:00:00', '2026-04-04 11:05:00'),
(35, 'Đỗ Anh Tuấn', '0901000035', 'Hải Phòng', 305000, 'SHIPPING', 'COD', NULL, '2026-04-05 12:00:00', '2026-04-05 12:10:00'),
(36, 'Nguyễn Hoài Nam', '0901000036', 'Huế', 560000, 'DELIVERED', 'VNPAY', 'VNP_20260406_001', '2026-04-06 13:00:00', '2026-04-06 13:05:00'),
(37, 'Bùi Thu Trang', '0901000037', 'Quảng Ninh', 190000, 'PENDING', 'COD', NULL, '2026-04-07 14:00:00', '2026-04-07 14:00:00'),
(38, 'Ngô Minh Anh', '0901000038', 'Bình Dương', 630000, 'DELIVERED', 'VNPAY', 'VNP_20260408_001', '2026-04-08 15:00:00', '2026-04-08 15:05:00'),
(39, 'Lý Nhật Hào', '0901000039', 'Nha Trang', 350000, 'CANCELLED', 'COD', NULL, '2026-04-09 16:00:00', '2026-04-09 16:10:00'),
(40, 'Trịnh Gia Linh', '0901000040', 'Vũng Tàu', 450000, 'DELIVERED', 'VNPAY', 'VNP_20260410_001', '2026-04-10 17:00:00', '2026-04-10 17:05:00'),

-- ======================
-- THÁNG 5
-- ======================
(41, 'Nguyễn Đức Mạnh', '0901000041', 'Hà Nội', 300000, 'DELIVERED', 'COD', NULL, '2026-05-01 08:00:00', '2026-05-01 09:00:00'),
(42, 'Trần Hải Yến', '0901000042', 'TP.HCM', 540000, 'DELIVERED', 'VNPAY', 'VNP_20260502_001', '2026-05-02 09:00:00', '2026-05-02 09:05:00'),
(43, 'Lê Quốc Bảo', '0901000043', 'Đà Nẵng', 260000, 'PENDING', 'COD', NULL, '2026-05-03 10:00:00', '2026-05-03 10:00:00'),
(44, 'Phạm Thanh Hà', '0901000044', 'Cần Thơ', 410000, 'DELIVERED', 'VNPAY', 'VNP_20260504_001', '2026-05-04 11:00:00', '2026-05-04 11:05:00'),
(45, 'Đỗ Minh Tâm', '0901000045', 'Hải Phòng', 320000, 'SHIPPING', 'COD', NULL, '2026-05-05 12:00:00', '2026-05-05 12:10:00'),
(46, 'Nguyễn Hoàng Sơn', '0901000046', 'Huế', 590000, 'DELIVERED', 'VNPAY', 'VNP_20260506_001', '2026-05-06 13:00:00', '2026-05-06 13:05:00'),
(47, 'Bùi Thanh Mai', '0901000047', 'Quảng Ninh', 210000, 'PENDING', 'COD', NULL, '2026-05-07 14:00:00', '2026-05-07 14:00:00'),
(48, 'Ngô Gia Bảo', '0901000048', 'Bình Dương', 640000, 'DELIVERED', 'VNPAY', 'VNP_20260508_001', '2026-05-08 15:00:00', '2026-05-08 15:05:00'),
(49, 'Lý Minh Quân', '0901000049', 'Nha Trang', 360000, 'CANCELLED', 'COD', NULL, '2026-05-09 16:00:00', '2026-05-09 16:10:00'),
(50, 'Trịnh Ngọc Lan', '0901000050', 'Vũng Tàu', 470000, 'DELIVERED', 'VNPAY', 'VNP_20260510_001', '2026-05-10 17:00:00', '2026-05-10 17:05:00');
-- =========================================================================
-- 8. INSERT DỮ LIỆU BẢNG ORDER_DETAILS (CHI TIẾT ĐƠN KHÁCH ĐẶT)
-- =========================================================================
-- Đơn hàng 1: Khách mua 2 quyển Mắt Biếc (2 * 110k = 220k) và 1 quyển Nhà Giả Kim (1 * 79k = 79k). Tổng = 299.000đ
INSERT INTO order_details (order_id, product_id, quantity, price) VALUES
(1, 1, 2, 110000.00),
(1, 2, 1, 79000.00),

(2, 3, 1, 150000.00),
(2, 4, 2, 150000.00),

(3, 5, 1, 90000.00),
(3, 6, 2, 60000.00),

(4, 7, 3, 130000.00),

(5, 8, 1, 125000.00),
(5, 9, 2, 75000.00),

(6, 10, 2, 260000.00),

(7, 11, 1, 180000.00),

(8, 12, 2, 305000.00),

(9, 13, 2, 170000.00),

(10, 14, 1, 230000.00),
(10, 15, 1, 200000.00),

-- ======================
-- THÁNG 2
-- ======================
(11, 16, 1, 95000.00),
(11, 17, 2, 100000.00),

(12, 18, 3, 170000.00),

(13, 19, 2, 110000.00),

(14, 20, 1, 165000.00),
(14, 21, 2, 100000.00),

(15, 22, 2, 240000.00),

(16, 23, 2, 130000.00),

(17, 24, 5, 115000.00),

(18, 25, 3, 105000.00),

(19, 1, 3, 135000.00),

(20, 2, 2, 115000.00),

-- ======================
-- THÁNG 3
-- ======================
(21, 3, 4, 155000.00),

(22, 4, 1, 145000.00),
(22, 5, 1, 200000.00),

(23, 6, 2, 207500.00),

(24, 7, 2, 140000.00),

(25, 8, 3, 180000.00),

(26, 9, 1, 195000.00),

(27, 10, 2, 235000.00),

(28, 11, 2, 155000.00),

(29, 12, 1, 255000.00),

(30, 13, 3, 200000.00),

-- ======================
-- THÁNG 4
-- ======================
(31, 14, 2, 140000.00),

(32, 15, 2, 260000.00),

(33, 16, 1, 120000.00),
(33, 17, 1, 120000.00),

(34, 18, 3, 130000.00),

(35, 19, 2, 150000.00),

(36, 20, 4, 140000.00),

(37, 21, 1, 190000.00),

(38, 22, 3, 210000.00),

(39, 23, 2, 175000.00),

(40, 24, 2, 225000.00),

-- ======================
-- THÁNG 5
-- ======================
(41, 25, 2, 150000.00),

(42, 1, 3, 180000.00),

(43, 2, 2, 130000.00),

(44, 3, 2, 205000.00),

(45, 4, 2, 160000.00),

(46, 5, 4, 147500.00),

(47, 6, 1, 210000.00),

(48, 7, 4, 160000.00),

(49, 8, 2, 180000.00),

(50, 9, 3, 156000.00);









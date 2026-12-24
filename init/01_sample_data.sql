-- File này tự động chạy MỘT LẦN DUY NHẤT khi MariaDB khởi tạo volume mới.
-- Nếu muốn reset và chạy lại từ đầu: docker compose down -v && docker compose up -d

USE hoc_mariadb;

-- 1. Bảng danh mục sản phẩm
CREATE TABLE danh_muc (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ten_danh_muc VARCHAR(100) NOT NULL UNIQUE
);

-- 2. Bảng sản phẩm
CREATE TABLE san_pham (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ten_san_pham VARCHAR(150) NOT NULL,
    gia DECIMAL(12, 2) NOT NULL CHECK (gia >= 0),
    ton_kho INT NOT NULL DEFAULT 0,
    danh_muc_id INT NOT NULL,
    ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (danh_muc_id) REFERENCES danh_muc(id)
);

-- 3. Bảng khách hàng
CREATE TABLE khach_hang (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ho_ten VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE,
    thanh_pho VARCHAR(80),
    ngay_dang_ky DATE DEFAULT CURDATE()
);

-- 4. Bảng đơn hàng
CREATE TABLE don_hang (
    id INT AUTO_INCREMENT PRIMARY KEY,
    khach_hang_id INT NOT NULL,
    ngay_dat DATETIME DEFAULT CURRENT_TIMESTAMP,
    trang_thai ENUM('cho_xu_ly', 'dang_giao', 'hoan_thanh', 'da_huy') DEFAULT 'cho_xu_ly',
    FOREIGN KEY (khach_hang_id) REFERENCES khach_hang(id)
);

-- 5. Bảng chi tiết đơn hàng
CREATE TABLE chi_tiet_don_hang (
    don_hang_id INT NOT NULL,
    san_pham_id INT NOT NULL,
    so_luong INT NOT NULL CHECK (so_luong > 0),
    don_gia DECIMAL(12, 2) NOT NULL,
    PRIMARY KEY (don_hang_id, san_pham_id),
    FOREIGN KEY (don_hang_id) REFERENCES don_hang(id) ON DELETE CASCADE,
    FOREIGN KEY (san_pham_id) REFERENCES san_pham(id)
);

-- Dữ liệu mẫu
INSERT INTO danh_muc (ten_danh_muc) VALUES
    ('Điện thoại'),
    ('Laptop'),
    ('Phụ kiện');

INSERT INTO san_pham (ten_san_pham, gia, ton_kho, danh_muc_id) VALUES
    ('iPhone 15', 19500000, 15, 1),
    ('Samsung Galaxy S24', 17900000, 20, 1),
    ('MacBook Air M3', 27500000, 8, 2),
    ('ThinkPad X1 Carbon', 32000000, 5, 2),
    ('Tai nghe AirPods Pro', 5500000, 30, 3),
    ('Chuột Logitech MX Master 3S', 2400000, 25, 3);

INSERT INTO khach_hang (ho_ten, email, thanh_pho, ngay_dang_ky) VALUES
    ('Nguyễn Văn An', 'an.nguyen@example.com', 'Hà Nội', '2026-01-10'),
    ('Trần Thị Bình', 'binh.tran@example.com', 'TP.HCM', '2026-02-14'),
    ('Lê Hoàng Cường', 'cuong.le@example.com', 'Đà Nẵng', '2026-03-05'),
    ('Phạm Minh Dung', 'dung.pham@example.com', 'Hà Nội', '2026-04-20');

INSERT INTO don_hang (khach_hang_id, ngay_dat, trang_thai) VALUES
    (1, '2026-05-01 10:30:00', 'hoan_thanh'),
    (2, '2026-05-02 14:15:00', 'hoan_thanh'),
    (1, '2026-05-05 09:00:00', 'dang_giao'),
    (3, '2026-05-06 16:45:00', 'cho_xu_ly');

INSERT INTO chi_tiet_don_hang (don_hang_id, san_pham_id, so_luong, don_gia) VALUES
    (1, 1, 1, 19500000),
    (1, 5, 1, 5500000),
    (2, 3, 1, 27500000),
    (2, 6, 2, 2400000),
    (3, 6, 1, 2400000),
    (4, 2, 1, 17900000);

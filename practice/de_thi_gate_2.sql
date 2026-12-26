-- ============================================================================
-- THỰC HÀNH LẠI TOÀN BỘ 50 CÂU SQL — ĐỀ KIỂM TRA GATE 2 (MariaDB 11.4)
-- ============================================================================
-- Cách chạy file:
--   ./run-sql.sh practice/de_thi_gate_2.sql
--
-- Cách học hiệu quả:
--   1. Đọc kỹ đề bài từng câu, tự NHẨM kết quả trước khi viết & chạy SQL.
--   2. Viết SQL của bạn vào ngay dưới mỗi câu (dùng `SELECT '--- Cau X ---';`
--      nếu muốn tách rõ kết quả từng câu khi chạy).
--   3. Chạy thử cả bản "bị bẫy" (đề hỏi) lẫn bản "sửa cho đúng" để nhớ cơ chế.
--   4. Mọi bảng của file này đều có tiền tố `g2_` nên KHÔNG ảnh hưởng tới dữ liệu
--      các bài học trước trong `hoc_mariadb`.
-- ============================================================================


-- ============================================================================
-- BƯỚC 0: KHỞI TẠO DỮ LIỆU MẪU CHUẨN THEO ĐỀ GATE 2 (Chạy lại nhiều lần vô tư)
-- ============================================================================
DROP TABLE IF EXISTS g2_orders;
DROP TABLE IF EXISTS g2_customer;
DROP TABLE IF EXISTS g2_customer_city;
DROP TABLE IF EXISTS g2_customer_union;
DROP TABLE IF EXISTS g2_employee_union;
DROP TABLE IF EXISTS g2_customer_phone;
DROP TABLE IF EXISTS g2_exam;
DROP TABLE IF EXISTS g2_orders_date;
DROP TABLE IF EXISTS g2_order_item;
DROP TABLE IF EXISTS g2_product_price;
DROP TABLE IF EXISTS g2_product_stock;
DROP TABLE IF EXISTS g2_account;

-- Bảng cho Câu 2, 13
CREATE TABLE g2_customer_city (
    id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    city VARCHAR(50) NULL
);
INSERT INTO g2_customer_city (id, name, city) VALUES
    (1, 'An', 'Hà Nội'),
    (2, 'Bình', 'Đà Nẵng'),
    (3, 'Chi', NULL),
    (4, 'Dũng', 'Hà Nội'),
    (5, 'Giang', NULL),
    (6, 'Hà', 'Huế');

-- Bảng cho Câu 5
CREATE TABLE g2_customer_union (id INT PRIMARY KEY, city VARCHAR(50));
CREATE TABLE g2_employee_union (id INT PRIMARY KEY, city VARCHAR(50));
INSERT INTO g2_customer_union VALUES (1, 'Hà Nội'), (2, 'Hà Nội'), (3, 'Huế');
INSERT INTO g2_employee_union VALUES (1, 'Hà Nội'), (2, 'Đà Nẵng');

-- 2 bảng dùng chung cho Câu 14 -> 26 (ref_id = id người giới thiệu)
CREATE TABLE g2_customer (
    id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    city VARCHAR(50) NULL,
    ref_id INT NULL
);
INSERT INTO g2_customer (id, name, city, ref_id) VALUES
    (1, 'An', 'Hà Nội', NULL),
    (2, 'Bình', 'Đà Nẵng', 1),
    (3, 'Chi', 'Hà Nội', 1),
    (4, 'Dũng', NULL, 2);

CREATE TABLE g2_orders (
    id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    total INT NOT NULL,
    status VARCHAR(20) NOT NULL
);
INSERT INTO g2_orders (id, customer_id, total, status) VALUES
    (101, 1, 500, 'PAID'),
    (102, 1, 300, 'CANCELLED'),
    (103, 2, 700, 'PAID'),
    (104, 3, 300, 'PAID'),
    (105, 1, 200, 'PAID');

-- Bảng cho Câu 31
CREATE TABLE g2_customer_phone (
    id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    phone VARCHAR(20) NULL
);
INSERT INTO g2_customer_phone VALUES (1, 'An', NULL);

-- Bảng cho Câu 45 & 56
CREATE TABLE g2_exam (
    id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    score INT NULL
);
INSERT INTO g2_exam VALUES
    (1, 'An', 8),
    (2, 'Bình', NULL),
    (3, 'Chi', 6),
    (4, 'Dũng', 10);

-- Bảng cho Câu 40
CREATE TABLE g2_orders_date (
    id INT PRIMARY KEY,
    order_date DATETIME NOT NULL
);
INSERT INTO g2_orders_date VALUES
    (1, '2025-12-30 15:00:00'),
    (2, '2025-12-31 00:00:00'),
    (3, '2025-12-31 10:15:00'),
    (4, '2025-12-31 23:59:59'),
    (5, '2026-01-01 00:00:00');

-- Bảng cho Câu 57
CREATE TABLE g2_order_item (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price INT NOT NULL,
    PRIMARY KEY (order_id, product_id)
);
INSERT INTO g2_order_item VALUES
    (1, 1, 2, 600000),
    (2, 2, 3, 500000),
    (3, 3, 1, 400000);

-- Bảng cho Câu 54
CREATE TABLE g2_product_price (
    id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    price INT NOT NULL
);
INSERT INTO g2_product_price VALUES
    (1, 'Chuột', 100000),
    (2, 'Bàn phím', 200000),
    (3, 'Tai nghe', 300000);

-- Bảng cho Câu 7 -> 10 (Transaction 2 phiên)
CREATE TABLE g2_product_stock (
    id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    stock INT NOT NULL,
    version INT NOT NULL DEFAULT 1
);
INSERT INTO g2_product_stock VALUES (1, 'Tai nghe', 10, 1);

-- Bảng cho Câu 60 (Deadlock 2 phiên)
CREATE TABLE g2_account (
    id INT PRIMARY KEY,
    balance INT NOT NULL
);
INSERT INTO g2_account VALUES (1, 1000), (2, 1000);


-- ============================================================================
-- PHẦN 1: SELECT, HÀM, NULL & GOM NHÓM (10 câu)
-- ============================================================================

-- [Câu 2] Bẫy so sánh với NULL (bảng `g2_customer_city`)
-- a) Đếm số khách có `city <> 'Hà Nội'`. (Tự đoán ra mấy trước khi chạy!)
-- b) Viết lại câu truy vấn để tính CẢ những khách chưa có thành phố (`city IS NULL`).
-- Code của bạn:


-- [Câu 5] UNION vs UNION ALL (bảng `g2_customer_union`, `g2_employee_union`)
-- a) Đếm số dòng khi gộp cột `city` từ 2 bảng bằng `UNION`.
-- b) Đổi sang `UNION ALL` và so sánh kết quả.
-- Code của bạn:


-- [Câu 13] GROUP BY & HAVING (bảng `g2_customer_city`)
-- Lấy các thành phố (loại NULL nếu muốn) có từ 2 khách trở lên, sắp xếp theo số khách giảm dần.
-- (Thử tự nhắc lại: tại sao `WHERE COUNT(*) >= 2` và `HAVING ... GROUP BY ...` đều báo lỗi?)
-- Code của bạn:


-- [Câu 28] Hàm ngày tháng: DATE_ADD & DATEDIFF
-- a) Viết 1 câu SELECT tính đồng thời:
--    - Cộng 1 tháng vào ngày '2025-01-31'
--    - Cộng 1 tháng vào ngày '2024-01-31' (năm nhuận)
--    - Số ngày giữa '2025-03-01' và '2025-02-01' bằng DATEDIFF
-- Code của bạn:


-- [Câu 31] CONCAT với NULL & COALESCE (bảng `g2_customer_phone`)
-- Viết 1 câu SELECT in ra 2 cột:
--   - Cột 1: CONCAT(name, ' - ', phone)
--   - Cột 2: thay phone NULL bằng 'chưa có' trước khi nối chuỗi
-- Code của bạn:


-- [Câu 33] Phân trang LIMIT & OFFSET (dùng bảng ảo `seq_1_to_200` của MariaDB)
-- Mỗi trang 20 dòng, trang đầu là trang 1.
-- Viết query lấy đúng trang 4 (dòng 61 -> 80), kiểm tra bằng MIN(seq) và MAX(seq).
-- Code của bạn:


-- [Câu 40] Bẫy BETWEEN trên cột DATETIME (bảng `g2_orders_date`)
-- a) Đếm đơn dùng `WHERE order_date BETWEEN '2025-12-01' AND '2025-12-31'`.
--    Quan sát xem đơn nào của ngày 31/12 bị bỏ sót!
-- b) Viết lại đúng chuẩn khoảng nửa mở (`>=` và `<`) để lấy trọn tháng 12/2025.
-- Code của bạn:


-- [Câu 45] COUNT(*), COUNT(col) và AVG(col) khi có NULL (bảng `g2_exam`)
-- a) Viết 1 câu SELECT lấy `COUNT(*)`, `COUNT(score)`, `AVG(score)`.
-- b) Viết thêm `AVG` trong trường hợp coi người chưa có điểm (NULL) là 0 điểm.
-- Code của bạn:


-- [Câu 56] Bẫy ORDER BY khi có NULL ở MariaDB (bảng `g2_exam`)
-- a) Chạy `SELECT name, score FROM g2_exam ORDER BY score LIMIT 1;` -> xem ai đứng đầu!
-- b) Viết lại câu truy vấn để lấy đúng người có điểm thấp nhất (bỏ qua người chưa có điểm).
-- Code của bạn:


-- [Câu 57] Thứ tự thực thi SQL & Alias ở WHERE (bảng `g2_order_item`)
-- Lấy `order_id` và `quantity * unit_price AS thanh_tien` của những dòng có thành tiền > 1.000.000,
-- sắp xếp theo `thanh_tien DESC`.
-- (Lưu ý: dùng alias `thanh_tien` trong WHERE có chạy được không? Còn trong ORDER BY thì sao?)
-- Code của bạn:


-- ============================================================================
-- PHẦN 2: JOIN, SUBQUERY, CTE & WINDOW FUNCTION (13 câu: Câu 14 -> 26)
-- Dùng chung 2 bảng: `g2_customer` và `g2_orders`
-- ============================================================================

-- [Câu 14] Window function trong WHERE -> Sửa bằng CTE
-- Lấy đơn hàng có `total` lớn nhất của MỖI khách hàng (trả về `id, customer_id, total`).
-- (Nhớ: KHÔNG đặt `ROW_NUMBER()` trực tiếp trong `WHERE` vì lỗi 4015; phải bọc CTE/subquery.)
-- Code của bạn:


-- [Câu 15] Tìm khách hàng CHƯA có đơn hàng nào
-- Viết bằng CẢ 2 cách chuẩn để ra đúng 'Dũng':
--   Cách 1: LEFT JOIN ... WHERE o.id IS NULL
--   Cách 2: WHERE NOT EXISTS (...)
-- Code của bạn:


-- [Câu 16] CTE dùng lại nhiều lần & lấy tất cả người đồng hạng cao nhất
-- Tạo CTE `tong` tính tổng tiền đơn `PAID` theo từng `customer_id`.
-- Lấy tên TẤT CẢ khách hàng có tổng tiền PAID lớn nhất (phải ra cả An và Bình = 700).
-- Code của bạn:


-- [Câu 17] Subquery tương quan & SUM trên tập rỗng
-- Lấy danh sách tất cả khách hàng (`name`) kèm cột `da_tra` = tổng tiền đơn `PAID`
-- dùng correlated subquery trong danh sách SELECT.
--   a) Bản gốc (quan sát Dũng ra NULL).
--   b) Bản sửa dùng COALESCE để Dũng ra 0.
-- Code của bạn:


-- [Câu 18] JOIN bị nhân bản dòng vs EXISTS
-- Lấy tên các khách hàng có ít nhất 1 đơn hàng với `total >= 300`, sắp xếp theo `name`.
--   a) Chạy bằng `JOIN` thường (quan sát An bị lặp 2 lần -> 4 dòng).
--   b) Viết lại bằng `EXISTS` để mỗi khách chỉ xuất hiện 1 lần (3 dòng).
-- Code của bạn:


-- [Câu 19] JOIN thiếu điều kiện ON (CROSS JOIN ngầm trong MariaDB)
-- a) Chạy thử `SELECT COUNT(*) FROM g2_customer c JOIN g2_orders o WHERE o.status = 'PAID';`
--    và giải thích tại sao ra 16.
-- b) Thêm đủ điều kiện `ON` để đếm đúng số đơn PAID có khớp khách hàng (ra 4).
-- Code của bạn:


-- [Câu 20 & 21] LEFT JOIN: đặt điều kiện bảng phải ở WHERE vs ON
-- Thống kê `name` và `so_don` (số đơn trạng thái 'PAID') của TẤT CẢ khách hàng:
--   a) Đặt `WHERE o.status = 'PAID'` -> quan sát Dũng biến mất!
--   b) Sửa đúng bằng cách chuyển `o.status = 'PAID'` lên mệnh đề `ON` để Dũng hiện `so_don = 0`.
-- Code của bạn:


-- [Câu 22] WITH RECURSIVE duyệt cây giới thiệu (`ref_id`)
-- Bắt đầu từ An (`id = 1`, `cap = 0`), duyệt toàn bộ những người được giới thiệu theo từng cấp.
-- Trả về `name, cap` sắp xếp theo `cap, id` (phải ra 4 dòng, Dũng ở `cap = 2`).
-- Code của bạn:


-- [Câu 23] Window Function: SUM() OVER cộng dồn vs tổng nhóm
-- Với các đơn của khách `customer_id = 1`, lấy `id, total` và cột `luy_ke`:
--   a) Có `ORDER BY id` trong `OVER (...)` -> cộng dồn: 500, 800, 1000.
--   b) Bỏ `ORDER BY id` trong `OVER (...)` -> tổng cả nhóm: 1000, 1000, 1000.
-- Code của bạn:


-- [Câu 24] Bẫy COUNT(*) vs COUNT(o.id) sau LEFT JOIN
-- Đếm tổng số đơn (mọi trạng thái) của từng khách hàng:
--   a) Dùng `COUNT(*)` -> xem Dũng bị đếm nhầm thành 1.
--   b) Sửa bằng `COUNT(o.id)` -> Dũng ra đúng 0.
-- Code của bạn:


-- [Câu 25] Bẫy NOT IN khi subquery chứa NULL
-- Lấy tên những khách hàng CHƯA giới thiệu ai (không xuất hiện trong `ref_id`):
--   a) Chạy `WHERE id NOT IN (SELECT ref_id FROM g2_customer)` -> xem tại sao ra 0 dòng!
--   b) Sửa bằng 2 cách: lọc `WHERE ref_id IS NOT NULL` trong subquery, và viết lại bằng `NOT EXISTS`.
-- Code của bạn:


-- [Câu 26] So sánh ROW_NUMBER, RANK và DENSE_RANK
-- Xếp hạng bảng `g2_orders` theo `total DESC` và in đồng thời 3 cột:
--   `rn` (ROW_NUMBER), `rk` (RANK), `drk` (DENSE_RANK).
-- Quan sát dòng đơn 105 (total = 200) ra 5, 5, 4.
-- Code của bạn:


-- ============================================================================
-- PHẦN 3: KIỂU DỮ LIỆU, TẠO BẢNG & GHI DỮ LIỆU (5 câu: Câu 35, 37, 41, 46, 54)
-- (Lưu ý: Một số thí nghiệm cố tình gây lỗi nên hãy bỏ comment từng câu để chạy!)
-- ============================================================================

-- [Câu 35] Strict Mode & VARCHAR(5)
-- Tạo bảng tạm `g2_supplier (id INT AUTO_INCREMENT PRIMARY KEY, code VARCHAR(5) NOT NULL)`.
-- a) Thử INSERT `'NCC001'` (6 ký tự) -> xem lỗi 1406 và `COUNT(*)` vẫn là 0.
-- b) Thử `SET SESSION sql_mode = '';` rồi INSERT lại -> xem chuỗi bị cắt thành `'NCC00'`.
--    (Nhớ bật lại `SET SESSION sql_mode = DEFAULT;` sau khi thử!)
-- Code của bạn:


-- [Câu 37] Tính nguyên tử của INSERT nhiều dòng khi trùng UNIQUE
-- Tạo bảng `g2_supplier_u (id INT AUTO_INCREMENT PRIMARY KEY, code VARCHAR(10) UNIQUE, name VARCHAR(50))`.
-- Chèn sẵn `(1, 'NCC01', 'Minh Phát')`.
-- a) Chạy 1 câu INSERT 3 dòng: ('NCC02','Sao Việt'), ('NCC01','Tân Tiến'), ('NCC03','Hoà Bình')
--    -> Kiểm tra xem 'NCC02' có được giữ lại không hay cả câu bị hủy!
-- b) Đổi sang `INSERT IGNORE INTO ...` và kiểm tra lại `COUNT(*)`.
-- Code của bạn:


-- [Câu 41] Bẫy ALTER TABLE MODIFY COLUMN làm mất NOT NULL & DEFAULT
-- Tạo bảng `g2_task (id INT AUTO_INCREMENT PRIMARY KEY, title VARCHAR(100) NOT NULL, status VARCHAR(20) NOT NULL DEFAULT 'TODO')`.
-- a) Chạy `ALTER TABLE g2_task MODIFY COLUMN status VARCHAR(30);`
--    Rồi `INSERT INTO g2_task (title) VALUES ('Viết báo cáo');` -> kiểm tra cột `status` ra gì!
-- b) Sửa lại câu `MODIFY COLUMN` sao cho giữ nguyên `NOT NULL DEFAULT 'TODO'`.
-- Code của bạn:


-- [Câu 46] DECIMAL vs DOUBLE khi lưu tiền
-- Viết 1 câu SELECT so sánh:
--   - `0.1 + 0.2 = 0.3` (MariaDB hiểu là DECIMAL)
--   - `CAST(0.1 AS DOUBLE) + CAST(0.2 AS DOUBLE)`
-- Code của bạn:


-- [Câu 54] Quên WHERE khi UPDATE ở chế độ auto-commit (`g2_product_price`)
-- a) Thử bọc trong `START TRANSACTION;` -> `UPDATE g2_product_price SET price = price * 1.1;`
--    -> xem `SUM(price)` -> `ROLLBACK;` -> kiểm tra lại `SUM(price)` về lại 600000.
-- b) So sánh với trường hợp KHÔNG có `START TRANSACTION` (auto-commit): `ROLLBACK` có gỡ được không?
-- Code của bạn:


-- ============================================================================
-- PHẦN 4: THIẾT KẾ CSDL & RÀNG BUỘC (8 câu: Câu 27, 36, 39, 44, 51, 52, 53, 55)
-- ============================================================================

-- [Câu 27] UNIQUE cho phép nhiều NULL
-- Tạo bảng `g2_cust_email (id INT PRIMARY KEY, email VARCHAR(100) NULL, UNIQUE (email))`.
-- Chèn 3 dòng: (1, NULL), (2, NULL), (3, 'an@gmail.com') -> chạy và xem `COUNT(*)` ra 3.
-- Sau đó sửa DDL thế nào nếu muốn bắt buộc có email và không trùng?
-- Code của bạn:


-- [Câu 44] FOREIGN KEY: ON DELETE CASCADE vs mặc định (RESTRICT)
-- Tạo 2 bảng `g2_project (id INT PRIMARY KEY)` và `g2_proj_task (id INT PRIMARY KEY, project_id INT NOT NULL, FK...)`.
-- Chèn project (1), (2) và task (10,1), (11,1), (12,2).
-- a) Dùng `ON DELETE CASCADE` -> `DELETE FROM g2_project WHERE id = 1;` -> xem còn mấy task.
-- b) Tạo lại bỏ `ON DELETE CASCADE` -> thử xóa project 1 -> quan sát lỗi 1451.
-- Code của bạn:


-- [Câu 51, 52, 53] Thực hành viết DDL cho 3 loại quan hệ chuẩn:
--   - [Câu 51] Quan hệ 1-1: `g2_user (id, username)` và `g2_user_profile (id, user_id, bio)`
--     -> Đặt ràng buộc gì trên `user_id` để mỗi user có TỐI ĐA 1 profile? Chèn trùng để test lỗi 1062!
--   - [Câu 53] Quan hệ 1-n: `g2_prj (id, name)` và `g2_prj_task (id, title, project_id)`
--     -> Mỗi task thuộc ĐÚNG 1 project (`NOT NULL` + FK ở bảng nào?).
--   - [Câu 52] Quan hệ n-n: `g2_lbl_task (id, title)`, `g2_label (id, name)` và bảng trung gian `g2_task_label`
--     -> Đặt composite PRIMARY KEY `(task_id, label_id)` + 2 FOREIGN KEY.
-- Code của bạn:


-- [Câu 36, 39, 55] Bài tập chuẩn hóa CSDL (tự viết DDL tách bảng chuẩn 3NF):
--   - [Câu 39 - sửa lỗi 3NF]: Từ `employee(id, full_name, department_id, department_name)`
--     -> Tách thành 2 bảng chuẩn 3NF: `g2_department` và `g2_employee`.
--   - [Câu 55 & 36 - sửa lỗi 2NF & giữ giá lúc bán]:
--     Từ `order_item(order_id, product_id, quantity, product_name)` (PK: order_id, product_id)
--     -> Tách `product_name` về `g2_norm_product(id, name, price)`, còn `g2_norm_order_item`
--        vẫn giữ `unit_price` (giải thích bằng comment vì sao giữ `unit_price` KHÔNG vi phạm 3NF!).
-- Code của bạn:


-- ============================================================================
-- PHẦN 5: INDEX, EXPLAIN & SLOW QUERY LOG (8 câu: Câu 6, 29, 32, 34, 42, 48, 50, 58)
-- ============================================================================
-- BƯỚC CHUẨN BỊ RIÊNG CHO PHẦN 5:
-- Bỏ comment khối /* ... */ bên dưới và chạy 1 LẦN để bơm 50.000 dòng dữ liệu thật,
-- sau đó comment lại để mỗi lần chạy file đỡ tốn ~2 giây seed lại!
/*
DROP TABLE IF EXISTS g2_idx_orders;
DROP TABLE IF EXISTS g2_idx_customer;
DROP TABLE IF EXISTS g2_idx_product;

CREATE TABLE g2_idx_orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    status VARCHAR(20) NOT NULL,
    total INT NOT NULL,
    order_date DATETIME NOT NULL,
    note VARCHAR(100) NULL
) ENGINE=InnoDB;

INSERT INTO g2_idx_orders (customer_id, status, total, order_date, note)
SELECT
    1 + (seq % 1000),
    ELT(1 + (seq % 4), 'PENDING', 'PAID', 'SHIPPED', 'CANCELLED'),
    100000 + (seq % 50) * 20000,
    TIMESTAMPADD(MINUTE, seq * 5, '2025-01-01 00:00:00'),
    IF(seq % 250 = 0, 'Giao gấp', NULL)
FROM seq_1_to_50000;

CREATE TABLE g2_idx_customer (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    INDEX ix_g2_cust_phone (phone)
) ENGINE=InnoDB;

INSERT INTO g2_idx_customer (name, phone)
SELECT
    CONCAT('Khach ', seq),
    CONCAT('09', LPAD(seq, 8, '0'))
FROM seq_1_to_50000;

CREATE TABLE g2_idx_product (
    id INT AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(20) NOT NULL,
    name VARCHAR(100) NOT NULL,
    CONSTRAINT uk_g2_prod_sku UNIQUE (sku)
) ENGINE=InnoDB;

INSERT INTO g2_idx_product (sku, name)
SELECT
    CONCAT('DT-', LPAD(seq, 5, '0')),
    CONCAT('San pham ', seq)
FROM seq_1_to_20000;
*/

-- [Câu 6] Slow Query Log
-- Chạy `SHOW VARIABLES LIKE 'slow_query%';` và `SHOW VARIABLES LIKE 'long_query_time';`
-- (Nhớ: KHÔNG bật `general_log` trên server thật vì ghi mọi câu rất nặng!)
-- Code của bạn:


-- [Câu 29 & 34] Đọc EXPLAIN (type = ALL vs B-tree index)
-- Chạy EXPLAIN cho `SELECT id, total FROM g2_idx_orders WHERE note = 'Giao gấp';`
-- So sánh cột `rows` trong EXPLAIN với `SELECT COUNT(*)` thực tế!
-- Code của bạn:


-- [Câu 32] Bẫy ép kiểu ngầm làm mất index (bảng `g2_idx_customer`)
-- Chạy EXPLAIN so sánh 4 câu sau (cột `phone` là VARCHAR(20) đã có index):
--   1) WHERE phone = '0900012345'
--   2) WHERE phone LIKE '090001%'
--   3) WHERE phone IN ('0900012345', '0900023456')
--   4) WHERE phone = 900012345       <-- Quan sát type = ALL, key = NULL!
-- Code của bạn:


-- [Câu 42] Thiết kế Composite Index cho WHERE (=) + ORDER BY + LIMIT (bảng `g2_idx_orders`)
-- Câu query cần tối ưu:
--   SELECT id, total FROM g2_idx_orders
--   WHERE customer_id = 42 AND status = 'PAID'
--   ORDER BY order_date DESC
--   LIMIT 20;
-- a) Chạy EXPLAIN khi CHƯA có index.
-- b) Tạo thử index `(status)` rồi chạy EXPLAIN -> thấy `Using filesort`!
-- c) Tạo index chuẩn `(customer_id, status, order_date)` rồi chạy EXPLAIN -> xem `Using filesort` biến mất!
-- Code của bạn:


-- [Câu 48] Cách viết phá index trên cột UNIQUE `sku` (bảng `g2_idx_product`)
-- Chạy EXPLAIN cho cả 4 câu để xem câu nào dùng được `uk_g2_prod_sku` (type = range), câu nào bị ALL:
--   1) WHERE sku LIKE 'DT-001%'
--   2) WHERE sku LIKE '%-00123'
--   3) WHERE UPPER(sku) = 'DT-00124'
--   4) WHERE SUBSTRING(sku, 1, 6) = 'DT-001'
-- Code của bạn:


-- [Câu 50 & 58] Leftmost Prefix & Covering Index (`Extra: Using index`)
-- Tạo index: `CREATE INDEX ix_g2_cust_date ON g2_idx_orders (customer_id, order_date);`
-- a) [Câu 50] So sánh EXPLAIN của:
--      - WHERE order_date >= '2025-05-01'                              (KHÔNG dùng index!)
--      - WHERE customer_id = 42                                        (ref)
--      - WHERE customer_id = 42 AND order_date >= '2025-05-01'         (range)
--      - WHERE customer_id IN (42, 43)                                 (range)
-- b) [Câu 58] So sánh cột `Extra` trong EXPLAIN giữa:
--      - SELECT order_date        FROM g2_idx_orders WHERE customer_id = 42;  --> `Using index`!
--      - SELECT order_date, total FROM g2_idx_orders WHERE customer_id = 42;  --> mất `Using index`!
-- Code của bạn:


-- ============================================================================
-- PHẦN 6: TRANSACTION, ISOLATION LEVEL, LOCK & DEADLOCK (6 câu: 3, 7, 8, 9, 10, 60)
-- ============================================================================

-- [Câu 3] DDL tự COMMIT giao dịch đang mở (Chạy 1 phiên trong file này được!)
-- Tạo bảng `g2_tx_task (id INT PRIMARY KEY, title VARCHAR(100))`, chèn 3 dòng (1, 2, 3).
-- Chạy đúng chuỗi:
--   START TRANSACTION;
--   DELETE FROM g2_tx_task WHERE id = 3;
--   ALTER TABLE g2_tx_task ADD COLUMN note VARCHAR(255) NULL;
--   ROLLBACK;
--   SELECT COUNT(*) FROM g2_tx_task;   -- Tự đoán ra 2 hay 3!
-- Code của bạn:


-- ----------------------------------------------------------------------------
-- LAB 2 TERMINAL (Câu 7, 8, 9, 10, 60)
-- Mở 2 cửa sổ Terminal chạy lệnh sau để vào 2 phiên song song (Phiên A & Phiên B):
--   docker exec -it learn_mariadb mariadb -uhocvien -phocvienpass hoc_mariadb
--
-- Sau mỗi bài, reset dữ liệu bằng:
--   UPDATE g2_product_stock SET stock = 10, version = 1 WHERE id = 1;
--   UPDATE g2_account SET balance = 1000 WHERE id IN (1, 2);
-- ----------------------------------------------------------------------------

-- [Câu 7] REPEATABLE READ (snapshot) vs READ COMMITTED
--   (Phiên A) START TRANSACTION;
--   (Phiên A) SELECT stock FROM g2_product_stock WHERE id = 1;           -- ra 10
--   (Phiên B) UPDATE g2_product_stock SET stock = 5 WHERE id = 1;        -- auto-commit
--   (Phiên A) SELECT stock FROM g2_product_stock WHERE id = 1;           -- vẫn ra 10!
--   (Phiên A) COMMIT;
-- Đổi thử: ở Phiên A chạy `SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;`
-- rồi làm lại kịch bản trên -> SELECT lần 2 của Phiên A sẽ ra 5!

-- [Câu 8] UPDATE đọc bản mới nhất đã commit (không đọc snapshot)
--   Chạy tiếp ngay trước khi COMMIT ở Câu 7 (lúc Phiên A vẫn đang đọc ra 10, còn DB thật là 5):
--   (Phiên A) UPDATE g2_product_stock SET stock = stock - 1 WHERE id = 1;
--   (Phiên A) SELECT stock FROM g2_product_stock WHERE id = 1;           -- ra 4 (không phải 9!)
--   (Phiên A) COMMIT;

-- [Câu 9] MVCC (SELECT thường không chờ) vs SELECT ... FOR UPDATE (chờ khóa -> lỗi 1205)
--   (Phiên B) START TRANSACTION;
--   (Phiên B) UPDATE g2_product_stock SET stock = 0 WHERE id = 1;        -- CHƯA COMMIT
--   (Phiên A) SELECT stock FROM g2_product_stock WHERE id = 1;           -- ra 10 NGAY (không chờ!)
--   (Phiên A) SET SESSION innodb_lock_wait_timeout = 3;
--   (Phiên A) SELECT stock FROM g2_product_stock WHERE id = 1 FOR UPDATE;-- chờ 3s -> ERROR 1205!
--   (Phiên B) ROLLBACK;

-- [Câu 10] Lost Update (2 request cùng trừ kho) & 3 cách fix chuẩn
--   Lỗi gốc (bọc START TRANSACTION thường KHÔNG sửa được!):
--     A & B đều START TRANSACTION -> đều SELECT stock ra 10 -> Java tự tính 9
--     -> A UPDATE stock = 9; COMMIT; -> B UPDATE stock = 9; COMMIT; -> mất 1 lần trừ!
--   Thực hành cả 3 cách fix trong 2 Terminal:
--     Cách 1 (Pessimistic Lock): dùng `SELECT stock FROM g2_product_stock WHERE id = 1 FOR UPDATE;`
--     Cách 2 (Atomic Update):    dùng `UPDATE g2_product_stock SET stock = stock - 1 WHERE id = 1;`
--     Cách 3 (Optimistic Lock):  dùng `UPDATE g2_product_stock SET stock = 9, version = version + 1 WHERE id = 1 AND version = 1;`
--                                (Phiên thứ 2 sẽ có Rows matched: 0 -> biết bị đụng độ để retry!)

-- [Câu 60] Tạo Deadlock thật (ERROR 1213) & cách phòng tránh
--   (Phiên A) START TRANSACTION;
--   (Phiên A) UPDATE g2_account SET balance = balance - 100 WHERE id = 1;
--   (Phiên B) START TRANSACTION;
--   (Phiên B) UPDATE g2_account SET balance = balance - 200 WHERE id = 2;
--   (Phiên A) UPDATE g2_account SET balance = balance + 100 WHERE id = 2; -- A bị đứng chờ B
--   (Phiên B) UPDATE g2_account SET balance = balance + 200 WHERE id = 1; -- InnoDB báo ERROR 1213 Deadlock!
--   (Phiên A) COMMIT; -> Kiểm tra bảng `g2_account`: id=1 còn 900, id=2 lên 1100.
--   Cách tránh: Mọi giao dịch đều khóa tài khoản theo CÙNG thứ tự (vd: `id` nhỏ trước, lớn sau).


-- ============================================================================
-- PHỤ LỤC: 10 CÂU JAVA CORE CÒN LẠI TRONG ĐỀ (để bạn không sót khi ôn lại)
-- ============================================================================
--   Câu 1 : String.substring(2, 5), indexOf, lastIndexOf, charAt
--   Câu 4 : try / catch return + finally luôn chạy trước khi trả về
--   Câu 11: HashMap.put() trả về giá trị cũ (hoặc null); Map.of trùng key ném lỗi
--   Câu 12: Đa hình (dynamic dispatch theo object thật, ép kiểu không đổi object)
--   Câu 30: Gọi method bị @Override trong constructor lớp cha -> field lớp con còn null
--   Câu 38: Chia nguyên int / int, ép (double) a / b, -7 / 2 = -3
--   Câu 43: Optional.orElse(load()) luôn chạy load() vs orElseGet(() -> load()) lazy
--   Câu 47: Overload resolution: đúng kiểu -> widening (int -> long) -> boxing (Integer)
--   Câu 49: Stream lazy evaluation từng phần tử với filter().findFirst()
--   Câu 59: Integer cache (-128..127) với == vs equals; Long.equals(Integer) luôn false
-- ============================================================================

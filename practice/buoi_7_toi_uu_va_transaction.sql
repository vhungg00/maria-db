-- ============================================================================
-- BÀI TẬP BÁM SÁT TÀI LIỆU BUỔI 7:
-- "Tối ưu truy vấn CSDL: Index · EXPLAIN · Slow Query Log · Transaction & Isolation Level"
-- Chạy thử qua Docker: ./run-sql.sh practice/buoi_7_toi_uu_va_transaction.sql
-- ============================================================================

-- ============================================================================
-- CHUẨN BỊ BẢNG LỚN 300.000 DÒNG ĐỂ ĐO TỐC ĐỘ THẬT (Slide 4, 14-15)
-- ============================================================================
CREATE TABLE IF NOT EXISTS b7_orders (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    status ENUM('PENDING', 'PAID', 'SHIPPED', 'CANCELLED') NOT NULL,
    total DECIMAL(12, 2) NOT NULL,
    created_at DATETIME NOT NULL
) ENGINE=InnoDB;

-- Bỏ comment đoạn INSERT dưới đây và chạy 1 LẦN để bơm 300.000 dòng (mất ~2-4 giây):
/*
INSERT INTO b7_orders (customer_id, customer_name, status, total, created_at)
SELECT
    1 + (seq % 10000),
    CONCAT(ELT(1 + (seq % 5), 'Nguyen', 'Tran', 'Le', 'Pham', 'Hoang'), ' User ', seq),
    ELT(1 + (seq % 4), 'PENDING', 'PAID', 'SHIPPED', 'CANCELLED'),
    ROUND(50000 + (RAND(seq) * 5000000), 0),
    TIMESTAMPADD(SECOND, seq * 60, '2025-01-01 00:00:00')
FROM seq_1_to_300000;
*/


-- ============================================================================
-- PHẦN 1: ĐỌC EXPLAIN & B-TREE INDEX (Slide 3-6, 14-15)
-- ============================================================================

-- Bài 1.1: Quét toàn bảng (Full Table Scan — type = ALL)
-- Chạy EXPLAIN và EXPLAIN ANALYZE cho:
--   SELECT id, status, total FROM b7_orders WHERE customer_id = 42;
-- Ghi lại: type = ?, key = ?, rows = ?, r_total_time_ms = ?
-- Viết SQL bên dưới:


-- ============================================================================
-- PHẦN 2: COMPOSITE INDEX & QUY TẮC LEFTMOST PREFIX (Slide 7-8)
-- ============================================================================

-- Bài 2.1: Tạo Composite Index giống hệt Slide 7:
--   CREATE INDEX idx_b7_cust_status_date ON b7_orders (customer_id, status, created_at);
-- Sau đó chạy EXPLAIN cho ĐỦ 6 trường hợp ở Slide 8 và quan sát cột `key`, `key_len`, `type`, `rows`:
--   1) WHERE customer_id = 42                                                   (Dùng cột 1)
--   2) WHERE customer_id = 42 AND status = 'PAID'                               (Dùng 2 cột)
--   3) WHERE customer_id = 42 AND status = 'PAID' AND created_at > '2025-03-01' (Dùng cả 3 cột!)
--   4) WHERE status = 'PAID'                                                    (KHÔNG dùng index!)
--   5) WHERE customer_id = 42 AND created_at > '2025-03-01'                     (Chỉ dùng customer_id)
--   6) WHERE customer_id > 9900 AND status = 'PAID'                             (Sau '>' cột sau ít tác dụng)
-- Viết SQL bên dưới:


-- ============================================================================
-- PHẦN 3: COVERING INDEX & TRÁNH `SELECT *` (Slide 9 & Slide 17)
-- ============================================================================

-- Bài 3.1: So sánh `SELECT *` vs Covering Index
-- Tạo index: CREATE INDEX idx_b7_cover ON b7_orders (customer_id, status, total);
-- Chạy EXPLAIN cho 2 câu sau và nhìn vào cột `Extra`:
--   a) SELECT status, total FROM b7_orders WHERE customer_id = 42;  --> Extra có "Using index"!
--   b) SELECT *             FROM b7_orders WHERE customer_id = 42;  --> Phải quay về bảng lấy cột thiếu!
-- Viết SQL bên dưới:


-- ============================================================================
-- PHẦN 4: 3 LỖI LÀM MẤT TÁC DỤNG INDEX (Slide 12-13)
-- ============================================================================

-- Bài 4.1: `LIKE '%abc'` vs `LIKE 'abc%'` (Slide 12)
-- Tạo index: CREATE INDEX idx_b7_name ON b7_orders (customer_name);
-- So sánh EXPLAIN của:
--   a) WHERE customer_name LIKE '%User 42'  --> type = ALL (mất index!)
--   b) WHERE customer_name LIKE 'Nguyen%'   --> type = range (dùng được index!)
-- Viết SQL bên dưới:


-- Bài 4.2: Bọc hàm & phép tính lên cột index (Slide 13)
-- Tạo index: CREATE INDEX idx_b7_created ON b7_orders (created_at);
--            CREATE INDEX idx_b7_total   ON b7_orders (total);
-- So sánh EXPLAIN ANALYZE giữa cách SAI và cách ĐÚNG:
--   a1) SAI:  WHERE YEAR(created_at) = 2025
--   a2) ĐÚNG: WHERE created_at >= '2025-01-01' AND created_at < '2026-01-01'
--   b1) SAI:  WHERE total * 1.1 > 5500000
--   b2) ĐÚNG: WHERE total > 5000000
-- Viết SQL bên dưới:


-- Bài 4.3: ORDER BY tránh `Using filesort` (Slide 10 & Slide 15)
-- So sánh EXPLAIN giữa:
--   a) SELECT id, created_at FROM b7_orders ORDER BY created_at DESC LIMIT 10; (dùng idx_b7_created -> không filesort)
--   b) SELECT id, total FROM b7_orders WHERE status = 'PAID' ORDER BY created_at DESC LIMIT 10;
-- Viết SQL bên dưới:


-- ============================================================================
-- PHẦN 5: SLOW QUERY LOG (Slide 16)
-- ============================================================================
-- Chạy trong terminal bằng tài khoản root để xem cấu hình slow query log của container:
--   docker exec -it learn_mariadb mariadb -uroot -prootpass -e "SHOW VARIABLES LIKE 'slow_query%'; SHOW VARIABLES LIKE 'long_query_time';"
-- Bật thử:
--   SET GLOBAL slow_query_log = 'ON';
--   SET GLOBAL long_query_time = 0.05; -- ghi lại mọi query chậm hơn 50ms


-- ============================================================================
-- PHẦN 6: LAB 2 TERMINAL — 3 HIỆN TƯỢNG & 4 MỨC ISOLATION LEVEL (Slide 18-24)
-- ============================================================================
-- Mở 2 Terminal song song (Terminal A và Terminal B):
--   docker exec -it learn_mariadb mariadb -uhocvien -phocvienpass hoc_mariadb
--
-- Chuẩn bị bảng tài khoản nhỏ (chạy 1 lần):
CREATE TABLE IF NOT EXISTS b7_accounts (
    id INT PRIMARY KEY,
    balance DECIMAL(12, 2) NOT NULL
) ENGINE=InnoDB;
INSERT IGNORE INTO b7_accounts VALUES (1, 1000), (2, 1000);

-- --- LAB 6.1: DIRTY READ (Slide 19 — chỉ xảy ra ở READ UNCOMMITTED) ---
-- [Terminal B]: SET SESSION TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
--               BEGIN;
-- [Terminal A]: BEGIN;
--               UPDATE b7_accounts SET balance = 500 WHERE id = 1; -- CHƯA COMMIT!
-- [Terminal B]: SELECT balance FROM b7_accounts WHERE id = 1;      --> B đọc thấy 500 (dữ liệu bẩn!)
-- [Terminal A]: ROLLBACK;                                          --> balance quay về 1000!
-- [Terminal B]: COMMIT; (B đã dùng số 500 không hề tồn tại!)
-- -> Thử đổi B sang `READ COMMITTED` rồi làm lại: B sẽ chỉ thấy 1000!

-- --- LAB 6.2: NON-REPEATABLE READ (Slide 20 — xảy ra ở READ COMMITTED) ---
-- [Terminal A]: SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
--               BEGIN;
--               SELECT balance FROM b7_accounts WHERE id = 1;      --> Lần 1 thấy 1000
-- [Terminal B]: BEGIN;
--               UPDATE b7_accounts SET balance = 500 WHERE id = 1;
--               COMMIT;
-- [Terminal A]: SELECT balance FROM b7_accounts WHERE id = 1;      --> Lần 2 thấy 500 (đã bị đổi giữa chừng!)
--               COMMIT;
-- -> Thử đổi A về `REPEATABLE READ` (mặc định InnoDB) rồi làm lại: cả 2 lần A đều thấy cùng 1 giá trị!

-- --- LAB 6.3: PHANTOM READ & NEXT-KEY LOCK (Slide 21 & 23) ---
-- [Terminal A]: SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
--               BEGIN;
--               SELECT COUNT(*) FROM b7_accounts WHERE balance >= 500;  --> đếm lần 1
-- [Terminal B]: INSERT INTO b7_accounts VALUES (3, 800); COMMIT;
-- [Terminal A]: SELECT COUNT(*) FROM b7_accounts WHERE balance >= 500;  --> tăng thêm 1 dòng "ma"!
--               COMMIT;
-- -> Thử lặp lại trên `REPEATABLE READ` và `SERIALIZABLE` để cảm nhận sự khác biệt về khóa & tốc độ!

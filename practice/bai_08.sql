-- ============================================================================
-- BÀI 8 (Giai đoạn 2): Benchmark 300.000 dòng & Tối ưu bằng EXPLAIN ANALYZE
-- Chạy thử: ./run-sql.sh practice/bai_08.sql
-- ============================================================================
-- KIẾN THỨC CỐT LÕI:
--   Bảng có 5-10 dòng thì câu query nào cũng chạy 1ms nên không thấy tác dụng của Index.
--   MariaDB có sẵn Sequence Engine (seq_1_to_300000) giúp sinh 300.000 dòng trong ~2 giây!
--   Dùng EXPLAIN ANALYZE (chạy thật câu query) để xem:
--     - r_rows: số dòng thực tế phải quét
--     - r_total_time_ms: thời gian chạy thật tính bằng mili-giây
-- ============================================================================

-- BƯỚC 1: Tạo bảng lớn & sinh 300.000 dòng đơn hàng giả (chỉ cần chạy 1 lần!)
CREATE TABLE IF NOT EXISTS don_hang_lon (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    khach_hang_id INT NOT NULL,
    trang_thai ENUM('cho_xu_ly', 'dang_giao', 'hoan_thanh', 'da_huy') NOT NULL,
    tong_tien DECIMAL(12, 2) NOT NULL,
    ngay_dat DATETIME NOT NULL
);

-- Bỏ comment đoạn INSERT bên dưới để bơm 300.000 dòng (chỉ chạy 1 lần, tốn ~2-4 giây):
/*
INSERT INTO don_hang_lon (khach_hang_id, trang_thai, tong_tien, ngay_dat)
SELECT
    1 + (seq % 10000),
    ELT(1 + (seq % 4), 'cho_xu_ly', 'dang_giao', 'hoan_thanh', 'da_huy'),
    ROUND(100000 + (RAND(seq) * 5000000), 0),
    TIMESTAMPADD(SECOND, seq * 60, '2025-01-01 00:00:00')
FROM seq_1_to_300000;
*/

-- ============================================================================
-- BÀI TẬP THỰC HÀNH ĐO HIỆU NĂNG:

-- Câu 1: Đo tốc độ TRƯỚC KHI CÓ INDEX (Full Table Scan)
-- Chạy EXPLAIN ANALYZE cho câu query tìm các đơn 'hoan_thanh' của khach_hang_id = 42
-- trong tháng 3/2025. Ghi lại số ms và số dòng phải quét!
-- Viết SQL bên dưới:


-- Câu 2: Đánh Index hợp lý và đo lại SAU KHI CÓ INDEX
-- Hãy suy nghĩ nên đánh Index theo thứ tự cột nào:
--   (khach_hang_id, trang_thai, ngay_dat) hay (ngay_dat, trang_thai, khach_hang_id)?
-- Tạo Index bạn chọn rồi chạy lại EXPLAIN ANALYZE ở Câu 1 -> so sánh tốc độ (từ ~100ms xuống <1ms)!
-- Viết SQL bên dưới:


-- Câu 3: Bẫy OFFSET Pagination trên bảng lớn (Deep Pagination)
-- So sánh EXPLAIN ANALYZE giữa 2 cách phân trang trang thứ 10.000:
--   a) Offset: SELECT * FROM don_hang_lon ORDER BY id LIMIT 20 OFFSET 200000;
--   b) Keyset/Cursor Pagination (chuẩn senior!):
--      SELECT * FROM don_hang_lon WHERE id > 200000 ORDER BY id LIMIT 20;
-- Viết SQL bên dưới:

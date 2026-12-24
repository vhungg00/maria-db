-- ============================================================================
-- BÀI 7 (Giai đoạn 2): B-Tree Index, Composite Index & Leftmost Prefix
-- Chạy thử: ./run-sql.sh practice/bai_07.sql
-- ============================================================================
-- KIẾN THỨC CỐT LÕI:
--   - InnoDB lưu dữ liệu theo Clustered Index (chính là PRIMARY KEY).
--   - Secondary Index lưu (cột_index + PRIMARY KEY) -> nếu thiếu cột cần SELECT,
--     DB phải "quay lại" bảng chính (Bookmark Lookup).
--   - Covering Index: Index chứa đủ mọi cột trong SELECT -> cực nhanh ("Using index").
--   - Quy tắc Leftmost Prefix: Index (A, B, C) dùng được cho:
--       (A), (A, B), (A, B, C) — KHÔNG dùng được nếu chỉ lọc WHERE B = ... hoặc C = ...!
--   - BẪY HAY GẶP: Bọc hàm lên cột index (vd: WHERE YEAR(ngay_dat) = 2026)
--     sẽ làm MariaDB KHÔNG dùng được Index (Full Table Scan)!
-- ============================================================================

-- Câu 1: Xem tất cả các index hiện có trên bảng `don_hang` và `san_pham`
-- (Gợi ý: SHOW INDEX FROM ...;)
-- Viết SQL bên dưới:


-- Câu 2: Tạo Composite Index (trang_thai, ngay_dat) trên bảng `don_hang`
-- Viết SQL bên dưới:


-- Câu 3: Kiểm chứng quy tắc Leftmost Prefix bằng EXPLAIN
-- Chạy EXPLAIN cho 3 câu query sau và quan sát cột `key` (index được chọn) và `type`:
--   a) WHERE trang_thai = 'hoan_thanh' AND ngay_dat >= '2026-05-01'
--   b) WHERE trang_thai = 'hoan_thanh'
--   c) WHERE ngay_dat >= '2026-05-01'   (bỏ qua cột bên trái trang_thai!)
-- Viết SQL bên dưới:


-- Câu 4: Kiểm chứng bẫy bọc hàm lên cột index (SARGable vs Non-SARGable)
-- So sánh EXPLAIN của 2 cách viết tìm đơn hàng trong năm 2026:
--   Cách sai:   WHERE trang_thai = 'hoan_thanh' AND YEAR(ngay_dat) = 2026
--   Cách chuẩn: WHERE trang_thai = 'hoan_thanh' AND ngay_dat >= '2026-01-01' AND ngay_dat < '2027-01-01'
-- (Hãy thử chạy lại trên bảng 300.000 dòng ở Bài 8 để thấy chênh lệch tốc độ rõ rệt!)
-- Viết SQL bên dưới:


-- Câu 5: Covering Index
-- Chạy EXPLAIN SELECT trang_thai, ngay_dat FROM don_hang WHERE trang_thai = 'hoan_thanh';
-- Quan sát cột `Extra` có xuất hiện "Using index" không — giải thích vì sao!
-- Viết SQL bên dưới:

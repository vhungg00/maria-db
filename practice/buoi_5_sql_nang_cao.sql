-- ============================================================================
-- BÀI TẬP BÁM SÁT TÀI LIỆU BUỔI 5:
-- "SQL nâng cao: JOIN, GROUP BY, Subquery, CTE, Window Function và UNION"
-- Chạy thử qua Docker: ./run-sql.sh practice/buoi_5_sql_nang_cao.sql
-- ============================================================================

-- ============================================================================
-- PHẦN 1: JOIN & TÍCH DESCARTES (Slide 3, 4, 8)
-- ============================================================================

-- Bài 1.1 (INNER JOIN):
-- Lấy tên khách hàng và mã đơn hàng của những khách ĐÃ có đơn.
-- Tự nhẩm trước: kết quả có bao nhiêu dòng? Khách nào bị loại?


-- Bài 1.2 (LEFT JOIN):
-- Lấy TẤT CẢ khách hàng và mã đơn hàng của họ (khách chưa có đơn hiện NULL).
-- Sắp xếp theo kh.id, dh.id.


-- Bài 1.3 (RIGHT JOIN):
-- Dùng RIGHT JOIN giữa `chi_tiet_don_hang` (trái) và `san_pham` (phải) để liệt kê
-- TẤT CẢ sản phẩm kể cả sản phẩm chưa từng bán được (đơn hàng = NULL).


-- Bài 1.4 (Mô phỏng FULL OUTER JOIN trong MariaDB — Slide 3-4):
-- LƯU Ý: MariaDB KHÔNG có từ khóa `FULL OUTER JOIN` trực tiếp!
-- Hãy mô phỏng FULL OUTER JOIN giữa 2 tập nhỏ sau bằng `LEFT JOIN ... UNION RIGHT JOIN ...`:
--   Tập A (khách hàng có đơn): SELECT DISTINCT khach_hang_id AS id FROM don_hang
--   Tập B (tất cả khách hàng): SELECT id FROM khach_hang
-- Hoặc thử trên 2 bảng tạm A = {1,2,3} và B = {2,3,4} đúng ví dụ Slide 4:
--   WITH A AS (SELECT 1 AS v UNION ALL SELECT 2 UNION ALL SELECT 3),
--        B AS (SELECT 2 AS v UNION ALL SELECT 3 UNION ALL SELECT 4)
--   ... (viết LEFT JOIN UNION RIGHT JOIN để ra đủ 4 cặp: (1,NULL), (2,2), (3,3), (NULL,4)!)


-- ============================================================================
-- PHẦN 2: UNION vs UNION ALL (Slide 5, 6, 7)
-- ============================================================================

-- Bài 2.1 (So sánh UNION và UNION ALL):
-- Chạy 2 câu truy vấn để gộp theo chiều DỌC:
--   Tập 1: sản phẩm có giá > 15.000.000
--   Tập 2: sản phẩm có ton_kho >= 15
--   (Lấy 2 cột: id, ten_san_pham)
-- a) Dùng `UNION`     -> quan sát sản phẩm thỏa CẢ 2 điều kiện (iPhone 15, Samsung S24) chỉ hiện 1 lần!
-- b) Dùng `UNION ALL` -> quan sát chúng xuất hiện 2 lần!


-- Bài 2.2 (Gộp 2 nguồn dữ liệu khác bảng có cùng cấu trúc cột — Slide 6):
-- Gộp danh sách "Hoạt động trong tháng 5/2026" gồm 2 loại sự kiện (3 cột: ngay, loai, mo_ta):
--   - Sự kiện 1: Khách hàng đăng ký mới (từ `khach_hang`, cột ngay_dang_ky, 'DANG_KY', ho_ten)
--   - Sự kiện 2: Đơn hàng mới đặt (từ `don_hang`, cột DATE(ngay_dat), 'DON_HANG', CONCAT('Đơn #', id))
-- Dùng UNION ALL và sắp xếp ORDER BY ngay ASC ở CUỐI câu lệnh!


-- ============================================================================
-- PHẦN 3: GROUP BY, HAVING, SUBQUERY & EXISTS (Slide 9 -> 14)
-- ============================================================================

-- Bài 3.1 (GROUP BY + HAVING — Slide 10-11):
-- Thống kê số đơn và tổng tiền của từng khách hàng.
-- Chỉ giữ những khách hàng có tổng tiền >= 25.000.000 (lọc bằng HAVING).


-- Bài 3.2 (Scalar Subquery — Slide 12):
-- Tìm các đơn hàng có tổng tiền LỚN HƠN tổng tiền trung bình của tất cả các đơn hàng.
-- (Gợi ý: tạo CTE `don_tong` tính tổng tiền từng đơn trước, rồi lọc `WHERE tong_tien > (SELECT AVG(tong_tien) FROM don_tong)`.)


-- Bài 3.3 (EXISTS vs NOT EXISTS — Slide 13-14):
-- a) Dùng `EXISTS` tìm các khách hàng ĐÃ có ít nhất 1 đơn hàng (mỗi khách chỉ hiện 1 lần!).
-- b) Dùng `NOT EXISTS` tìm các khách hàng CHƯA có đơn hàng nào.


-- ============================================================================
-- PHẦN 4: CTE & WITH RECURSIVE (Slide 15 -> 17)
-- ============================================================================

-- Bài 4.1 (CTE nhiều bước — Slide 15-16):
-- Dùng `WITH` đặt tên `customer_spending` tính tổng chi tiêu từng khách hàng,
-- sau đó từ `customer_spending` lọc những khách chi >= 20.000.000 và JOIN lấy `ho_ten`, `thanh_pho`.


-- Bài 4.2 (WITH RECURSIVE duyệt cây — Slide 17):
-- Tạo nhanh 1 CTE đệ quy sinh bảng nhân sự giả (Giám đốc -> Quản lý -> Nhân viên)
-- hoặc dùng bảng `cay_danh_muc` ở bài 5 để in ra toàn bộ cấp bậc (cap_do = 0, 1, 2...).


-- ============================================================================
-- PHẦN 5: WINDOW FUNCTIONS — ROW_NUMBER, RANK, DENSE_RANK, SUM() OVER (Slide 18 -> 21)
-- ============================================================================

-- Bài 5.1 (So sánh ROW_NUMBER vs RANK vs DENSE_RANK — Slide 18-20):
-- Hãy viết query trên tập dữ liệu giả lập đúng Slide 19-20 (3tr, 2tr, 2tr, 1tr)
-- HOẶC xếp hạng bảng `chi_tiet_don_hang` theo `so_luong DESC`:
--   In đồng thời 3 cột: ROW_NUMBER(), RANK(), DENSE_RANK()
--   Quan sát kết quả khi có dòng đồng hạng:
--     RANK()       -> 1, 2, 2, 4 (bỏ hạng 3)
--     DENSE_RANK() -> 1, 2, 2, 3 (liên tiếp)


-- Bài 5.2 (SUM() OVER với ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW — Slide 21):
-- Tính tổng doanh thu LŨY KẾ sau mỗi đơn hàng sắp xếp theo `ngay_dat, ma_don`.
-- Viết rõ khung cửa sổ:
--   SUM(tong_tien) OVER (
--       ORDER BY ngay_dat, ma_don
--       ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
--   ) AS tong_luy_ke

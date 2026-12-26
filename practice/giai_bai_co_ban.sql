-- 1. Xem tất cả đơn hàng sắp xếp giá từ cao đến thấp
-- SELECT * FROM san_pham ORDER BY gia DESC;


-- 2. Tìm các sản phẩm có giá trên 200 triệu
-- SELECT ten_san_pham, gia, ton_kho
-- FROM san_pham
-- WHERE gia > 2000000;

-- 3. JOIN: Hiển thị tên sản phẩm kèm tên danh mục
-- SELECT sp.ten_san_pham, sp.gia, dm.ten_danh_muc
-- FROM san_pham sp
-- JOIN danh_muc dm ON sp.danh_muc_id = dm.id
-- ORDER BY sp.gia ASC;

-- 4. GROUP BY: Đếm số lượng sản phẩm và giá trung bình theo từng danh mục
-- SELECT
--     dm.ten_danh_muc,
--     COUNT(sp.id) as so_san_pham,
--     ROUND(AVG(sp.gia), 2) as gia_trung_binh
-- FROM danh_muc dm
-- LEFT JOIN san_pham sp ON sp.danh_muc_id = dm.id
-- GROUP BY dm.id, dm.ten_danh_muc
-- ORDER BY dm.id;
 

-- 5. Tính tổng tiền của mỗi đơn hàng kèm tên khách hàng
-- [NOTE]: Có thể `JOIN` liên tiếp nhiều bảng.
--         `SUM(ct.so_luong * ct.don_gia)` tính `so_luong * don_gia` của từng dòng chi tiết rồi cộng gộp theo từng `dh.id`.
--         `ORDER BY tong_tien DESC` dùng được alias cột `tong_tien` vì `ORDER BY` chạy SAU `SELECT`.
-- SELECT 
--     dh.id as ma_don,
--     kh.ho_ten,
--     SUM(ct.so_luong * ct.don_gia) as tong_tien
-- FROM don_hang dh
-- JOIN khach_hang kh ON dh.khach_hang_id = kh.id
-- JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
-- GROUP BY dh.id
-- ORDER BY tong_tien;
-- ============================================================================
-- PHẦN A: SELECT, WHERE, LIKE, BETWEEN, IN, ORDER BY, LIMIT (Bài 6 -> 10)
-- ============================================================================

-- Bài 6: Lấy tên, giá, tồn kho của sản phẩm giá từ 5.000.000 đến 25.000.000
-- [NOTE]: `BETWEEN a AND b` tương đương `gia >= a AND gia <= b` (lấy luôn cả 2 đầu mút!).
-- SELECT
--     sp.ten_san_pham,
--     sp.gia,
--     sp.ton_kho
-- FROM san_pham sp
-- WHERE gia BETWEEN 5000000 AND 25000000
-- ORDER BY gia DESC;

-- Bài 7: Lấy TOP 3 sản phẩm đắt nhất
-- [NOTE]: `LIMIT 3` cắt đúng 3 dòng đầu sau khi đã sắp xếp.
--         Phân trang: `LIMIT 10 OFFSET 20` (bỏ 20 dòng đầu, lấy 10 dòng tiếp).
-- SELECT sp.id, sp.ten_san_pham, sp.gia
-- FROM san_pham sp
-- ORDER BY gia DESC
-- LIMIT 3;

-- Bài 8: Tìm sản phẩm có tên chứa chữ 'Pro' hoặc 'Air'
-- [NOTE]: Trong `LIKE`, ký tự `%` đại diện cho 0 hoặc nhiều ký tự bất kỳ; `_` đại diện đúng 1 ký tự.
--         Lưu ý tối ưu (Buổi 7): `LIKE '%Pro%'` (có `%` ở đầu) KHÔNG dùng được B-Tree Index!
--         Còn `LIKE 'iPhone%'` (chỉ có `%` ở cuối) thì dùng được Index.
-- SELECT sp.id, sp.ten_san_pham, sp.gia
-- FROM san_pham sp
-- WHERE sp.ten_san_pham LIKE '%Prod%'
--     OR sp.ten_san_pham LIKE '%Air%';

-- Bài 9: Khách hàng ở 'Hà Nội' hoặc 'Đà Nẵng', mới đăng ký nhất lên trước
-- [NOTE]: `IN ('A', 'B')` gọn hơn viết `thanh_pho = 'A' OR thanh_pho = 'B'`.
--         Chuỗi trong SQL chuẩn luôn dùng dấu nháy đơn `'...'` (không dùng nháy kép).
-- SELECT kh.id, kh.ho_ten, kh.thanh_pho, kh.ngay_dang_ky
-- FROM khach_hang kh
-- WHERE thanh_pho IN ('Hà Nội', 'Đà Nẵng')
-- ORDER BY ngay_dang_ky DESC;

-- Bài 10: Liệt kê các thành phố KHÔNG TRÙNG NHAU
-- [NOTE]: `DISTINCT` loại các dòng có giá trị trùng nhau (giống `new Set(...)` trong JS).
-- SELECT DISTINCT thanh_pho
-- FROM khach_hang
-- ORDER BY thanh_pho;

-- ============================================================================
-- PHẦN B: INNER JOIN, LEFT JOIN, RIGHT JOIN & BẪY WHERE/ON (Bài 11 -> 15)
-- ============================================================================

-- Bài 11: Tìm khách hàng CHƯA TỪNG đặt đơn hàng nào (Anti-Join)
-- [NOTE]: Pattern kinh điển! `LEFT JOIN` giữ toàn bộ `khach_hang`; ai không có đơn thì `dh.id` là `NULL`.
--         BẮT BUỘC viết `IS NULL`, KHÔNG viết `= NULL` (mọi phép `= NULL` trong SQL đều sai!).
-- SELECT kh.id, kh.ho_ten, kh.thanh_pho
-- FROM khach_hang kh
-- LEFT JOIN don_hang dh ON kh.id = dh.khach_hang_id
-- WHERE dh.id IS NULL
-- ORDER BY kh.id DESC;

-- Bài 13: Liệt kê chi tiết tất cả các món đã bán (nối đủ 5 bảng)
-- [NOTE]: Đi theo chuỗi khóa ngoại: don_hang -> khach_hang, don_hang -> chi_tiet_don_hang -> san_pham -> danh_muc.
--         `ORDER BY dh.id, sp.id`: sắp theo `dh.id` trước; cùng `dh.id` thì sắp tiếp theo `sp.id`.
-- SELECT
--     dh.id AS ma_don,
--     kh.ho_ten AS ho_ten_khach,
--     sp.ten_san_pham,
--     dm.ten_danh_muc,
--     ct.so_luong,
--     (ct.so_luong * ct.don_gia) as thanh_tien
-- FROM don_hang dh
-- JOIN khach_hang kh        ON dh.khach_hang_id = kh.id
-- JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
-- JOIN san_pham sp          ON ct.san_pham_id = sp.id
-- JOIN danh_muc dm          ON dm.id = sp.danh_muc_id
-- ORDER BY dh.id, sp.id;

-- Bài 14: Liệt kê TẤT CẢ khách hàng kèm mã đơn 'hoan_thanh'
-- [NOTE - BẪY KINH ĐIỂN]:
--   Nếu đặt `WHERE dh.trang_thai = 'hoan_thanh'`, những khách có `dh.trang_thai` là NULL
--   sẽ bị `WHERE` loại sạch -> biến `LEFT JOIN` thành `INNER JOIN`!
--   Đưa điều kiện lọc bảng phải lên mệnh đề `ON` (`AND dh.trang_thai = 'hoan_thanh'`)
--   thì bảng trái `khach_hang` vẫn được giữ đủ 100%.
-- SELECT
--     kh.id AS ma_khach_hang,
--     kh.ho_ten,
--     kh.thanh_pho,
--     dh.id AS ma_don_hoan_thanh,
--     dh.trang_thai
-- FROM khach_hang kh
-- LEFT JOIN don_hang dh
--     ON dh.khach_hang_id = kh.id
--     AND dh.trang_thai = 'hoan_thanh'
-- ORDER BY kh.id, dh.id;

-- Bài 15: Liệt kê tất cả đơn hàng của khách hàng ở 'Hà Nội'
-- [NOTE]: Ở đây ta chỉ muốn lấy đơn của khách Hà Nội (không cần giữ khách chưa mua) -> dùng `JOIN` + `WHERE`.
-- SELECT
--     dh.id AS ma_don,
--     kh.ho_ten,
--     kh.thanh_pho,
--     dh.ngay_dat,
--     dh.trang_thai
-- FROM don_hang dh
-- JOIN khach_hang kh
--     ON dh.khach_hang_id = kh.id
-- WHERE kh.thanh_pho = 'Hà Nội'
-- ORDER BY dh.ngay_dat;

-- ============================================================================
-- PHẦN C: GROUP BY, HAVING & HÀM TỔNG HỢP (Bài 16 -> 20)
-- ============================================================================

-- Bài 16: Tính tổng doanh thu các đơn 'hoan_thanh'
-- [NOTE]: Khi dùng `SUM()` mà không có `GROUP BY`, SQL gộp TOÀN BỘ kết quả thành 1 dòng duy nhất.
--         `COALESCE(a, 0)` giống toán tử `a ?? 0` trong JS: nếu không có đơn nào (`SUM` trả `NULL`) thì hiện `0`.
SELECT SUM(ct.so_luong * ct.don_gia) AS tong_doanh_thu_hoan_thanh
FROM don_hang dh
JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
WHERE dh.trang_thai = 'hoan_thanh';

-- Cho 2 bảng san_pham và danh_muc.

-- Viết câu lệnh SQL để:
-- 1. Lấy tên sản phẩm (ten_san_pham).
-- 2. Lấy giá sản phẩm (gia).
-- 3. Lấy tên danh mục (ten_danh_muc).
-- 4. Kết nối bảng san_pham với danh_muc thông qua danh_muc_id và id.
-- 5. Chỉ lấy sản phẩm có giá từ 100.000 đến 500.000.
-- 6. Chỉ lấy sản phẩm thuộc danh mục có ID là 1 hoặc 2.
-- 7. Sắp xếp giá sản phẩm từ cao xuống thấp.
-- 8. Chỉ hiển thị 10 sản phẩm đầu tiên.
-- Kiến thức SQL cần sử dụng
-- Từ khóa	Yêu cầu
-- SELECT	Chọn cột cần hiển thị
-- JOIN	Kết nối hai bảng
-- ON	Điều kiện liên kết bảng
-- WHERE	Lọc dữ liệu
-- BETWEEN	Lọc theo khoảng
-- IN	Lọc theo danh sách
-- AND	Kết hợp điều kiện
-- ORDER BY	Sắp xếp
-- DESC	Giảm dần
-- LIMIT	Giới hạn số dòng
-- Tên dạng bài: Truy vấn nhiều bảng kết hợp điều kiện lọc, sắp xếp và giới hạn kết quả.
-- SELECT 
--     sp.ten_san_pham,
--     sp.gia,
--     dm.ten_danh_muc
-- FROM san_pham sp
-- JOIN danh_muc dm
--     ON sp.danh_muc_id = dm.id
-- WHERE sp.gia BETWEEN 5500000 AND 27500000
--     AND dm.id IN (1, 2, 3)
-- ORDER BY sp.gia DESC
-- LIMIT 10;
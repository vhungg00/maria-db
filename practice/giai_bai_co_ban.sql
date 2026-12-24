-- 1. Xem tất cả đơn hàng sắp xếp giá từ cao đến thấp
-- SELECT * FROM san_pham ORDER BY gia DESC;


-- 2. Tìm các sản phẩm có giá trên 200 triệu
SELECT ten_san_pham, gia, ton_kho
FROM san_pham
WHERE gia > 2000000;

-- 3. JOIN: Hiển thị tên sản phẩm kèm tên danh mục
SELECT sp.ten_san_pham, sp.gia, dm.ten_danh_muc
FROM san_pham sp
JOIN danh_muc dm ON sp.danh_muc_id = dm.id;

-- 4. GROUP BY: Đếm số lượng sản phẩm và giá trung bình theo từng danh mục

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
SELECT 
    sp.ten_san_pham,
    sp.gia,
    dm.ten_danh_muc
FROM san_pham sp
JOIN danh_muc dm
    ON sp.danh_muc_id = dm.id
WHERE sp.gia BETWEEN 5500000 AND 27500000
    AND dm.id IN (1, 2, 3)
ORDER BY sp.gia DESC
LIMIT 10;
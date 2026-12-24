-- ============================================================================
-- BÀI 1 (Giai đoạn 1): SELECT, WHERE, JOIN, GROUP BY, HAVING
-- Cách chạy xem kết quả qua Docker:
--   ./run-sql.sh practice/bai_01.sql
-- ============================================================================

-- Xem tất cả sản phẩm, sắp xếp giá từ cao đến thấp
SELECT * FROM san_pham ORDER BY gia ASC

-- Câu 1: Lọc & Sắp xếp
-- Lấy ten_san_pham, gia, ton_kho của các sản phẩm có giá từ 5.000.000 đến 30.000.000,
-- sắp xếp tồn kho từ thấp đến cao.
-- Viết SQL bên dưới:


-- Câu 2: INNER JOIN + Tính toán
-- Liệt kê tất cả sản phẩm gồm: ten_san_pham, ten_danh_muc, gia_tri_ton_kho (gia * ton_kho).
-- Viết SQL bên dưới:


-- Câu 3: LEFT JOIN tìm bản ghi thiếu
-- Tìm những khách hàng CHƯA TỪNG đặt đơn hàng nào.
-- Viết SQL bên dưới:


-- Câu 4: GROUP BY + HAVING
-- Thống kê theo từng thanh_pho: có bao nhiêu khách hàng, và tổng số đơn hàng họ đã đặt.
-- Chỉ lấy các thành phố có tổng số đơn >= 1.
-- (Chú ý: cẩn thận COUNT(*) vs COUNT(DISTINCT ...) và COUNT(dh.id) khi dùng LEFT JOIN!)
-- Viết SQL bên dưới:


-- Câu 5: Tổng hợp nhiều bảng + xử lý NULL
-- Tính tổng tiền đã mua của từng khách hàng CHỈ TÍNH các đơn có trang_thai = 'hoan_thanh',
-- hiển thị cả khách hàng chưa có đơn hoàn thành nào (tổng tiền hiện 0 thay vì NULL).
-- Viết SQL bên dưới:

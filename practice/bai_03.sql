-- ============================================================================
-- BÀI 3 (Giai đoạn 1): Subquery, EXISTS vs IN & CTE (WITH)
-- Chạy thử: ./run-sql.sh practice/bai_03.sql
-- ============================================================================
-- KIẾN THỨC CỐT LÕI:
--   - Scalar Subquery: trả về đúng 1 giá trị (vd: WHERE gia > (SELECT AVG(gia)...))
--   - EXISTS vs IN: EXISTS dừng ngay khi gặp dòng khớp đầu tiên và KHÔNG dính bẫy NULL
--     như NOT IN (nếu subquery trả về dù chỉ 1 giá trị NULL, NOT IN luôn trả rỗng!).
--   - CTE (Common Table Expression):
--       WITH ten_bang_tam AS (SELECT ...)
--       SELECT * FROM ten_bang_tam;
--     Giúp chia nhỏ câu SQL phức tạp thành các bước đọc từ trên xuống như code sạch.
-- ============================================================================

-- Câu 1: Scalar Subquery
-- Lấy danh sách sản phẩm có giá CAO HƠN giá trung bình của toàn bộ sản phẩm,
-- hiển thị thêm cột chenh_lech = gia - gia_trung_binh.
-- Viết SQL bên dưới:


-- Câu 2: EXISTS vs IN
-- Tìm các khách hàng ĐÃ TỪNG mua ít nhất 1 sản phẩm thuộc danh mục 'Laptop'.
-- Thử viết bằng EXISTS (gợi ý: nối don_hang -> chi_tiet_don_hang -> san_pham -> danh_muc).
-- Viết SQL bên dưới:


-- Câu 3: Correlated Subquery (Subquery tương quan)
-- Với mỗi danh mục, tìm sản phẩm có GIÁ CAO NHẤT trong chính danh mục đó.
-- (Gợi ý: WHERE sp.gia = (SELECT MAX(sp2.gia) FROM san_pham sp2 WHERE sp2.danh_muc_id = sp.danh_muc_id))
-- Viết SQL bên dưới:


-- Câu 4: Refactor bằng CTE (WITH) nhiều tầng
-- Viết 1 câu query gồm 2 CTE nối tiếp nhau:
--   CTE 1 (tong_don_hang): tính tổng tiền của từng đơn hàng có trạng thái 'hoan_thanh'.
--   CTE 2 (chi_tieu_khach): tính tổng chi tiêu và số đơn hoàn thành của từng khách hàng.
-- Cuối cùng SELECT ra các khách hàng có tổng chi tiêu > 20.000.000, sắp xếp giảm dần.
-- Viết SQL bên dưới:


-- Câu 5: Tự kiểm chứng bẫy kinh điển của NOT IN với NULL
-- Giải thích (bằng comment) tại sao:
--   SELECT * FROM khach_hang WHERE id NOT IN (1, 2, NULL);
-- lại KHÔNG trả về dòng nào, trong khi dùng NOT EXISTS thì vẫn chạy đúng!
-- Viết SQL kiểm chứng bên dưới:

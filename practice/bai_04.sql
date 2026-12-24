-- ============================================================================
-- BÀI 4 (Giai đoạn 1): Window Functions (Vũ khí mạnh nhất của SQL hiện đại)
-- Chạy thử: ./run-sql.sh practice/bai_04.sql
-- ============================================================================
-- KIẾN THỨC CỐT LÕI:
--   Khác với GROUP BY (gộp nhiều dòng thành 1), Window Function GIỮ NGUYÊN số dòng
--   nhưng tính toán được trên 1 "cửa sổ" các dòng liên quan:
--
--     <hàm>() OVER (
--         PARTITION BY <cột_chia_nhóm>   -- giống GROUP BY nhưng không gộp dòng
--         ORDER BY <cột_sắp_xếp>
--     )
--
--   Các hàm hay dùng nhất:
--     - Xếp hạng:  ROW_NUMBER(), RANK(), DENSE_RANK()
--     - Tổng hợp:  SUM() OVER(...), AVG() OVER(...), COUNT() OVER(...)
--     - So sánh:   LAG(col) (dòng trước), LEAD(col) (dòng sau)
-- ============================================================================

-- Câu 1: Top-N per Group (Bài phỏng vấn kinh điển!)
-- Lấy TOP 2 sản phẩm đắt nhất trong MỖI danh mục.
-- (Gợi ý: dùng CTE đánh số ROW_NUMBER() OVER (PARTITION BY danh_muc_id ORDER BY gia DESC)
--  rồi lọc WHERE rn <= 2 ở ngoài.)
-- Viết SQL bên dưới:


-- Câu 2: Phân biệt ROW_NUMBER vs RANK vs DENSE_RANK
-- Xếp hạng tất cả sản phẩm theo ton_kho giảm dần, hiển thị đồng thời cả 3 cột:
-- rn (ROW_NUMBER), rnk (RANK), drnk (DENSE_RANK).
-- (Nếu chưa có giá trị trùng, hãy thử xếp theo danh_muc_id để thấy rõ sự khác nhau!)
-- Viết SQL bên dưới:


-- Câu 3: Running Total (Doanh thu cộng dồn theo thời gian)
-- Với mỗi đơn hàng (sắp xếp theo ngay_dat tăng dần), hiển thị:
--   ma_don, ngay_dat, tong_tien_don, doanh_thu_cong_don
-- (Gợi ý: tính tong_tien_don trong CTE trước, sau đó dùng
--  SUM(tong_tien_don) OVER (ORDER BY ngay_dat, ma_don) AS doanh_thu_cong_don)
-- Viết SQL bên dưới:


-- Câu 4: Tỷ trọng % trong nhóm (Share of Category)
-- Với mỗi sản phẩm, tính giá trị tồn kho (gia * ton_kho) và tỷ lệ % giá trị tồn kho
-- của sản phẩm đó chiếm bao nhiêu % trong tổng giá trị tồn kho của CÙNG DANH MỤC.
-- (Gợi ý: SUM(gia * ton_kho) OVER (PARTITION BY danh_muc_id))
-- Viết SQL bên dưới:


-- Câu 5: LAG() — So sánh đơn hiện tại với đơn liền trước của CÙNG khách hàng
-- Với mỗi đơn hàng, hiển thị: khach_hang_id, ma_don, ngay_dat,
-- ngay_dat_don_truoc (dùng LAG), và so_ngay_cach_nhau (dùng DATEDIFF).
-- Viết SQL bên dưới:

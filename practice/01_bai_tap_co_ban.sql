-- ============================================================================
-- BỘ 35 BÀI TẬP THỰC HÀNH MARIADB CÓ LỜI GIẢI MẪU (CƠ BẢN -> NÂNG CAO)
-- Cách học cho quen tay:
--   1. Đọc đề + lời giải, chạy thử cả file: ./run-sql.sh practice/01_bai_tap_co_ban.sql
--   2. Copy từng đề sang `practice/bai_01.sql` hoặc phpMyAdmin rồi tự gõ lại không nhìn đáp án!
--
-- CÁC BẢNG TRONG DB `hoc_mariadb`:
--   - danh_muc(id, ten_danh_muc)
--   - san_pham(id, ten_san_pham, gia, ton_kho, danh_muc_id, ngay_tao)
--   - khach_hang(id, ho_ten, email, thanh_pho, ngay_dang_ky)
--   - don_hang(id, khach_hang_id, ngay_dat, trang_thai)
--   - chi_tiet_don_hang(don_hang_id, san_pham_id, so_luong, don_gia)
-- ============================================================================

-- ============================================================================
-- 5 CÂU MẪU KHỞI ĐỘNG
-- ============================================================================

-- 1. Xem tất cả sản phẩm, sắp xếp giá từ cao đến thấp
SELECT * FROM san_pham ORDER BY gia DESC;

-- 2. Tìm các sản phẩm có giá trên 10 triệu
SELECT ten_san_pham, gia, ton_kho
FROM san_pham
WHERE gia > 10000000;

-- 3. JOIN: Hiển thị tên sản phẩm kèm tên danh mục
SELECT sp.ten_san_pham, sp.gia, dm.ten_danh_muc
FROM san_pham sp
JOIN danh_muc dm ON sp.danh_muc_id = dm.id;

-- 4. GROUP BY: Đếm số lượng sản phẩm và giá trung bình theo từng danh mục
SELECT
    dm.ten_danh_muc,
    COUNT(sp.id) AS so_san_pham,
    ROUND(AVG(sp.gia), 0) AS gia_trung_binh
FROM danh_muc dm
LEFT JOIN san_pham sp ON dm.id = sp.danh_muc_id
GROUP BY dm.id, dm.ten_danh_muc;

-- 5. Tính tổng tiền của mỗi đơn hàng kèm tên khách hàng
SELECT
    dh.id AS ma_don,
    kh.ho_ten,
    dh.trang_thai,
    SUM(ct.so_luong * ct.don_gia) AS tong_tien
FROM don_hang dh
JOIN khach_hang kh ON dh.khach_hang_id = kh.id
JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
GROUP BY dh.id, kh.ho_ten, dh.trang_thai
ORDER BY tong_tien DESC;


-- ============================================================================
-- PHẦN A: SELECT, WHERE, LIKE, BETWEEN, IN, ORDER BY, LIMIT (Bài 6 -> 10)
-- ============================================================================

-- Bài 6: Lấy tên, giá, tồn kho của các sản phẩm có giá từ 5.000.000 đến 25.000.000
--        (BETWEEN lấy luôn cả 2 đầu mút), sắp xếp theo giá tăng dần.
SELECT ten_san_pham, gia, ton_kho
FROM san_pham
WHERE gia BETWEEN 5000000 AND 25000000
ORDER BY gia ASC;

-- Bài 7: Lấy TOP 3 sản phẩm đắt nhất trong cửa hàng (ORDER BY + LIMIT).
SELECT id, ten_san_pham, gia
FROM san_pham
ORDER BY gia DESC
LIMIT 3;

-- Bài 8: Tìm các sản phẩm có tên chứa chữ 'Pro' hoặc 'Air' (LIKE '%...%').
SELECT id, ten_san_pham, gia
FROM san_pham
WHERE ten_san_pham LIKE '%Pro%'
   OR ten_san_pham LIKE '%Air%';

-- Bài 9: Lấy danh sách khách hàng sống ở 'Hà Nội' hoặc 'Đà Nẵng' (dùng IN),
--        sắp xếp theo ngay_dang_ky mới nhất lên trước.
SELECT id, ho_ten, thanh_pho, ngay_dang_ky
FROM khach_hang
WHERE thanh_pho IN ('Hà Nội', 'Đà Nẵng')
ORDER BY ngay_dang_ky DESC;

-- Bài 10: Liệt kê tất cả các thành phố KHÔNG TRÙNG NHAU có khách hàng đăng ký.
SELECT DISTINCT thanh_pho
FROM khach_hang
ORDER BY thanh_pho;


-- ============================================================================
-- PHẦN B: INNER JOIN, LEFT JOIN, RIGHT JOIN & BẪY WHERE/ON (Bài 11 -> 15)
-- ============================================================================

-- Bài 11: Tìm những khách hàng CHƯA TỪNG đặt đơn hàng nào (Anti-Join).
SELECT kh.id, kh.ho_ten, kh.thanh_pho
FROM khach_hang kh
LEFT JOIN don_hang dh ON kh.id = dh.khach_hang_id
WHERE dh.id IS NULL;

-- Bài 12: Tìm những sản phẩm CHƯA TỪNG được mua trong bất kỳ đơn hàng nào.
SELECT sp.id, sp.ten_san_pham, sp.gia
FROM san_pham sp
LEFT JOIN chi_tiet_don_hang ct ON sp.id = ct.san_pham_id
WHERE ct.don_hang_id IS NULL;

-- Bài 13: Liệt kê chi tiết tất cả các món đã bán (nối đủ 5 bảng!).
SELECT
    dh.id AS ma_don,
    kh.ho_ten AS ho_ten_khach,
    sp.ten_san_pham,
    dm.ten_danh_muc,
    ct.so_luong,
    (ct.so_luong * ct.don_gia) AS thanh_tien
FROM don_hang dh
JOIN khach_hang kh        ON dh.khach_hang_id = kh.id
JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
JOIN san_pham sp          ON ct.san_pham_id = sp.id
JOIN danh_muc dm          ON sp.danh_muc_id = dm.id
ORDER BY dh.id, sp.id;

-- Bài 14: Liệt kê TẤT CẢ khách hàng kèm mã đơn 'hoan_thanh'.
--         *Quan trọng:* Điều kiện `dh.trang_thai = 'hoan_thanh'` PHẢI đặt trong ON,
--         nếu đặt ở WHERE sẽ biến LEFT JOIN thành INNER JOIN (mất Cường và Dung)!
SELECT kh.id, kh.ho_ten, dh.id AS ma_don_hoan_thanh, dh.trang_thai
FROM khach_hang kh
LEFT JOIN don_hang dh
       ON kh.id = dh.khach_hang_id
      AND dh.trang_thai = 'hoan_thanh'
ORDER BY kh.id, dh.id;

-- Bài 15: Liệt kê tất cả đơn hàng của khách hàng ở 'Hà Nội'.
SELECT dh.id AS ma_don, kh.ho_ten, dh.ngay_dat, dh.trang_thai
FROM don_hang dh
JOIN khach_hang kh ON dh.khach_hang_id = kh.id
WHERE kh.thanh_pho = 'Hà Nội'
ORDER BY dh.ngay_dat;


-- ============================================================================
-- PHẦN C: GROUP BY, HAVING & HÀM TỔNG HỢP (Bài 16 -> 20)
-- ============================================================================

-- Bài 16: Tính tổng doanh thu của các đơn có trạng thái 'hoan_thanh'.
SELECT COALESCE(SUM(ct.so_luong * ct.don_gia), 0) AS tong_doanh_thu_hoan_thanh
FROM don_hang dh
JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
WHERE dh.trang_thai = 'hoan_thanh';

-- Bài 17: Tính tổng số lượng đã bán và tổng doanh thu của TỪNG sản phẩm
--         (kể cả sản phẩm chưa bán được cái nào -> hiện 0 nhờ COALESCE).
SELECT
    sp.id,
    sp.ten_san_pham,
    COALESCE(SUM(ct.so_luong), 0) AS so_luong_ban,
    COALESCE(SUM(ct.so_luong * ct.don_gia), 0) AS doanh_thu
FROM san_pham sp
LEFT JOIN chi_tiet_don_hang ct ON sp.id = ct.san_pham_id
GROUP BY sp.id, sp.ten_san_pham
ORDER BY doanh_thu DESC, sp.id;

-- Bài 18: Thống kê theo từng danh_muc: số sản phẩm, giá MIN, giá MAX, tổng giá trị tồn kho.
SELECT
    dm.ten_danh_muc,
    COUNT(sp.id) AS so_san_pham,
    MIN(sp.gia) AS gia_re_nhat,
    MAX(sp.gia) AS gia_dat_nhat,
    COALESCE(SUM(sp.gia * sp.ton_kho), 0) AS tong_gia_tri_ton
FROM danh_muc dm
LEFT JOIN san_pham sp ON dm.id = sp.danh_muc_id
GROUP BY dm.id, dm.ten_danh_muc
ORDER BY tong_gia_tri_ton DESC;

-- Bài 19: Tìm những khách hàng đã đặt TỪ 2 ĐƠN HÀNG TRỞ LÊN (HAVING).
SELECT
    kh.id,
    kh.ho_ten,
    COUNT(dh.id) AS so_don_hang
FROM khach_hang kh
JOIN don_hang dh ON kh.id = dh.khach_hang_id
GROUP BY kh.id, kh.ho_ten
HAVING COUNT(dh.id) >= 2;

-- Bài 20: Thống kê theo từng thanh_pho: số khách hàng và tổng số đơn hàng (>= 1 đơn).
--         *Chú ý:* Dùng COUNT(DISTINCT kh.id) vì 1 khách nhiều đơn sẽ bị lặp dòng sau JOIN!
SELECT
    kh.thanh_pho,
    COUNT(DISTINCT kh.id) AS so_khach_hang,
    COUNT(dh.id) AS tong_so_don
FROM khach_hang kh
LEFT JOIN don_hang dh ON kh.id = dh.khach_hang_id
GROUP BY kh.thanh_pho
HAVING COUNT(dh.id) >= 1
ORDER BY tong_so_don DESC;


-- ============================================================================
-- PHẦN D: CASE WHEN, COALESCE, HÀM CHUỖI & NGÀY THÁNG (Bài 21 -> 24)
-- ============================================================================

-- Bài 21: Phân loại phân khúc giá sản phẩm bằng CASE WHEN.
SELECT
    ten_san_pham,
    gia,
    CASE
        WHEN gia >= 25000000 THEN 'Cao cấp'
        WHEN gia >= 10000000 THEN 'Trung cấp'
        ELSE 'Phổ thông'
    END AS phan_khuc
FROM san_pham
ORDER BY gia DESC;

-- Bài 22: Tổng chi tiêu (chỉ tính đơn 'hoan_thanh') của TẤT CẢ khách hàng.
--         Cả 2 phép nối đều phải là LEFT JOIN để không làm rơi khách chưa mua!
SELECT
    kh.id,
    kh.ho_ten,
    COALESCE(SUM(ct.so_luong * ct.don_gia), 0) AS tong_chi_tieu
FROM khach_hang kh
LEFT JOIN don_hang dh
       ON kh.id = dh.khach_hang_id
      AND dh.trang_thai = 'hoan_thanh'
LEFT JOIN chi_tiet_don_hang ct
       ON dh.id = ct.don_hang_id
GROUP BY kh.id, kh.ho_ten
ORDER BY tong_chi_tieu DESC, kh.id;

-- Bài 23: Pivot số đơn hàng theo từng trạng thái cho mỗi khách hàng.
SELECT
    kh.ho_ten,
    SUM(CASE WHEN dh.trang_thai = 'hoan_thanh' THEN 1 ELSE 0 END) AS don_hoan_thanh,
    SUM(CASE WHEN dh.trang_thai = 'dang_giao'  THEN 1 ELSE 0 END) AS don_dang_giao,
    SUM(CASE WHEN dh.trang_thai = 'cho_xu_ly'  THEN 1 ELSE 0 END) AS don_cho_xu_ly
FROM khach_hang kh
LEFT JOIN don_hang dh ON kh.id = dh.khach_hang_id
GROUP BY kh.id, kh.ho_ten
ORDER BY kh.id;

-- Bài 24: Lọc đơn hàng trong tháng 5/2026 (dùng khoảng >= AND < để giữ được Index!)
--         và định dạng ngày DD/MM/YYYY bằng DATE_FORMAT.
SELECT
    id AS ma_don,
    khach_hang_id,
    DATE_FORMAT(ngay_dat, '%d/%m/%Y') AS ngay_formatted,
    trang_thai
FROM don_hang
WHERE ngay_dat >= '2026-05-01'
  AND ngay_dat <  '2026-06-01'
ORDER BY ngay_dat;


-- ============================================================================
-- PHẦN E: INSERT, UPDATE, DELETE & TRANSACTION (Bài 25 -> 27)
-- *Lưu ý:* Cả 3 bài đều bọc trong START TRANSACTION ... ROLLBACK để bạn xem được
-- kết quả thay đổi mà KHÔNG làm xáo trộn dữ liệu mẫu gốc!
-- ============================================================================

-- Bài 25: Thêm 'iPad Air M2' rồi tăng ton_kho của chính nó thêm 5 cái.
START TRANSACTION;
INSERT INTO san_pham (ten_san_pham, gia, ton_kho, danh_muc_id)
VALUES ('iPad Air M2', 16500000, 12, 1);

SET @new_sp_id = LAST_INSERT_ID();

UPDATE san_pham
SET ton_kho = ton_kho + 5
WHERE id = @new_sp_id;

SELECT id, ten_san_pham, gia, ton_kho FROM san_pham WHERE id = @new_sp_id;
ROLLBACK;

-- Bài 26: Giảm giá 10% cho sản phẩm thuộc 'Phụ kiện' có ton_kho >= 25.
START TRANSACTION;
UPDATE san_pham sp
JOIN danh_muc dm ON sp.danh_muc_id = dm.id
SET sp.gia = ROUND(sp.gia * 0.9, 2)
WHERE dm.ten_danh_muc = 'Phụ kiện'
  AND sp.ton_kho >= 25;

SELECT sp.id, sp.ten_san_pham, sp.gia AS gia_sau_giam, sp.ton_kho
FROM san_pham sp
JOIN danh_muc dm ON sp.danh_muc_id = dm.id
WHERE dm.ten_danh_muc = 'Phụ kiện';
ROLLBACK;

-- Bài 27: Tạo đơn hàng mới cho Phạm Minh Dung (id = 4) gồm 1 iPhone 15 (id = 1)
--         và trừ tồn kho an toàn trong cùng 1 Transaction.
START TRANSACTION;
INSERT INTO don_hang (khach_hang_id, trang_thai)
VALUES (4, 'cho_xu_ly');

SET @new_dh_id = LAST_INSERT_ID();

INSERT INTO chi_tiet_don_hang (don_hang_id, san_pham_id, so_luong, don_gia)
SELECT @new_dh_id, id, 1, gia
FROM san_pham
WHERE id = 1;

UPDATE san_pham
SET ton_kho = ton_kho - 1
WHERE id = 1 AND ton_kho >= 1;

SELECT dh.id AS ma_don, dh.khach_hang_id, ct.san_pham_id, ct.so_luong, ct.don_gia, sp.ton_kho AS ton_kho_con_lai
FROM don_hang dh
JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
JOIN san_pham sp ON ct.san_pham_id = sp.id
WHERE dh.id = @new_dh_id;
ROLLBACK;


-- ============================================================================
-- PHẦN F: THỬ THÁCH NÂNG CAO — SUBQUERY, EXISTS, CTE & WINDOW (Bài 28 -> 30)
-- ============================================================================

-- Bài 28: Tìm sản phẩm có giá CAO HƠN giá trung bình của CHÍNH DANH MỤC của nó.
SELECT
    sp.ten_san_pham,
    dm.ten_danh_muc,
    sp.gia,
    ROUND((SELECT AVG(sp2.gia) FROM san_pham sp2 WHERE sp2.danh_muc_id = sp.danh_muc_id), 0) AS gia_tb_danh_muc
FROM san_pham sp
JOIN danh_muc dm ON sp.danh_muc_id = dm.id
WHERE sp.gia > (
    SELECT AVG(sp2.gia)
    FROM san_pham sp2
    WHERE sp2.danh_muc_id = sp.danh_muc_id
)
ORDER BY sp.gia DESC;

-- Bài 29: Dùng EXISTS tìm khách hàng từng mua ít nhất 1 sản phẩm giá > 20.000.000.
SELECT kh.id, kh.ho_ten, kh.thanh_pho
FROM khach_hang kh
WHERE EXISTS (
    SELECT 1
    FROM don_hang dh
    JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
    WHERE dh.khach_hang_id = kh.id
      AND ct.don_gia > 20000000
);

-- Bài 30: Dùng CTE + ROW_NUMBER() tìm sản phẩm ĐẮT NHẤT trong mỗi danh mục.
WITH xep_hang AS (
    SELECT
        dm.ten_danh_muc,
        sp.ten_san_pham,
        sp.gia,
        ROW_NUMBER() OVER (
            PARTITION BY sp.danh_muc_id
            ORDER BY sp.gia DESC
        ) AS rn
    FROM san_pham sp
    JOIN danh_muc dm ON sp.danh_muc_id = dm.id
)
SELECT ten_danh_muc, ten_san_pham, gia
FROM xep_hang
WHERE rn = 1
ORDER BY gia DESC;


-- ============================================================================
-- PHẦN G: BỔ SUNG TỪ TÀI LIỆU BUỔI 5 — UNION, RANK, DENSE_RANK & LŨY KẾ (Bài 31 -> 35)
-- ============================================================================

-- Bài 31a: UNION (loại các dòng trùng lặp — iPhone 15 & Samsung S24 chỉ hiện 1 lần)
SELECT id, ten_san_pham FROM san_pham WHERE gia > 15000000
UNION
SELECT id, ten_san_pham FROM san_pham WHERE ton_kho >= 15
ORDER BY id;

-- Bài 31b: UNION ALL (giữ TẤT CẢ dòng kể cả trùng — nhanh hơn UNION vì không phải lọc trùng)
SELECT id, ten_san_pham FROM san_pham WHERE gia > 15000000
UNION ALL
SELECT id, ten_san_pham FROM san_pham WHERE ton_kho >= 15
ORDER BY id;

-- Bài 32: Mô phỏng FULL OUTER JOIN trong MariaDB trên tập A = {1,2,3}, B = {2,3,4}
--         (Slide 4 Buổi 5: ra đủ 4 cặp (1,NULL), (2,2), (3,3), (NULL,4))
WITH A AS (SELECT 1 AS v UNION ALL SELECT 2 UNION ALL SELECT 3),
     B AS (SELECT 2 AS v UNION ALL SELECT 3 UNION ALL SELECT 4)
SELECT A.v AS a_val, B.v AS b_val
FROM A
LEFT JOIN B ON A.v = B.v
UNION
SELECT A.v AS a_val, B.v AS b_val
FROM A
RIGHT JOIN B ON A.v = B.v
ORDER BY a_val, b_val;

-- Bài 33: So sánh ROW_NUMBER() vs RANK() vs DENSE_RANK() khi có dòng đồng hạng
--         (Slide 19-20 Buổi 5 — xếp theo danh_muc_id DESC để thấy rõ 3 kết quả khác nhau:
--          row_num: 1,2,3,4,5,6 | rnk: 1,1,3,3,5,5 (bỏ hạng) | dense_rnk: 1,1,2,2,3,3 (liên tiếp))
SELECT
    ten_san_pham,
    danh_muc_id,
    ROW_NUMBER() OVER (ORDER BY danh_muc_id DESC, id) AS row_num,
    RANK()       OVER (ORDER BY danh_muc_id DESC)     AS rnk,
    DENSE_RANK() OVER (ORDER BY danh_muc_id DESC)     AS dense_rnk
FROM san_pham
ORDER BY danh_muc_id DESC, id;

-- Bài 34: Doanh thu lũy kế bằng SUM() OVER với ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
--         (Slide 21 Buổi 5)
WITH tong_don AS (
    SELECT
        dh.id AS ma_don,
        dh.ngay_dat,
        SUM(ct.so_luong * ct.don_gia) AS tong_tien
    FROM don_hang dh
    JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
    GROUP BY dh.id, dh.ngay_dat
)
SELECT
    ma_don,
    ngay_dat,
    tong_tien,
    SUM(tong_tien) OVER (
        ORDER BY ngay_dat, ma_don
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS tong_luy_ke
FROM tong_don
ORDER BY ngay_dat, ma_don;

-- Bài 35: Gộp dòng thời gian (timeline) từ 2 bảng khác nhau bằng UNION ALL
SELECT
    ngay_dang_ky AS ngay,
    'DANG_KY' AS loai_su_kien,
    CONCAT('Khách mới: ', ho_ten) AS mo_ta
FROM khach_hang
UNION ALL
SELECT
    DATE(ngay_dat) AS ngay,
    'DON_HANG' AS loai_su_kien,
    CONCAT('Đơn #', id, ' (', trang_thai, ')') AS mo_ta
FROM don_hang
ORDER BY ngay ASC, loai_su_kien;

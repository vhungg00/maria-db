-- ============================================================================
-- BỘ 35 BÀI TẬP THỰC HÀNH MARIADB CÓ LỜI GIẢI + NOTE HỌC CHI TIẾT
-- Chạy thử cả file:  ./run-sql.sh practice/01_bai_tap_co_ban.sql
-- Reset dữ liệu mẫu: docker compose down -v && docker compose up -d
--
-- BÍ KÍP ĐỌC SQL NHANH (SO SÁNH VỚI JS/TS):
--   SQL viết: SELECT -> FROM/JOIN -> WHERE -> GROUP BY -> HAVING -> ORDER BY -> LIMIT
--   SQL chạy: 1. FROM / JOIN  (lấy bảng & khai báo tên viết tắt vd: san_pham sp)
--             2. WHERE        (giống .filter() — lọc từng dòng TRƯỚC khi gom nhóm)
--             3. GROUP BY     (gom các dòng chung khóa thành 1 nhóm)
--             4. HAVING       (lọc trên NHÓM sau khi gom, vd: HAVING COUNT(...) >= 2)
--             5. SELECT       (giống .map() — chọn cột & đặt tên cột bằng AS)
--             6. ORDER BY     (giống .sort() — sắp xếp kết quả)
--             7. LIMIT        (giống .slice(0, n) — giới hạn số dòng trả về)
--
--   * Alias BẢNG (FROM san_pham sp): dùng được ở MỌI CHỖ vì FROM chạy đầu tiên.
--   * Alias CỘT  (SELECT ... AS tong): dùng được ở ORDER BY, KHÔNG dùng được ở WHERE!
-- ============================================================================

-- ============================================================================
-- 5 CÂU MẪU KHỞI ĐỘNG
-- ============================================================================

-- 1. Xem tất cả sản phẩm, sắp xếp giá từ cao đến thấp
-- [NOTE]: `*` = lấy tất cả cột (học thì dùng cho nhanh, đi làm nên liệt kê rõ tên cột).
--         `DESC` = giảm dần (descending), `ASC` = tăng dần (mặc định nếu không ghi).
SELECT * FROM san_pham ORDER BY gia DESC;

-- 2. Tìm các sản phẩm có giá trên 10 triệu
-- [NOTE]: `WHERE` chạy trước `SELECT`, lọc từng dòng thỏa điều kiện (giống `.filter()`).
SELECT ten_san_pham, gia, ton_kho
FROM san_pham
WHERE gia > 10000000;

-- 3. JOIN: Hiển thị tên sản phẩm kèm tên danh mục
-- [NOTE]: `san_pham sp` và `danh_muc dm` là đặt tên viết tắt (Table Alias, bỏ chữ AS được).
--         `sp.ten_san_pham` = lấy cột `ten_san_pham` của bảng `sp` (y hệt `object.prop` trong JS).
--         Dùng được `sp.` ở dòng 1 dù khai báo ở dòng 2 vì SQL chạy `FROM/JOIN` TRƯỚC `SELECT`!
--         `JOIN` viết ngắn chính là `INNER JOIN` (chỉ giữ các dòng khớp điều kiện `ON`).
SELECT sp.ten_san_pham, sp.gia, dm.ten_danh_muc
FROM san_pham sp
JOIN danh_muc dm ON sp.danh_muc_id = dm.id;

-- 4. GROUP BY: Đếm số lượng sản phẩm và giá trung bình theo từng danh mục
-- [NOTE]: `LEFT JOIN` giữ mọi danh mục (kể cả danh mục chưa có sản phẩm).
--         `COUNT(sp.id)` chỉ đếm các dòng có `sp.id` khác NULL (tránh bẫy `COUNT(*)` đếm cả NULL!).
--         `AS` đặt tên cột hiển thị ở kết quả. `ROUND(x, 0)` làm tròn 0 chữ số thập phân.
--         Quy tắc GROUP BY: mọi cột không nằm trong hàm tổng hợp (COUNT/SUM/AVG) ở SELECT
--         đều phải liệt kê trong GROUP BY.
SELECT
    dm.ten_danh_muc,
    COUNT(sp.id) AS so_san_pham,
    ROUND(AVG(sp.gia), 0) AS gia_trung_binh
FROM danh_muc dm
LEFT JOIN san_pham sp ON dm.id = sp.danh_muc_id
GROUP BY dm.id, dm.ten_danh_muc;

-- 5. Tính tổng tiền của mỗi đơn hàng kèm tên khách hàng
-- [NOTE]: Có thể `JOIN` liên tiếp nhiều bảng.
--         `SUM(ct.so_luong * ct.don_gia)` tính `so_luong * don_gia` của từng dòng chi tiết rồi cộng gộp theo từng `dh.id`.
--         `ORDER BY tong_tien DESC` dùng được alias cột `tong_tien` vì `ORDER BY` chạy SAU `SELECT`.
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

-- Bài 6: Lấy tên, giá, tồn kho của sản phẩm giá từ 5.000.000 đến 25.000.000
-- [NOTE]: `BETWEEN a AND b` tương đương `gia >= a AND gia <= b` (lấy luôn cả 2 đầu mút!).
SELECT ten_san_pham, gia, ton_kho
FROM san_pham
WHERE gia BETWEEN 5000000 AND 25000000
ORDER BY gia ASC;

-- Bài 7: Lấy TOP 3 sản phẩm đắt nhất
-- [NOTE]: `LIMIT 3` cắt đúng 3 dòng đầu sau khi đã sắp xếp.
--         Phân trang: `LIMIT 10 OFFSET 20` (bỏ 20 dòng đầu, lấy 10 dòng tiếp).
SELECT id, ten_san_pham, gia
FROM san_pham
ORDER BY gia DESC
LIMIT 3;

-- Bài 8: Tìm sản phẩm có tên chứa chữ 'Pro' hoặc 'Air'
-- [NOTE]: Trong `LIKE`, ký tự `%` đại diện cho 0 hoặc nhiều ký tự bất kỳ; `_` đại diện đúng 1 ký tự.
--         Lưu ý tối ưu (Buổi 7): `LIKE '%Pro%'` (có `%` ở đầu) KHÔNG dùng được B-Tree Index!
--         Còn `LIKE 'iPhone%'` (chỉ có `%` ở cuối) thì dùng được Index.
SELECT id, ten_san_pham, gia
FROM san_pham
WHERE ten_san_pham LIKE '%Pro%'
   OR ten_san_pham LIKE '%Air%';

-- Bài 9: Khách hàng ở 'Hà Nội' hoặc 'Đà Nẵng', mới đăng ký nhất lên trước
-- [NOTE]: `IN ('A', 'B')` gọn hơn viết `thanh_pho = 'A' OR thanh_pho = 'B'`.
--         Chuỗi trong SQL chuẩn luôn dùng dấu nháy đơn `'...'` (không dùng nháy kép).
SELECT id, ho_ten, thanh_pho, ngay_dang_ky
FROM khach_hang
WHERE thanh_pho IN ('Hà Nội', 'Đà Nẵng')
ORDER BY ngay_dang_ky DESC;

-- Bài 10: Liệt kê các thành phố KHÔNG TRÙNG NHAU
-- [NOTE]: `DISTINCT` loại các dòng có giá trị trùng nhau (giống `new Set(...)` trong JS).
SELECT DISTINCT thanh_pho
FROM khach_hang
ORDER BY thanh_pho;


-- ============================================================================
-- PHẦN B: INNER JOIN, LEFT JOIN, RIGHT JOIN & BẪY WHERE/ON (Bài 11 -> 15)
-- ============================================================================

-- Bài 11: Tìm khách hàng CHƯA TỪNG đặt đơn hàng nào (Anti-Join)
-- [NOTE]: Pattern kinh điển! `LEFT JOIN` giữ toàn bộ `khach_hang`; ai không có đơn thì `dh.id` là `NULL`.
--         BẮT BUỘC viết `IS NULL`, KHÔNG viết `= NULL` (mọi phép `= NULL` trong SQL đều sai!).
SELECT kh.id, kh.ho_ten, kh.thanh_pho
FROM khach_hang kh
LEFT JOIN don_hang dh ON kh.id = dh.khach_hang_id
WHERE dh.id IS NULL;

-- Bài 12: Tìm sản phẩm CHƯA TỪNG được mua trong bất kỳ đơn hàng nào
-- [NOTE]: Tương tự Bài 11 — đảo bảng gốc sang `san_pham` rồi `LEFT JOIN` với `chi_tiet_don_hang`.
SELECT sp.id, sp.ten_san_pham, sp.gia
FROM san_pham sp
LEFT JOIN chi_tiet_don_hang ct ON sp.id = ct.san_pham_id
WHERE ct.don_hang_id IS NULL;

-- Bài 13: Liệt kê chi tiết tất cả các món đã bán (nối đủ 5 bảng)
-- [NOTE]: Đi theo chuỗi khóa ngoại: don_hang -> khach_hang, don_hang -> chi_tiet_don_hang -> san_pham -> danh_muc.
--         `ORDER BY dh.id, sp.id`: sắp theo `dh.id` trước; cùng `dh.id` thì sắp tiếp theo `sp.id`.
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

-- Bài 14: Liệt kê TẤT CẢ khách hàng kèm mã đơn 'hoan_thanh'
-- [NOTE - BẪY KINH ĐIỂN]:
--   Nếu đặt `WHERE dh.trang_thai = 'hoan_thanh'`, những khách có `dh.trang_thai` là NULL
--   sẽ bị `WHERE` loại sạch -> biến `LEFT JOIN` thành `INNER JOIN`!
--   Đưa điều kiện lọc bảng phải lên mệnh đề `ON` (`AND dh.trang_thai = 'hoan_thanh'`)
--   thì bảng trái `khach_hang` vẫn được giữ đủ 100%.
SELECT kh.id, kh.ho_ten, dh.id AS ma_don_hoan_thanh, dh.trang_thai
FROM khach_hang kh
LEFT JOIN don_hang dh
       ON kh.id = dh.khach_hang_id
      AND dh.trang_thai = 'hoan_thanh'
ORDER BY kh.id, dh.id;

-- Bài 15: Liệt kê tất cả đơn hàng của khách hàng ở 'Hà Nội'
-- [NOTE]: Ở đây ta chỉ muốn lấy đơn của khách Hà Nội (không cần giữ khách chưa mua) -> dùng `JOIN` + `WHERE`.
SELECT dh.id AS ma_don, kh.ho_ten, dh.ngay_dat, dh.trang_thai
FROM don_hang dh
JOIN khach_hang kh ON dh.khach_hang_id = kh.id
WHERE kh.thanh_pho = 'Hà Nội'
ORDER BY dh.ngay_dat;


-- ============================================================================
-- PHẦN C: GROUP BY, HAVING & HÀM TỔNG HỢP (Bài 16 -> 20)
-- ============================================================================

-- Bài 16: Tính tổng doanh thu các đơn 'hoan_thanh'
-- [NOTE]: Khi dùng `SUM()` mà không có `GROUP BY`, SQL gộp TOÀN BỘ kết quả thành 1 dòng duy nhất.
--         `COALESCE(a, 0)` giống toán tử `a ?? 0` trong JS: nếu không có đơn nào (`SUM` trả `NULL`) thì hiện `0`.
SELECT COALESCE(SUM(ct.so_luong * ct.don_gia), 0) AS tong_doanh_thu_hoan_thanh
FROM don_hang dh
JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
WHERE dh.trang_thai = 'hoan_thanh';

-- Bài 17: Tổng số lượng đã bán & doanh thu của TỪNG sản phẩm (kể cả chưa bán được)
-- [NOTE]: `LEFT JOIN` giữ sản phẩm chưa ai mua (ThinkPad X1 Carbon); `COALESCE(..., 0)` đổi `NULL` thành `0`.
SELECT
    sp.id,
    sp.ten_san_pham,
    COALESCE(SUM(ct.so_luong), 0) AS so_luong_ban,
    COALESCE(SUM(ct.so_luong * ct.don_gia), 0) AS doanh_thu
FROM san_pham sp
LEFT JOIN chi_tiet_don_hang ct ON sp.id = ct.san_pham_id
GROUP BY sp.id, sp.ten_san_pham
ORDER BY doanh_thu DESC, sp.id;

-- Bài 18: Thống kê theo từng danh mục (COUNT, MIN, MAX, SUM)
-- [NOTE]: Các hàm tổng hợp (COUNT, SUM, AVG, MIN, MAX) đều tự động bỏ qua giá trị NULL.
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

-- Bài 19: Khách hàng đặt TỪ 2 ĐƠN HÀNG TRỞ LÊN
-- [NOTE]: `WHERE` lọc từng dòng đơn lẻ nên KHÔNG viết được `WHERE COUNT(dh.id) >= 2`.
--         Muốn lọc theo kết quả của hàm tổng hợp (COUNT/SUM/AVG) -> bắt buộc dùng `HAVING` sau `GROUP BY`!
SELECT
    kh.id,
    kh.ho_ten,
    COUNT(dh.id) AS so_don_hang
FROM khach_hang kh
JOIN don_hang dh ON kh.id = dh.khach_hang_id
GROUP BY kh.id, kh.ho_ten
HAVING COUNT(dh.id) >= 2;

-- Bài 20: Thống kê theo từng thành phố: số khách hàng và tổng số đơn (>= 1 đơn)
-- [NOTE - BẪY COUNT]: Nhóm Hà Nội sau LEFT JOIN có 3 dòng: (An, đơn 1), (An, đơn 3), (Dung, NULL).
--   - `COUNT(*)`              -> ra 3 (SAI! đếm cả dòng lặp & NULL)
--   - `COUNT(DISTINCT kh.id)` -> ra 2 (ĐÚNG số khách: An & Dung)
--   - `COUNT(dh.id)`          -> ra 2 (ĐÚNG số đơn: đơn 1 & đơn 3, tự bỏ NULL)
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

-- Bài 21: Phân loại phân khúc giá bằng CASE WHEN
-- [NOTE]: `CASE WHEN ... THEN ... ELSE ... END` y hệt `if / else if / else` trong JS.
--         Chạy từ trên xuống, khớp nhánh `WHEN` đầu tiên là dừng ngay (nên xếp ngưỡng lớn trước!).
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

-- Bài 22: Tổng chi tiêu (chỉ đơn 'hoan_thanh') của TẤT CẢ khách hàng
-- [NOTE]: Đã `LEFT JOIN` ở bảng thứ 2 (`don_hang`) thì bảng thứ 3 (`chi_tiet_don_hang`)
--         CŨNG PHẢI `LEFT JOIN` (nếu đổi thành `INNER JOIN` sẽ làm rơi hết các dòng NULL từ bước trước!).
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

-- Bài 23: Pivot số đơn hàng theo từng trạng thái thành nhiều cột (Conditional Aggregation)
-- [NOTE]: Mẹo siêu hay cho Dashboard: mỗi dòng thỏa điều kiện cộng 1, không thỏa cộng 0 ->
--         quét bảng 1 lần duy nhất ra đủ số liệu của 3 trạng thái!
SELECT
    kh.ho_ten,
    SUM(CASE WHEN dh.trang_thai = 'hoan_thanh' THEN 1 ELSE 0 END) AS don_hoan_thanh,
    SUM(CASE WHEN dh.trang_thai = 'dang_giao'  THEN 1 ELSE 0 END) AS don_dang_giao,
    SUM(CASE WHEN dh.trang_thai = 'cho_xu_ly'  THEN 1 ELSE 0 END) AS don_cho_xu_ly
FROM khach_hang kh
LEFT JOIN don_hang dh ON kh.id = dh.khach_hang_id
GROUP BY kh.id, kh.ho_ten
ORDER BY kh.id;

-- Bài 24: Lọc đơn hàng trong tháng 5/2026 & format ngày DD/MM/YYYY
-- [NOTE - TỐI ƯU BUỔI 7]: Không viết `WHERE YEAR(ngay_dat) = 2026 AND MONTH(ngay_dat) = 5`
--         vì bọc hàm lên cột `ngay_dat` sẽ làm mất Index!
--         Luôn dùng khoảng `>= '2026-05-01' AND < '2026-06-01'` (vừa dùng được Index, vừa chính xác tới từng giây).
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
-- [NOTE]: `START TRANSACTION; ... ROLLBACK;` giúp chạy thử các lệnh ghi/sửa/xóa an toàn
--         rồi hoàn tác lại sạch sẽ như chưa có gì xảy ra. Muốn lưu thật thì đổi `ROLLBACK` thành `COMMIT`.
-- ============================================================================

-- Bài 25: Thêm 'iPad Air M2' rồi tăng tồn kho của chính nó thêm 5
-- [NOTE]: `LAST_INSERT_ID()` lấy lại ID `AUTO_INCREMENT` vừa được sinh ra trong phiên hiện tại.
--         `SET @ten_bien = ...` tạo biến tạm trong phiên SQL (có dấu `@` ở trước).
START TRANSACTION;
INSERT INTO san_pham (ten_san_pham, gia, ton_kho, danh_muc_id)
VALUES ('iPad Air M2', 16500000, 12, 1);

SET @new_sp_id = LAST_INSERT_ID();

UPDATE san_pham
SET ton_kho = ton_kho + 5
WHERE id = @new_sp_id;

SELECT id, ten_san_pham, gia, ton_kho FROM san_pham WHERE id = @new_sp_id;
ROLLBACK;

-- Bài 26: Giảm giá 10% cho sản phẩm thuộc 'Phụ kiện' có tồn kho >= 25
-- [NOTE]: MariaDB cho phép `JOIN` ngay trong câu `UPDATE` để lọc theo cột ở bảng khác (`dm.ten_danh_muc`).
--         *Quy tắc sống còn:* LUÔN viết `WHERE` cẩn thận trước khi chạy `UPDATE`/`DELETE`!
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

-- Bài 27: Tạo đơn hàng mới + lưu chi tiết + trừ tồn kho trong 1 Transaction (ACID)
-- [NOTE]: 3 thao tác phải cùng thành công hoặc cùng hủy (Atomicity).
--         `INSERT INTO ... SELECT ...`: lấy thẳng giá hiện tại của sản phẩm làm snapshot `don_gia`.
--         `WHERE id = 1 AND ton_kho >= 1`: kỹ thuật Atomic Update chống tồn kho bị âm khi nhiều người mua cùng lúc!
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

-- Bài 28: Sản phẩm có giá cao hơn giá trung bình của CHÍNH DANH MỤC của nó
-- [NOTE]: Đây là Correlated Subquery (truy vấn con tương quan): bên trong subquery dùng `sp.danh_muc_id`
--         của dòng đang xét ở bảng ngoài `san_pham sp` (nên đặt alias bảng trong là `sp2` để phân biệt).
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

-- Bài 29: Dùng EXISTS tìm khách từng mua sản phẩm giá > 20 triệu
-- [NOTE]: `EXISTS` chỉ kiểm tra "có ít nhất 1 dòng khớp không?" (true/false), dừng ngay khi thấy dòng đầu tiên.
--         `SELECT 1` chỉ là quy ước cho gọn (nội dung bên trong SELECT không ảnh hưởng EXISTS).
--         Ưu điểm: mỗi khách hàng chỉ xuất hiện ĐÚNG 1 LẦN (không bị nhân dòng như JOIN).
SELECT kh.id, kh.ho_ten, kh.thanh_pho
FROM khach_hang kh
WHERE EXISTS (
    SELECT 1
    FROM don_hang dh
    JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
    WHERE dh.khach_hang_id = kh.id
      AND ct.don_gia > 20000000
);

-- Bài 30: Dùng CTE (`WITH`) + Window Function (`ROW_NUMBER`) tìm sản phẩm ĐẮT NHẤT mỗi danh mục
-- [NOTE]: `WITH xep_hang AS (...)` tạo 1 kết quả tạm có tên (giống `const xepHang = ...` trong JS).
--         `ROW_NUMBER() OVER (PARTITION BY danh_muc_id ORDER BY gia DESC)`:
--           - `PARTITION BY`: chia thành từng nhóm danh mục nhưng KHÔNG gộp dòng như GROUP BY.
--           - `ORDER BY`: sắp giá cao -> thấp rồi đánh số 1, 2... trong từng danh mục.
--         Vì Window Function không lọc trực tiếp trong `WHERE` được -> bọc bằng CTE rồi lọc `WHERE rn = 1` ở ngoài.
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

-- Bài 31a: UNION (gộp theo CHIỀU DỌC và LOẠI các dòng trùng lặp hoàn toàn)
-- [NOTE]: Điều kiện dùng UNION: 2 câu SELECT phải có CÙNG SỐ CỘT và kiểu dữ liệu tương thích.
--         `ORDER BY` đặt ở CUỐI cùng để sắp toàn bộ kết quả sau khi gộp.
SELECT id, ten_san_pham FROM san_pham WHERE gia > 15000000
UNION
SELECT id, ten_san_pham FROM san_pham WHERE ton_kho >= 15
ORDER BY id;

-- Bài 31b: UNION ALL (gộp theo chiều dọc và GIỮ TẤT CẢ kể cả dòng trùng)
-- [NOTE]: `UNION ALL` chạy nhanh hơn `UNION` vì DB không tốn bước sắp xếp/lọc trùng.
--         Đi làm: nếu chắc chắn không trùng (hoặc cần giữ trùng), LUÔN ưu tiên `UNION ALL`.
SELECT id, ten_san_pham FROM san_pham WHERE gia > 15000000
UNION ALL
SELECT id, ten_san_pham FROM san_pham WHERE ton_kho >= 15
ORDER BY id;

-- Bài 32: Mô phỏng FULL OUTER JOIN trong MariaDB trên tập A = {1,2,3}, B = {2,3,4}
-- [NOTE]: MariaDB không hỗ trợ từ khóa `FULL OUTER JOIN` trực tiếp.
--         Cách mô phỏng chuẩn: lấy `LEFT JOIN` gộp `UNION` (loại trùng phần giao ở giữa) với `RIGHT JOIN`.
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

-- Bài 33: Phân biệt ROW_NUMBER() vs RANK() vs DENSE_RANK() khi có đồng hạng
-- [NOTE]: Khi xếp theo `danh_muc_id DESC` (3, 3, 2, 2, 1, 1):
--   - `ROW_NUMBER()` -> 1, 2, 3, 4, 5, 6  (đánh số duy nhất, không bao giờ trùng)
--   - `RANK()`       -> 1, 1, 3, 3, 5, 5  (đồng hạng thì BỎ QUA hạng kế tiếp)
--   - `DENSE_RANK()` -> 1, 1, 2, 2, 3, 3  (đồng hạng nhưng hạng tiếp theo vẫn LIÊN TIẾP)
SELECT
    ten_san_pham,
    danh_muc_id,
    ROW_NUMBER() OVER (ORDER BY danh_muc_id DESC, id) AS row_num,
    RANK()       OVER (ORDER BY danh_muc_id DESC)     AS rnk,
    DENSE_RANK() OVER (ORDER BY danh_muc_id DESC)     AS dense_rnk
FROM san_pham
ORDER BY danh_muc_id DESC, id;

-- Bài 34: Doanh thu lũy kế bằng SUM() OVER (Running Total)
-- [NOTE]: Khung cửa sổ `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` nghĩa là:
--         "Cộng dồn từ dòng ĐẦU TIÊN (unbounded preceding) cho tới DÒNG HIỆN TẠI (current row)".
--         Mỗi dòng vẫn giữ nguyên `tong_tien` của riêng nó, đồng thời có thêm cột lũy kế!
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
-- [NOTE]: Tên cột của bảng kết quả luôn lấy theo câu `SELECT` ĐẦU TIÊN (`ngay`, `loai_su_kien`, `mo_ta`).
--         `DATE(ngay_dat)` cắt phần giờ phút giây để đồng kiểu `DATE` với cột `ngay_dang_ky`.
--         `CONCAT(...)` dùng để nối chuỗi trong MariaDB (giống template string `${...}` trong JS).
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

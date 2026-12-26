-- ============================================================================
-- BỘ 58 BÀI TẬP THỰC HÀNH MARIADB CÓ LỜI GIẢI + NOTE HỌC CHI TIẾT
-- (35 bài nền tảng/nâng cao + 17 bài chuẩn Gate 2 + 1 bài GROUP_CONCAT
--  + 5 bài thực hành 2 PHIÊN LÀM VIỆC Phiên A / Phiên B chuẩn Gate 2 Câu 7,8,9,10,60)
--
-- 100% BÀI TẬP CHẠY TRỰC TIẾP TRÊN 5 BẢNG THẬT CỦA DB `hoc_mariadb`:
--   1. danh_muc (id, ten_danh_muc)
--   2. san_pham (id, ten_san_pham, gia, ton_kho, danh_muc_id, ngay_tao)
--   3. khach_hang (id, ho_ten, email, thanh_pho, ngay_dang_ky)
--   4. don_hang (id, khach_hang_id, ngay_dat, trang_thai)
--   5. chi_tiet_don_hang (don_hang_id, san_pham_id, so_luong, don_gia)
--
-- Chạy thử cả file:  ./run-sql.sh practice/01_bai_tap_co_ban.sql
-- Reset dữ liệu mẫu: docker compose down -v && docker compose up -d
--
-- LƯU Ý KHI CHẠY TỪNG BÀI TRONG DBEAVER / PHPMYADMIN:
--   * Các bài SELECT / EXPLAIN / SHOW: chạy lẻ từng câu bình thường.
--   * Các bài có `START TRANSACTION; ... ROLLBACK;`: PHẢI bôi đen chạy CẢ KHỐI
--     từ `START TRANSACTION;` đến `ROLLBACK;` trong cùng 1 lần thực thi để không
--     làm thay đổi dữ liệu gốc của DB!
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

-- Bài 11: Tìm khách hàng CHƯA TỪNG đặt đơn hàng nào (Anti-Join) [Gate 2 - Câu 15]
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

-- Bài 14: Liệt kê TẤT CẢ khách hàng kèm mã đơn 'hoan_thanh' [Gate 2 - Câu 20 & 21]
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
-- [NOTE]: `LEFT JOIN` giữ sản phẩm chưa ai mua (ThinkPad X1 Carbon, iPhone 16, Samsung jflip);
--         `COALESCE(..., 0)` đổi `NULL` thành `0`.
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

-- Bài 19: Khách hàng đặt TỪ 2 ĐƠN HÀNG TRỞ LÊN [Gate 2 - Câu 13]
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
--         Khi chạy trong DBeaver / phpMyAdmin: nhớ bôi đen CẢ KHỐI `START TRANSACTION; ... ROLLBACK;`!
-- ============================================================================

-- Bài 25: Thêm 'iPad Air M2' rồi tăng tồn kho của chính nó thêm 5
-- [NOTE]: `LAST_INSERT_ID()` lấy lại ID `AUTO_INCREMENT` vừa được sinh ra trong phiên hiện tại.
--         Dùng thẳng `LAST_INSERT_ID()` (không cần `SET @new_sp_id`) để tránh lỗi khi chạy trên client tách câu.
START TRANSACTION;
INSERT INTO san_pham (ten_san_pham, gia, ton_kho, danh_muc_id)
VALUES ('iPad Air M2', 16500000, 12, 1);

UPDATE san_pham
SET ton_kho = ton_kho + 5
WHERE id = LAST_INSERT_ID();

SELECT id, ten_san_pham, gia, ton_kho
FROM san_pham
WHERE id = LAST_INSERT_ID();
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

INSERT INTO chi_tiet_don_hang (don_hang_id, san_pham_id, so_luong, don_gia)
SELECT LAST_INSERT_ID(), id, 1, gia
FROM san_pham
WHERE id = 1;

UPDATE san_pham
SET ton_kho = ton_kho - 1
WHERE id = 1 AND ton_kho >= 1;

SELECT dh.id AS ma_don, dh.khach_hang_id, ct.san_pham_id, ct.so_luong, ct.don_gia, sp.ton_kho AS ton_kho_con_lai
FROM don_hang dh
JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
JOIN san_pham sp ON ct.san_pham_id = sp.id
WHERE dh.id = LAST_INSERT_ID();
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

-- Bài 29b: Scalar Subquery (Subquery trả về ĐÚNG 1 giá trị) trong `WHERE` và `SELECT`
-- [NOTE]: Khác Bài 28 (Correlated Subquery chạy lặp lại cho từng dòng), ở đây `(SELECT AVG(gia) FROM san_pham)`
--         là Non-correlated Scalar Subquery: DB chỉ cần tính ĐÚNG 1 LẦN ra 1 con số (giá TB toàn shop),
--         rồi đem so sánh và tính mức chênh lệch cho từng sản phẩm!
SELECT
    ten_san_pham,
    gia,
    ROUND((SELECT AVG(gia) FROM san_pham), 0)       AS gia_tb_toan_shop,
    ROUND(gia - (SELECT AVG(gia) FROM san_pham), 0) AS chenh_lech_so_voi_tb
FROM san_pham
WHERE gia > (SELECT AVG(gia) FROM san_pham)
ORDER BY gia DESC;

-- Bài 29c: Derived Table (Subquery trong mệnh đề `FROM`) — tính giá trị đơn hàng TB, nhỏ nhất, lớn nhất
-- [NOTE]: SQL KHÔNG cho viết lồng hàm tổng hợp kiểu `AVG(SUM(ct.so_luong * ct.don_gia))`!
--         Giải pháp: dùng Subquery trong `FROM` để tính `tong_tien` của từng đơn hàng trước,
--         rồi câu `SELECT` bên ngoài mới tính `AVG / MIN / MAX` trên bảng tạm đó.
--         *Bắt buộc*: Mọi Subquery đặt trong `FROM` đều PHẢI có alias (ở đây là `AS thong_ke_don`)!
SELECT
    COUNT(*)                        AS tong_so_don,
    ROUND(AVG(tong_tien), 0)        AS gia_tri_don_trung_binh,
    MIN(tong_tien)                  AS don_nho_nhat,
    MAX(tong_tien)                  AS don_lon_nhat
FROM (
    SELECT
        don_hang_id,
        SUM(so_luong * don_gia) AS tong_tien
    FROM chi_tiet_don_hang
    GROUP BY don_hang_id
) AS thong_ke_don;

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

-- Bài 31a [Gate 2 - Câu 5]: UNION (gộp theo CHIỀU DỌC và LOẠI các dòng trùng lặp hoàn toàn)
-- [NOTE]: Điều kiện dùng UNION: 2 câu SELECT phải có CÙNG SỐ CỘT và kiểu dữ liệu tương thích.
--         `ORDER BY` đặt ở CUỐI cùng để sắp toàn bộ kết quả sau khi gộp.
SELECT id, ten_san_pham FROM san_pham WHERE gia > 15000000
UNION
SELECT id, ten_san_pham FROM san_pham WHERE ton_kho >= 20
ORDER BY id;

-- Bài 31b [Gate 2 - Câu 5]: UNION ALL (gộp theo chiều dọc và GIỮ TẤT CẢ kể cả dòng trùng)
-- [NOTE]: `UNION ALL` chạy nhanh hơn `UNION` vì DB không tốn bước sắp xếp/lọc trùng.
--         Đi làm: nếu chắc chắn không trùng (hoặc cần giữ trùng), LUÔN ưu tiên `UNION ALL`.
SELECT id, ten_san_pham FROM san_pham WHERE gia > 15000000
UNION ALL
SELECT id, ten_san_pham FROM san_pham WHERE ton_kho >= 20
ORDER BY id;

-- Bài 32: Mô phỏng FULL OUTER JOIN trong MariaDB trực tiếp trên `san_pham` & `chi_tiet_don_hang`
-- [NOTE]: MariaDB không hỗ trợ từ khóa `FULL OUTER JOIN` trực tiếp.
--         Cách mô phỏng chuẩn: lấy `LEFT JOIN` gộp `UNION` (loại trùng phần giao ở giữa) với `RIGHT JOIN`.
--         Đối chiếu 2 tập thật từ DB `hoc_mariadb`:
--           - Tập trái `sp_cao_cap`: sản phẩm có `gia > 20.000.000`
--           - Tập phải `sp_da_ban`:  sản phẩm đã từng có trong `chi_tiet_don_hang`
--         Kết quả ra ĐỦ CẢ 3 NHÓM của FULL OUTER JOIN:
--           1) Chỉ ở trái (giá > 20tr nhưng chưa bán -> `tong_sl_ban` là NULL): ThinkPad, iPhone 16, Samsung jflip
--           2) Khớp cả 2 bên (giá > 20tr VÀ đã bán): MacBook Air M3
--           3) Chỉ ở phải (đã bán nhưng giá <= 20tr -> `sp_cao_cap` là NULL): iPhone 15, Galaxy S24, AirPods Pro, Chuột Logitech
WITH sp_cao_cap AS (
    SELECT id, ten_san_pham, gia
    FROM san_pham
    WHERE gia > 20000000
),
sp_da_ban AS (
    SELECT sp.id, sp.ten_san_pham, SUM(ct.so_luong) AS tong_sl_ban
    FROM chi_tiet_don_hang ct
    JOIN san_pham sp ON ct.san_pham_id = sp.id
    GROUP BY sp.id, sp.ten_san_pham
)
SELECT
    cc.id          AS id_cao_cap,
    cc.ten_san_pham AS sp_cao_cap,
    db.id          AS id_da_ban,
    db.ten_san_pham AS sp_da_ban,
    db.tong_sl_ban
FROM sp_cao_cap cc
LEFT JOIN sp_da_ban db ON cc.id = db.id
UNION
SELECT
    cc.id          AS id_cao_cap,
    cc.ten_san_pham AS sp_cao_cap,
    db.id          AS id_da_ban,
    db.ten_san_pham AS sp_da_ban,
    db.tong_sl_ban
FROM sp_cao_cap cc
RIGHT JOIN sp_da_ban db ON cc.id = db.id
ORDER BY COALESCE(id_cao_cap, id_da_ban);

-- Bài 33 [Gate 2 - Câu 26]: Phân biệt ROW_NUMBER() vs RANK() vs DENSE_RANK() khi có đồng hạng
-- [NOTE]: Khi xếp `san_pham` theo `ton_kho DESC` (30, 25, 25, 25, 20, 15, 8, 5):
--   - `ROW_NUMBER()` -> 1, 2, 3, 4, 5, 6, 7, 8 (đánh số duy nhất, không bao giờ trùng)
--   - `RANK()`       -> 1, 2, 2, 2, 5, 6, 7, 8 (3 sp đồng hạng 2 -> BỎ QUA hạng 3, 4, nhảy sang 5)
--   - `DENSE_RANK()` -> 1, 2, 2, 2, 3, 4, 5, 6 (3 sp đồng hạng 2 -> hạng tiếp theo vẫn LIÊN TIẾP là 3)
SELECT
    ten_san_pham,
    ton_kho,
    ROW_NUMBER() OVER (ORDER BY ton_kho DESC, id) AS row_num,
    RANK()       OVER (ORDER BY ton_kho DESC)     AS rnk,
    DENSE_RANK() OVER (ORDER BY ton_kho DESC)     AS dense_rnk
FROM san_pham
ORDER BY ton_kho DESC, id;

-- Bài 34 [Gate 2 - Câu 23]: Doanh thu lũy kế bằng SUM() OVER (Running Total)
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


-- ============================================================================
-- PHẦN H: 17 BÀI CHUẨN DẠNG ĐỀ KIỂM TRA GATE 2 — 100% TRÊN DB `hoc_mariadb`
-- (Phủ đủ toàn bộ 50 câu SQL/CSDL trong Đề Gate 2, KHÔNG dùng bảng giả,
--  KHÔNG tạo bảng tạm gây lỗi khi chạy lẻ trên phpMyAdmin / DBeaver!)
-- ============================================================================

-- Bài 36 [Gate 2 - Câu 2 & 31]: Bẫy so sánh `<>` với `NULL` & `CONCAT` dính `NULL`
-- [NOTE - BẪY CỰC HAY DÍNH]:
--   Khi `khach_hang LEFT JOIN don_hang`, Phạm Minh Dung chưa có đơn nên `dh.trang_thai` là `NULL`.
--   1) Trong SQL, mọi phép so sánh với NULL (`NULL <> 'hoan_thanh'`, `NULL = NULL`) đều ra NULL (UNKNOWN),
--      mà `WHERE` chỉ giữ các dòng ra TRUE -> dòng của Phạm Minh Dung bị loại sạch!
--      Muốn giữ cả khách chưa có đơn phải viết rõ: `OR dh.trang_thai IS NULL`.
--   2) `CONCAT('Phạm Minh Dung', ' - ', NULL)` trả về `NULL` (chỉ cần 1 tham số NULL là mất cả chuỗi!).
--      Luôn bọc `COALESCE(col, 'chưa có đơn')` trước khi nối chuỗi.
SELECT
    kh.ho_ten,
    dh.trang_thai,
    CONCAT(kh.ho_ten, ' - ', dh.trang_thai)                          AS concat_dinh_null,
    CONCAT(kh.ho_ten, ' - ', COALESCE(dh.trang_thai, 'chưa có đơn')) AS concat_an_toan
FROM khach_hang kh
LEFT JOIN don_hang dh ON kh.id = dh.khach_hang_id
WHERE dh.trang_thai <> 'hoan_thanh'
   OR dh.trang_thai IS NULL
ORDER BY kh.id, dh.id;

-- Bài 37 [Gate 2 - Câu 45]: `COUNT(*)`, `COUNT(col)` và `AVG(col)` khi có `NULL`
-- [NOTE]: Trên `san_pham LEFT JOIN chi_tiet_don_hang`, các sản phẩm chưa bán có `ct.don_gia` là `NULL`:
--   - `COUNT(*)`                     đếm TẤT CẢ các dòng (kể cả dòng có NULL) -> ra 9
--   - `COUNT(ct.don_gia)`            chỉ đếm các dòng có bán (tự động BỎ QUA NULL) -> ra 6
--   - `AVG(ct.don_gia)`              tính trung bình các dòng có bán (BỎ QUA NULL)
--   - `AVG(COALESCE(ct.don_gia, 0))` coi sản phẩm chưa bán có giá bán = 0
SELECT
    COUNT(*)                               AS tong_dong,
    COUNT(ct.don_gia)                      AS so_dong_da_ban,
    ROUND(AVG(ct.don_gia), 0)              AS avg_bo_qua_null,
    ROUND(AVG(COALESCE(ct.don_gia, 0)), 0) AS avg_coi_null_la_0
FROM san_pham sp
LEFT JOIN chi_tiet_don_hang ct ON sp.id = ct.san_pham_id;

-- Bài 38 [Gate 2 - Câu 56]: Bẫy `ORDER BY ... ASC LIMIT 1` xếp `NULL` lên đầu ở MariaDB
-- [NOTE]:
--   - MariaDB/MySQL coi NULL là nhỏ nhất nên `ORDER BY ct.don_gia ASC LIMIT 1` sẽ trả về sản phẩm chưa bán (NULL)!
--   - (PostgreSQL làm ngược lại: NULL đứng cuối khi ASC -> đừng bao giờ dựa vào thứ tự mặc định của NULL!)
--   - Cách đúng: lọc `WHERE ct.don_gia IS NOT NULL` trước khi `ORDER BY` -> ra đúng 'Chuột Logitech MX Master 3S'.
SELECT
    (SELECT sp.ten_san_pham
     FROM san_pham sp
     LEFT JOIN chi_tiet_don_hang ct ON sp.id = ct.san_pham_id
     ORDER BY ct.don_gia ASC, sp.id ASC
     LIMIT 1) AS bi_bay_ra_san_pham_null,
    (SELECT sp.ten_san_pham
     FROM san_pham sp
     LEFT JOIN chi_tiet_don_hang ct ON sp.id = ct.san_pham_id
     WHERE ct.don_gia IS NOT NULL
     ORDER BY ct.don_gia ASC, sp.id ASC
     LIMIT 1) AS dung_don_gia_thap_nhat;

-- Bài 39 [Gate 2 - Câu 28 & 40]: Bẫy `BETWEEN` trên cột `DATETIME` (`don_hang.ngay_dat`) & `DATE_ADD`/`DATEDIFF`
-- [NOTE]:
--   1) Khi so sánh cột `DATETIME` (`don_hang.ngay_dat`) với chuỗi `'2026-05-06'`, MariaDB ngầm hiểu là `'2026-05-06 00:00:00'`.
--      Đơn #4 đặt lúc `'2026-05-06 16:45:00'` -> dùng `BETWEEN '2026-05-01' AND '2026-05-06'` sẽ BỎ SÓT đơn #4 (chỉ ra 3)!
--      Chuẩn production: dùng khoảng nửa mở `>= '2026-05-01' AND < '2026-05-07'` -> ra đủ 4 đơn!
--   2) `DATE_ADD('2025-01-31', INTERVAL 1 MONTH)` lùi về cuối tháng 2 (`2025-02-28` năm thường, `2024-02-29` năm nhuận).
SELECT
    SUM(CASE WHEN ngay_dat BETWEEN '2026-05-01' AND '2026-05-06' THEN 1 ELSE 0 END) AS between_bi_sot_don_4,
    SUM(CASE WHEN ngay_dat >= '2026-05-01' AND ngay_dat < '2026-05-07' THEN 1 ELSE 0 END) AS nua_mo_du_4_don,
    DATE_ADD('2025-01-31', INTERVAL 1 MONTH) AS thang_2_2025,
    DATE_ADD('2024-01-31', INTERVAL 1 MONTH) AS thang_2_2024_nhuan,
    DATEDIFF('2025-03-01', '2025-02-01')     AS so_ngay_thang_2_2025
FROM don_hang;

-- Kết hợp `DATEDIFF` & `DATE_ADD` trên chính `khach_hang` + `don_hang`:
-- Tính khách đặt đơn sau bao nhiêu ngày kể từ lúc đăng ký, và hạn bảo hành (+1 tháng)
SELECT
    dh.id AS ma_don,
    kh.ho_ten,
    kh.ngay_dang_ky,
    DATE(dh.ngay_dat)                             AS ngay_dat_hang,
    DATEDIFF(dh.ngay_dat, kh.ngay_dang_ky)        AS so_ngay_tu_luc_dang_ky,
    DATE_ADD(DATE(dh.ngay_dat), INTERVAL 1 MONTH) AS han_bao_hanh_1_thang
FROM don_hang dh
JOIN khach_hang kh ON dh.khach_hang_id = kh.id
ORDER BY dh.id;

-- Bài 40 [Gate 2 - Câu 33]: Phân trang chuẩn `LIMIT` / `OFFSET` trực tiếp trên `san_pham`
-- [NOTE]:
--   Công thức: `OFFSET = (trang - 1) * co_trang`, `LIMIT = co_trang`.
--   Ví dụ mỗi trang 3 sản phẩm -> trang 2 lấy dòng 4..6: `LIMIT 3 OFFSET 3`.
--   Lưu ý thực tế: luôn kèm `ORDER BY` có cột duy nhất (`id`) để thứ tự giữa các trang không bị nhảy!
SELECT id, ten_san_pham, gia
FROM san_pham
ORDER BY id ASC
LIMIT 3 OFFSET 3;

-- Bài 41 [Gate 2 - Câu 24]: Bẫy `COUNT(*)` vs `COUNT(dh.id)` sau `LEFT JOIN`
-- [NOTE]: Phạm Minh Dung chưa có đơn nào:
--   - `COUNT(*)`    đếm cả dòng NULL sinh ra từ LEFT JOIN -> ra 1 (SAI!)
--   - `COUNT(dh.id)` chỉ đếm `dh.id` khác NULL            -> ra 0 (ĐÚNG!)
SELECT
    kh.id,
    kh.ho_ten,
    COUNT(*)     AS count_sao_bi_sai_voi_dung,
    COUNT(dh.id) AS count_dung_so_don
FROM khach_hang kh
LEFT JOIN don_hang dh ON kh.id = dh.khach_hang_id
GROUP BY kh.id, kh.ho_ten
ORDER BY kh.id;

-- Bài 42 [Gate 2 - Câu 18]: Bẫy `JOIN` nhân bản dòng vs `EXISTS`
-- [NOTE]: Nguyễn Văn An có 2 đơn hàng (#1 và #3) nên `JOIN` trả tên An 2 lần (4 dòng tổng).
--         Muốn mỗi khách từng đặt hàng chỉ xuất hiện ĐÚNG 1 lần -> dùng `EXISTS` (hoặc `DISTINCT`).
SELECT kh.id, kh.ho_ten AS ket_qua_join_bi_lap_an
FROM khach_hang kh
JOIN don_hang dh ON kh.id = dh.khach_hang_id
ORDER BY kh.id;

SELECT kh.id, kh.ho_ten AS ket_qua_exists_khong_lap
FROM khach_hang kh
WHERE EXISTS (
    SELECT 1 FROM don_hang dh WHERE dh.khach_hang_id = kh.id
)
ORDER BY kh.id;

-- Bài 43 [Gate 2 - Câu 19]: Bẫy `JOIN` quên `ON` biến thành `CROSS JOIN`
-- [NOTE]: Trong MariaDB, viết `JOIN` mà quên `ON` KHÔNG báo lỗi (khác PostgreSQL)
--         mà biến thành tích Descartes (4 khách x 4 đơn = 16 dòng)!
SELECT
    (SELECT COUNT(*) FROM khach_hang kh JOIN don_hang dh)                             AS thieu_on_cross_join,
    (SELECT COUNT(*) FROM khach_hang kh JOIN don_hang dh ON kh.id = dh.khach_hang_id) AS co_on_dung;

-- Bài 44 [Gate 2 - Câu 25]: Bẫy `NOT IN` dính `NULL` trả 0 dòng & cách sửa bằng `NOT EXISTS`
-- [NOTE - BẪY CHẾT NGƯỜI]:
--   Subquery lấy `ct.san_pham_id` từ `san_pham LEFT JOIN chi_tiet_don_hang` có chứa `NULL` (các sp chưa bán).
--   `sp.id NOT IN (1, 2, 3, 5, 6, NULL)` được SQL mở rộng thành `sp.id <> NULL AND ...`.
--   Vì `sp.id <> NULL` luôn ra UNKNOWN nên CẢ BIỂU THỨC không bao giờ TRUE -> trả RỖNG (0 dòng)!
--   Luôn sửa bằng cách lọc `WHERE ct.san_pham_id IS NOT NULL` bên trong subquery HOẶC dùng `NOT EXISTS` (an toàn tuyệt đối!).
SELECT
    (SELECT COUNT(*)
     FROM san_pham sp
     WHERE sp.id NOT IN (
         SELECT ct.san_pham_id
         FROM san_pham s2
         LEFT JOIN chi_tiet_don_hang ct ON s2.id = ct.san_pham_id
     )) AS not_in_dinh_null_ra_0,
    (SELECT GROUP_CONCAT(sp.ten_san_pham ORDER BY sp.id SEPARATOR ', ')
     FROM san_pham sp
     WHERE NOT EXISTS (
         SELECT 1 FROM chi_tiet_don_hang ct WHERE ct.san_pham_id = sp.id
     )) AS not_exists_ra_dung_sp_chua_ban;

-- Bài 45 [Gate 2 - Câu 16]: Dùng lại CTE 2 lần để lấy TẤT CẢ khách đồng hạng MAX
-- [NOTE]:
--   1) Một CTE khai báo trong `WITH` có thể được gọi lại NHIỀU LẦN trong cùng một câu lệnh.
--   2) Cả Nguyễn Văn An và Trần Thị Bình đều có 1 đơn `hoan_thanh` (đồng hạng cao nhất).
--      Nếu viết `ORDER BY so_don DESC LIMIT 1` sẽ bị BỎ SÓT 1 người!
--      So sánh `WHERE d.so_don = (SELECT MAX(so_don) FROM dem_don)` lấy đủ tất cả người đồng hạng cao nhất.
WITH dem_don AS (
    SELECT khach_hang_id, COUNT(*) AS so_don
    FROM don_hang
    WHERE trang_thai = 'hoan_thanh'
    GROUP BY khach_hang_id
)
SELECT kh.ho_ten, d.so_don
FROM dem_don d
JOIN khach_hang kh ON kh.id = d.khach_hang_id
WHERE d.so_don = (SELECT MAX(so_don) FROM dem_don)
ORDER BY kh.ho_ten;

-- Bài 46 [Gate 2 - Câu 14 & 23]: Window Function không đặt được ở `WHERE` & `SUM() OVER` có/không `ORDER BY`
-- [NOTE]:
--   1) Window Function được tính SAU `WHERE` -> viết `WHERE ROW_NUMBER() OVER (...) = 1` sẽ báo lỗi 4015!
--      Phải tính trong CTE rồi lọc `rn = 1` ở câu ngoài.
--   2) Trong mỗi đơn hàng:
--      - `SUM(...) OVER (PARTITION BY don_hang_id ORDER BY san_pham_id)`: cộng dồn lũy kế từng món trong đơn.
--      - `SUM(...) OVER (PARTITION BY don_hang_id)` (bỏ ORDER BY): trả tổng cả đơn cho mọi dòng!
WITH ct_phan_tich AS (
    SELECT
        ct.don_hang_id,
        sp.ten_san_pham,
        (ct.so_luong * ct.don_gia) AS thanh_tien,
        ROW_NUMBER() OVER (
            PARTITION BY ct.don_hang_id
            ORDER BY ct.so_luong * ct.don_gia DESC
        ) AS rn_trong_don,
        SUM(ct.so_luong * ct.don_gia) OVER (
            PARTITION BY ct.don_hang_id
            ORDER BY ct.san_pham_id
        ) AS luy_ke_trong_don,
        SUM(ct.so_luong * ct.don_gia) OVER (
            PARTITION BY ct.don_hang_id
        ) AS tong_ca_don
    FROM chi_tiet_don_hang ct
    JOIN san_pham sp ON ct.san_pham_id = sp.id
)
SELECT don_hang_id, ten_san_pham, thanh_tien, rn_trong_don, luy_ke_trong_don, tong_ca_don
FROM ct_phan_tich
ORDER BY don_hang_id, rn_trong_don;

-- Bài 47 [Gate 2 - Câu 22]: `WITH RECURSIVE` — sinh chuỗi ngày liên tục cho báo cáo `don_hang`
-- [NOTE]:
--   Cấu trúc CTE đệ quy luôn có 2 phần nối bằng `UNION ALL`:
--     - Phần neo (Anchor): ngày đặt đơn sớm nhất (`MIN(DATE(ngay_dat))`)
--     - Phần đệ quy: mỗi vòng cộng thêm 1 ngày (`DATE_ADD(ngay, INTERVAL 1 DAY)`) cho tới ngày cuối cùng.
--   `LEFT JOIN don_hang` để các ngày không có đơn (03/05, 04/05/2026) vẫn hiện rõ `so_don_trong_ngay = 0`!
WITH RECURSIVE lich_ngay AS (
    SELECT MIN(DATE(ngay_dat)) AS ngay, MAX(DATE(ngay_dat)) AS ngay_cuoi
    FROM don_hang
    UNION ALL
    SELECT DATE_ADD(ngay, INTERVAL 1 DAY), ngay_cuoi
    FROM lich_ngay
    WHERE ngay < ngay_cuoi
)
SELECT
    l.ngay,
    COUNT(dh.id) AS so_don_trong_ngay
FROM lich_ngay l
LEFT JOIN don_hang dh
       ON dh.ngay_dat >= l.ngay
      AND dh.ngay_dat <  DATE_ADD(l.ngay, INTERVAL 1 DAY)
GROUP BY l.ngay
ORDER BY l.ngay;

-- Bài 48 [Gate 2 - Câu 17 & 57]: Alias cột ở `WHERE` vs `ORDER BY` & Subquery tương quan trả `NULL`
-- [NOTE]:
--   1) `WHERE` chạy TRƯỚC `SELECT` -> viết `WHERE thanh_tien > 10000000` sẽ báo lỗi 1054 `Unknown column`!
--      Phải viết lại biểu thức gốc trong `WHERE`; còn `ORDER BY` chạy SAU `SELECT` nên dùng alias thoải mái.
--   2) Subquery tương quan dùng `SUM(...)` trên khách không có đơn `hoan_thanh` -> trả `NULL`, không phải `0` -> bọc `COALESCE`.
SELECT
    don_hang_id,
    san_pham_id,
    so_luong * don_gia AS thanh_tien
FROM chi_tiet_don_hang
WHERE so_luong * don_gia > 10000000
ORDER BY thanh_tien DESC;

SELECT
    kh.ho_ten,
    (SELECT SUM(ct.so_luong * ct.don_gia)
     FROM don_hang dh
     JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
     WHERE dh.khach_hang_id = kh.id AND dh.trang_thai = 'hoan_thanh') AS da_tra_goc_co_null,
    COALESCE((SELECT SUM(ct.so_luong * ct.don_gia)
     FROM don_hang dh
     JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
     WHERE dh.khach_hang_id = kh.id AND dh.trang_thai = 'hoan_thanh'), 0) AS da_tra_dung_coalesce
FROM khach_hang kh
ORDER BY kh.id;

-- Bài 49 [Gate 2 - Câu 27, 37 & 46]: `DECIMAL` vs `DOUBLE`, `UNIQUE` nhiều `NULL` & `INSERT IGNORE` trên bảng thật
-- [NOTE]:
--   1) Tiền tệ (`san_pham.gia`, `chi_tiet_don_hang.don_gia`) luôn dùng `DECIMAL(12, 2)` — không dùng `FLOAT`/`DOUBLE`
--      vì sai số nhị phân (`0.1 + 0.2 != 0.3`).
--   2) Ràng buộc `UNIQUE` trên `khach_hang.email` chỉ cấm các giá trị khác NULL trùng nhau;
--      nhiều dòng có `email = NULL` vẫn hợp lệ! Muốn bắt buộc có giá trị và không trùng -> thêm `NOT NULL`.
--   3) `INSERT` nhiều dòng là atomic: chỉ cần 1 dòng trùng `UNIQUE` (`'Điện thoại'`) là CẢ CÂU bị hủy (lỗi 1062).
--      Dùng `INSERT IGNORE` thì bỏ qua dòng trùng và vẫn chèn các dòng hợp lệ còn lại.
SELECT
    (0.1 + 0.2 = 0.3)                         AS decimal_chinh_xac,
    CAST(0.1 AS DOUBLE) + CAST(0.2 AS DOUBLE) AS double_bi_sai_so;

START TRANSACTION;
INSERT INTO khach_hang (ho_ten, email, thanh_pho)
VALUES ('Khách Test NULL 1', NULL, 'Huế'),
       ('Khách Test NULL 2', NULL, 'Cần Thơ');
SELECT id, ho_ten, email FROM khach_hang WHERE email IS NULL;

INSERT IGNORE INTO danh_muc (ten_danh_muc)
VALUES ('Đồng hồ'), ('Điện thoại'), ('Máy tính bảng');
SELECT * FROM danh_muc ORDER BY id;
ROLLBACK;

-- Bài 50 [Gate 2 - Câu 35, 36, 39, 41, 44, 51, 52, 53, 55]: Kiểm chứng Thiết kế CSDL trên chính `hoc_mariadb`
-- [NOTE - ÔN NHANH LÝ THUYẾT THIẾT KẾ CSDL GATE 2 TRÊN 5 BẢNG CỦA BẠN]:
--   * Snapshot giá (Câu 36): `chi_tiet_don_hang.don_gia` lưu giá TẠI LÚC BÁN, không vi phạm chuẩn hóa!
--   * Quan hệ 1-n (Câu 53): `san_pham.danh_muc_id NOT NULL` và `don_hang.khach_hang_id NOT NULL`.
--   * Quan hệ n-n (Câu 52): `don_hang` <-> `san_pham` tách qua bảng trung gian `chi_tiet_don_hang (don_hang_id, san_pham_id)`.
--   * Quan hệ 1-1 (Câu 51): thêm `UNIQUE` trên cột FK (ví dụ `ho_so_khach_hang.khach_hang_id UNIQUE`).
--   * 2NF (Câu 55): `chi_tiet_don_hang` PK 2 cột `(don_hang_id, san_pham_id)` KHÔNG chứa `ten_san_pham`.
--   * 3NF (Câu 39): `san_pham` chỉ giữ `danh_muc_id`, KHÔNG chứa `ten_danh_muc`.
--   * Strict mode (Câu 35): chèn chuỗi dài hơn `VARCHAR(n)` -> báo lỗi 1406, không tự cắt chuỗi.
--   * `MODIFY COLUMN` (Câu 41): `MODIFY COLUMN` thay toàn bộ định nghĩa cột -> nới `VARCHAR` phải ghi lại đủ `NOT NULL DEFAULT ...`,
--     nếu quên sẽ làm mất sạch `NOT NULL` và `DEFAULT`!
--   * `ON DELETE CASCADE` (Câu 44): `chi_tiet_don_hang` có `ON DELETE CASCADE` tới `don_hang` -> xóa đơn #4 tự xóa chi tiết đơn #4!
--     (Còn `san_pham` trỏ `danh_muc` KHÔNG có CASCADE -> xóa danh mục đang có sản phẩm sẽ bị chặn lỗi 1451).
SELECT
    ct.don_hang_id,
    sp.ten_san_pham,
    ct.don_gia AS gia_luc_mua_snapshot,
    sp.gia     AS gia_hien_tai,
    (sp.gia - ct.don_gia) AS chenh_lech
FROM chi_tiet_don_hang ct
JOIN san_pham sp ON ct.san_pham_id = sp.id
ORDER BY ct.don_hang_id, sp.id;

START TRANSACTION;
DELETE FROM don_hang WHERE id = 4;
SELECT COUNT(*) AS chi_tiet_don_4_sau_cascade_ra_0 FROM chi_tiet_don_hang WHERE don_hang_id = 4;
ROLLBACK;

-- Bài 51 [Gate 2 - Câu 6, 29, 32, 34, 42, 48, 50, 58]: Đọc `EXPLAIN`, Phá Index, Composite & Covering Index
-- [NOTE]:
--   1) Bảng `khach_hang` đã có sẵn index từ ràng buộc `UNIQUE (email)`. Hãy nhìn cột `type`, `key`, `Extra`:
--      - `email = 'an.nguyen@example.com'` -> `type = const`, `key = email` (dùng index cực nhanh)
--      - `email LIKE 'an.%'`               -> `type = range`, `key = email` (tiền tố cố định -> dùng được index)
--      - `email LIKE '%@example.com'`      -> `type = ALL`,   `key = NULL`  (ký tự `%` ở đầu PHÁ index!)
--      - `LOWER(email) = ...`              -> `type = ALL`,   `key = NULL`  (bọc hàm quanh cột PHÁ index!)
--      - `email = 12345`                   -> `type = ALL`,   `key = NULL`  (so chuỗi với số PHÁ index! Câu 32)
--      - `SELECT email FROM khach_hang`    -> `Extra: Using index`          (Covering Index: đủ cột trong index, khỏi đọc bảng! Câu 58)
--   2) Composite Index `PRIMARY (don_hang_id, san_pham_id)` trên `chi_tiet_don_hang` (Câu 42 & 50):
--      - Lọc theo cột đầu `don_hang_id = 1` -> dùng được `PRIMARY` (`type = ref`).
--      - Quy tắc tạo composite index cho `WHERE khach_hang_id = ? AND trang_thai = ? ORDER BY ngay_dat DESC`:
--        đặt cột lọc `=` đứng trước, cột `ORDER BY`/range đứng sau -> `(khach_hang_id, trang_thai, ngay_dat)`.
--   3) Slow Query Log (Câu 6): trên server thật bật `slow_query_log = ON` và `long_query_time = 1` để ghi lại câu chạy chậm.
EXPLAIN SELECT id, ho_ten FROM khach_hang WHERE email = 'an.nguyen@example.com';
EXPLAIN SELECT id, ho_ten FROM khach_hang WHERE email LIKE 'an.%';
EXPLAIN SELECT id, ho_ten FROM khach_hang WHERE email LIKE '%@example.com';
EXPLAIN SELECT id, ho_ten FROM khach_hang WHERE LOWER(email) = 'an.nguyen@example.com';
EXPLAIN SELECT id, ho_ten FROM khach_hang WHERE email = 12345;
EXPLAIN SELECT email FROM khach_hang;
EXPLAIN SELECT * FROM chi_tiet_don_hang WHERE don_hang_id = 1;
SHOW VARIABLES WHERE Variable_name IN ('slow_query_log', 'long_query_time', 'transaction_isolation', 'autocommit');

-- Bài 52 [Gate 2 - Câu 3, 7, 8, 9, 10, 54, 60]: Transaction, MVCC, Chống Lost Update & Deadlock trên `san_pham`
-- [NOTE - TỔNG KẾT TRANSACTION GATE 2]:
--   - Auto-commit (Câu 54): mặc định bật -> chạy `UPDATE` quên `WHERE` không bọc `START TRANSACTION` thì `ROLLBACK` vô tác dụng!
--   - DDL tự COMMIT (Câu 3): chạy `ALTER`/`CREATE`/`DROP`/`TRUNCATE` bên trong `START TRANSACTION`
--     sẽ TỰ ĐỘNG `COMMIT` toàn bộ DML trước đó -> `ROLLBACK` phía sau không gỡ được!
--   - Chỉ bọc `START TRANSACTION ... COMMIT` với `SELECT` thường (ở REPEATABLE READ hay READ COMMITTED)
--     KHÔNG chống được Lost Update vì `SELECT` thường dùng MVCC (đọc snapshot, không khóa dòng)!
--   - 3 cách chống Lost Update chuẩn (Câu 10):
--       1) Pessimistic Lock: `SELECT ... FOR UPDATE` (khóa dòng ngay lúc đọc, phiên sau phải chờ).
--       2) Atomic Update:    `UPDATE ... SET ton_kho = ton_kho - 1 WHERE id = 1 AND ton_kho >= 1`
--                            (UPDATE luôn đọc bản mới nhất đã commit và tự khóa dòng!).
--       3) Optimistic Lock:  thêm cột `version`, `UPDATE ... SET version = version + 1 WHERE id = 1 AND version = ?`
--                            (nếu Rows matched = 0 nghĩa là có người sửa trước -> báo lỗi/retry).
--   - Tránh Deadlock lỗi 1213 (Câu 60): mọi giao dịch cập nhật nhiều dòng phải khóa theo CÙNG thứ tự (vd `id` tăng dần).
START TRANSACTION;
-- Cách 1: Khóa dòng theo thứ tự id tăng dần ngay khi đọc (phiên khác gọi FOR UPDATE cùng id sẽ phải chờ)
SELECT id, ten_san_pham, ton_kho FROM san_pham WHERE id IN (1, 2) ORDER BY id ASC FOR UPDATE;
-- Cách 2: Trừ kho nguyên tử trực tiếp trên DB (an toàn ngay cả khi không giữ giá trị trong Java)
UPDATE san_pham SET ton_kho = ton_kho - 1 WHERE id = 1 AND ton_kho >= 1;
SELECT id, ten_san_pham, ton_kho AS ton_kho_sau_tru FROM san_pham WHERE id = 1;
ROLLBACK;

-- Bài 53: Hiển thị tất cả tên sản phẩm và tổng tiền của đơn hàng (GROUP_CONCAT)
-- [NOTE]:
-- SELECT dh.id AS ma_don
-- lấy mã đơn hàng và đặt tên cột hiển thị là ma_don.
--
-- kh.ho_ten
-- lấy họ tên khách hàng tương ứng với đơn hàng.
--
-- dh.trang_thai
-- lấy trạng thái hiện tại của đơn hàng.
--
-- GROUP_CONCAT(DISTINCT sp.ten_san_pham ORDER BY sp.ten_san_pham SEPARATOR ', ')
-- nối tên các sản phẩm thuộc cùng một đơn hàng thành một chuỗi,
-- SEPARATOR ', ' dùng dấu phẩy để phân cách các tên sản phẩm,
-- DISTINCT giúp loại bỏ tên sản phẩm bị trùng lặp.
--
-- SUM(ct.so_luong * ct.don_gia)
-- tính thành tiền của từng sản phẩm (số lượng * đơn giá),
-- sau đó cộng tổng tiền của tất cả sản phẩm trong cùng một đơn hàng.
--
-- FROM don_hang dh
-- lấy bảng don_hang làm bảng chính và đặt bí danh là dh.
--
-- JOIN khach_hang kh ON dh.khach_hang_id = kh.id
-- kết nối bảng khách hàng với đơn hàng thông qua mã khách hàng,
-- để lấy được họ tên khách hàng.
--
-- JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
-- kết nối bảng chi tiết đơn hàng thông qua mã đơn hàng,
-- để lấy số lượng và đơn giá của từng sản phẩm.
--
-- JOIN san_pham sp ON ct.san_pham_id = sp.id
-- kết nối bảng sản phẩm thông qua mã sản phẩm,
-- để lấy tên sản phẩm.
--
-- GROUP BY dh.id, kh.ho_ten, dh.trang_thai
-- gom nhóm dữ liệu theo mã đơn hàng, tên khách hàng và trạng thái,
-- giúp mỗi đơn hàng chỉ hiển thị một dòng kết quả.
--
-- ORDER BY dh.id ASC
-- sắp xếp kết quả theo mã đơn hàng tăng dần.
SELECT
    dh.id AS ma_don,
    kh.ho_ten,
    dh.trang_thai,
    GROUP_CONCAT(DISTINCT sp.ten_san_pham ORDER BY sp.ten_san_pham SEPARATOR ', ') AS danh_sach_san_pham,
    SUM(ct.so_luong * ct.don_gia) AS tong_tien
FROM don_hang dh
JOIN khach_hang kh ON dh.khach_hang_id = kh.id
JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
JOIN san_pham sp ON ct.san_pham_id = sp.id
GROUP BY dh.id, kh.ho_ten, dh.trang_thai
ORDER BY dh.id ASC;



-- ============================================================================
-- PHẦN I: 5 BÀI THỰC HÀNH 2 PHIÊN LÀM VIỆC (PHIÊN A & PHIÊN B)
-- CHUẨN ĐỀ THI GATE 2 (Câu 7, 8, 9, 10 & 60) — ÁP TRỰC TIẾP TRÊN BẢNG `san_pham`
-- ============================================================================
-- [CÁCH CHẠY THỰC TẾ]:
--   Các bài dưới đây BẮT BUỘC mở 2 kết nối song song (Phiên A và Phiên B),
--   vì vậy toàn bộ lệnh được để trong comment `-- ` để không làm treo khi chạy `./run-sql.sh`.
--
--   * Cách 1 (2 tab Terminal — khuyến nghị, thấy rõ chờ lock & lỗi 1205/1213):
--       Mở 2 tab terminal, mỗi tab chạy:
--       docker exec -it learn_mariadb mariadb -uhocvien -phocvienpass hoc_mariadb
--   * Cách 2 (DBeaver): Mở 2 SQL Editor tab khác nhau (mỗi tab 1 connection),
--       bật Auto-Commit ON (mặc định), rồi chạy xen kẽ từng bước [Phiên A] / [Phiên B].
--
--   * Dữ liệu gốc trên `san_pham` trước khi chạy mỗi bài:
--       id = 1 (iPhone 15):          ton_kho = 15
--       id = 2 (Samsung Galaxy S24): ton_kho = 20
--   * Lệnh khôi phục lại tồn kho sau mỗi bài test:
--       UPDATE san_pham SET ton_kho = 15 WHERE id = 1;
--       UPDATE san_pham SET ton_kho = 20 WHERE id = 2;
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Bài 54 [Gate 2 - Câu 7]: REPEATABLE READ (Snapshot) vs READ COMMITTED
-- ----------------------------------------------------------------------------
-- [ĐỀ BÀI]: Phiên A mở transaction và đọc `ton_kho` của iPhone 15 (`id = 1`, đang là 15).
--           Phiên B (auto-commit) sửa `ton_kho = 5`.
--           Hỏi câu SELECT thứ 2 của Phiên A trả về 15 hay 5?
-- [ĐÁP ÁN]: Ra 15 (REPEATABLE READ giữ snapshot từ câu SELECT đầu tiên).
--
-- -- Bước 1 [Phiên A]:
-- START TRANSACTION;
-- SELECT id, ten_san_pham, ton_kho FROM san_pham WHERE id = 1;  -- ra 15
--
-- -- Bước 2 [Phiên B] (auto-commit):
-- UPDATE san_pham SET ton_kho = 5 WHERE id = 1;
--
-- -- Bước 3 [Phiên A]:
-- SELECT id, ten_san_pham, ton_kho FROM san_pham WHERE id = 1;  -- vẫn ra 15!
-- ROLLBACK;
--
-- -- Đổi thử sang READ COMMITTED (Phiên A sẽ thấy ngay số 5 vừa commit của Phiên B):
-- -- (Khôi phục lại ton_kho = 15 trước khi thử)
-- -- Bước 1 [Phiên A]:
-- SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
-- START TRANSACTION;
-- SELECT id, ten_san_pham, ton_kho FROM san_pham WHERE id = 1;  -- ra 15
-- -- Bước 2 [Phiên B]:
-- UPDATE san_pham SET ton_kho = 5 WHERE id = 1;
-- -- Bước 3 [Phiên A]:
-- SELECT id, ten_san_pham, ton_kho FROM san_pham WHERE id = 1;  -- ra 5!
-- ROLLBACK;
-- SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
-- -- Reset lại dữ liệu:
-- UPDATE san_pham SET ton_kho = 15 WHERE id = 1;

-- ----------------------------------------------------------------------------
-- Bài 55 [Gate 2 - Câu 8]: `UPDATE` đọc bản MỚI NHẤT đã commit, KHÔNG đọc snapshot!
-- ----------------------------------------------------------------------------
-- [ĐỀ BÀI]: Chạy tiếp kịch bản Bài 54: Phiên A đang thấy `ton_kho = 15` trong snapshot,
--           trong khi Phiên B đã commit `ton_kho = 5`.
--           Phiên A chạy `UPDATE san_pham SET ton_kho = ton_kho - 1 WHERE id = 1;`.
--           Hỏi câu SELECT ngay sau đó của Phiên A ra 14 hay 4?
-- [ĐÁP ÁN]: Ra 4! Vì `UPDATE` luôn đọc bản mới nhất đã commit (5) và khóa dòng, tính 5 - 1 = 4.
--
-- -- Bước 1 [Phiên A]:
-- START TRANSACTION;
-- SELECT ton_kho FROM san_pham WHERE id = 1;  -- ra 15
--
-- -- Bước 2 [Phiên B] (auto-commit):
-- UPDATE san_pham SET ton_kho = 5 WHERE id = 1;
--
-- -- Bước 3 [Phiên A]:
-- SELECT ton_kho FROM san_pham WHERE id = 1;  -- vẫn ra 15 (snapshot)
-- UPDATE san_pham SET ton_kho = ton_kho - 1 WHERE id = 1;
-- SELECT ton_kho FROM san_pham WHERE id = 1;  -- ra 4! (5 - 1)
-- COMMIT;
--
-- -- Reset lại dữ liệu:
-- UPDATE san_pham SET ton_kho = 15 WHERE id = 1;

-- ----------------------------------------------------------------------------
-- Bài 56 [Gate 2 - Câu 9]: MVCC (`SELECT` thường không chờ lock) vs `FOR UPDATE` (lỗi 1205)
-- ----------------------------------------------------------------------------
-- [ĐỀ BÀI]: Phiên B mở transaction, sửa `ton_kho = 0` cho `id = 1` nhưng CHƯA COMMIT.
--           Phiên A chạy `SELECT ton_kho FROM san_pham WHERE id = 1;`. Kết quả là gì?
-- [ĐÁP ÁN]: Ra 15 NGAY LẬP TỨC (MVCC đọc bản đã commit gần nhất, không chờ và không dirty read).
--           Còn nếu Phiên A dùng `SELECT ... FOR UPDATE` thì phải CHỜ Phiên B -> quá timeout báo lỗi 1205!
--
-- -- Bước 1 [Phiên B] (KHÔNG commit):
-- START TRANSACTION;
-- UPDATE san_pham SET ton_kho = 0 WHERE id = 1;
--
-- -- Bước 2 [Phiên A] (SELECT thường -> trả ngay 15):
-- SELECT ton_kho FROM san_pham WHERE id = 1;  -- ra 15 ngay lập tức!
--
-- -- Bước 3 [Phiên A] (Đổi thử với FOR UPDATE -> chờ 3 giây rồi báo ERROR 1205):
-- SET SESSION innodb_lock_wait_timeout = 3;
-- SELECT ton_kho FROM san_pham WHERE id = 1 FOR UPDATE;
-- -- => ERROR 1205 (HY000): Lock wait timeout exceeded; try restarting transaction
--
-- -- Bước 4 [Phiên B] (Hủy transaction để nhả khóa & giữ nguyên ton_kho = 15):
-- ROLLBACK;

-- ----------------------------------------------------------------------------
-- Bài 57 [Gate 2 - Câu 10]: Bẫy Lost Update khi 2 request cùng trừ kho & Cách sửa bằng `FOR UPDATE`
-- ----------------------------------------------------------------------------
-- [ĐỀ BÀI]: 2 request cùng trừ kho iPhone 15 (`ton_kho = 15`): đọc `ton_kho`, tự trừ 1 trong code,
--           rồi ghi `UPDATE san_pham SET ton_kho = 14 WHERE id = 1`.
--           Bọc `START TRANSACTION ... COMMIT` với `SELECT` thường CÓ sửa được lỗi không?
-- [ĐÁP ÁN]: KHÔNG! Cả 2 vẫn cùng đọc 15 rồi cùng ghi 14 -> mất 1 lần trừ (Lost Update).
--           Đổi sang `SELECT ... FOR UPDATE` (hoặc `SET ton_kho = ton_kho - 1`) mới ra đúng 13!
--
-- === Kịch bản A: BỊ LỖI LOST UPDATE (chỉ bọc START TRANSACTION với SELECT thường) ===
-- -- Bước 1 [Phiên A]: START TRANSACTION; SELECT ton_kho FROM san_pham WHERE id = 1;  -- đọc 15
-- -- Bước 2 [Phiên B]: START TRANSACTION; SELECT ton_kho FROM san_pham WHERE id = 1;  -- cũng đọc 15!
-- -- Bước 3 [Phiên A]: UPDATE san_pham SET ton_kho = 14 WHERE id = 1; COMMIT;         -- ghi 14
-- -- Bước 4 [Phiên B]: UPDATE san_pham SET ton_kho = 14 WHERE id = 1; COMMIT;         -- ghi đè 14 (SAI! đáng lẽ 13)
-- -- Kiểm tra:         SELECT ton_kho FROM san_pham WHERE id = 1;                     -- ra 14!
-- -- Reset:            UPDATE san_pham SET ton_kho = 15 WHERE id = 1;
--
-- === Kịch bản B: SỬA ĐÚNG BẰNG `SELECT ... FOR UPDATE` (Pessimistic Lock) ===
-- -- Bước 1 [Phiên A]: START TRANSACTION; SELECT ton_kho FROM san_pham WHERE id = 1 FOR UPDATE; -- đọc 15 & KHÓA dòng
-- -- Bước 2 [Phiên B]: START TRANSACTION; SELECT ton_kho FROM san_pham WHERE id = 1 FOR UPDATE; -- ĐỨNG CHỜ Phiên A!
-- -- Bước 3 [Phiên A]: UPDATE san_pham SET ton_kho = 14 WHERE id = 1; COMMIT;                   -- ghi 14 & nhả khóa
-- -- Bước 4 [Phiên B]: (hết chờ, nhận kết quả = 14!) -> UPDATE san_pham SET ton_kho = 13 WHERE id = 1; COMMIT;
-- -- Kiểm tra:         SELECT ton_kho FROM san_pham WHERE id = 1;                               -- ra 13 (ĐÚNG!)
-- -- Reset:            UPDATE san_pham SET ton_kho = 15 WHERE id = 1;

-- ----------------------------------------------------------------------------
-- Bài 58 [Gate 2 - Câu 60]: Deadlock (lỗi 1213) khi 2 phiên khóa 2 sản phẩm NGƯỢC thứ tự
-- ----------------------------------------------------------------------------
-- [ĐỀ BÀI]: Phiên A chuyển 1 tồn kho từ `id = 1` sang `id = 2`;
--           Phiên B chuyển 2 tồn kho từ `id = 2` sang `id = 1` (khóa ngược chiều nhau).
--           Sau lệnh cuối của Phiên B, chuyện gì xảy ra?
-- [ĐÁP ÁN]: InnoDB phát hiện vòng chờ Deadlock ngay lập tức -> HỦY (ROLLBACK) 1 phiên với
--           `ERROR 1213 (40001): Deadlock found when trying to get lock; try restarting transaction`,
--           phiên còn lại chạy tiếp thành công!
--           Cách phòng tránh: MỌI giao dịch cập nhật nhiều dòng phải khóa theo CÙNG thứ tự (vd `id` tăng dần: 1 trước, 2 sau).
--
-- -- Bước 1 [Phiên A] (khóa dòng id = 1):
-- START TRANSACTION;
-- UPDATE san_pham SET ton_kho = ton_kho - 1 WHERE id = 1;
--
-- -- Bước 2 [Phiên B] (khóa dòng id = 2):
-- START TRANSACTION;
-- UPDATE san_pham SET ton_kho = ton_kho - 2 WHERE id = 2;
--
-- -- Bước 3 [Phiên A] (xin khóa dòng id = 2 -> ĐỨNG CHỜ Phiên B):
-- UPDATE san_pham SET ton_kho = ton_kho + 1 WHERE id = 2;
--
-- -- Bước 4 [Phiên B] (xin khóa dòng id = 1 -> VÒNG CHỜ -> DEADLOCK!):
-- UPDATE san_pham SET ton_kho = ton_kho + 2 WHERE id = 1;
-- -- => Phiên B báo: ERROR 1213 (40001): Deadlock found when trying to get lock; try restarting transaction
-- -- => Phiên A lập tức hết chờ và hoàn thành lệnh UPDATE!
--
-- -- Bước 5 [Phiên A]:
-- COMMIT;
-- SELECT id, ten_san_pham, ton_kho FROM san_pham WHERE id IN (1, 2) ORDER BY id;
-- -- => id = 1 còn 14, id = 2 lên 21 (phần trừ 2 của Phiên B đã bị ROLLBACK sạch!)
--
-- -- Reset lại dữ liệu gốc:
-- UPDATE san_pham SET ton_kho = 15 WHERE id = 1;
-- UPDATE san_pham SET ton_kho = 20 WHERE id = 2;

-- ============================================================================
-- BÀI 11 (Giai đoạn 2): VIEW, TRIGGER & STORED PROCEDURE
-- Chạy thử: ./run-sql.sh practice/bai_11.sql
-- ============================================================================
-- KIẾN THỨC CỐT LÕI (Tư duy kiến trúc khi kết hợp Spring Boot):
--   - VIEW: Lưu câu SELECT phức tạp thành "bảng ảo" tái sử dụng cho báo cáo.
--   - TRIGGER: Tự động chạy khi INSERT/UPDATE/DELETE -> rất hợp làm Audit Log,
--     nhưng KHÔNG nên nhét business logic ẩn vào Trigger (khó debug & khó test ở Java).
--   - STORED PROCEDURE: Gom nhiều câu SQL chạy ngay trong DB (giảm network round-trip),
--     nhưng khó scale/version hơn Java -> chỉ dùng khi thật sự cần xử lý batch nặng.
-- ============================================================================

-- Câu 1: Tạo VIEW báo cáo tổng hợp đơn hàng
-- Tạo VIEW tên `v_bao_cao_don_hang` gồm:
--   ma_don, ho_ten_khach, thanh_pho, trang_thai, ngay_dat, so_mat_hang, tong_tien
-- Sau đó thử truy vấn: SELECT * FROM v_bao_cao_don_hang WHERE trang_thai = 'hoan_thanh';
-- Viết SQL bên dưới:


-- Câu 2: Tạo TRIGGER ghi nhật ký đổi giá sản phẩm (Audit Log)
-- Bước 2a: Tạo bảng `lich_su_gia` (id, san_pham_id, gia_cu, gia_moi, thoi_gian)
-- Bước 2b: Tạo TRIGGER `trg_audit_gia_san_pham` chạy AFTER UPDATE ON san_pham:
--          nếu OLD.gia <> NEW.gia thì tự động INSERT 1 dòng vào `lich_su_gia`.
-- Bước 2c: Thử UPDATE giá 1 sản phẩm rồi SELECT * FROM lich_su_gia; để kiểm chứng!
-- (Lưu ý: nhớ dùng DELIMITER // ... END // DELIMITER ; khi viết Trigger nhiều dòng)
-- Viết SQL bên dưới:


-- Câu 3: Viết STORED PROCEDURE đặt hàng an toàn có Transaction
-- Tạo procedure `sp_dat_hang_nhanh(IN p_khach_hang_id INT, IN p_san_pham_id INT, IN p_so_luong INT)`:
--   1. START TRANSACTION;
--   2. Khóa dòng sản phẩm bằng SELECT gia, ton_kho ... FOR UPDATE;
--   3. Nếu ton_kho < p_so_luong -> ROLLBACK và SIGNAL SQLSTATE '45000' báo lỗi 'Không đủ tồn kho';
--   4. Trừ tồn kho, tạo đơn hàng trong `don_hang` (lấy LAST_INSERT_ID()), thêm dòng vào `chi_tiet_don_hang`;
--   5. COMMIT;
-- Sau đó test gọi: CALL sp_dat_hang_nhanh(1, 1, 2); và CALL sp_dat_hang_nhanh(1, 1, 999);
-- Viết SQL bên dưới:

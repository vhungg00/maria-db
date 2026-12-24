-- ============================================================================
-- BÀI 6 (Giai đoạn 1): Thiết kế Schema, Kiểu dữ liệu & JSON trong MariaDB
-- Chạy thử: ./run-sql.sh practice/bai_06.sql
-- ============================================================================
-- KIẾN THỨC CỐT LÕI:
--   - Tiền tệ: LUÔN dùng DECIMAL(14, 2) hoặc BIGINT (lưu đơn vị nhỏ nhất),
--     TUYỆT ĐỐI KHÔNG dùng FLOAT/DOUBLE vì sai số dấu phẩy động (0.1 + 0.2 != 0.3).
--   - Thời gian: DATETIME (không phụ thuộc timezone) vs TIMESTAMP (lưu UTC, giới hạn 2038).
--   - Khóa chính: BIGINT UNSIGNED AUTO_INCREMENT (nhanh nhất cho Clustered Index của InnoDB).
--   - JSON trong MariaDB: hỗ trợ JSON_VALUE(), JSON_EXTRACT(), JSON_CONTAINS(),
--     và Generated Column (cột ảo đánh Index được trên field bên trong JSON!).
-- ============================================================================

-- Câu 1: Thiết kế Schema chuẩn Double-Entry Ledger (Sổ cái kế toán kép)
-- Hãy tự viết lệnh CREATE TABLE cho 2 bảng:
--   a) vi_tien (id, khach_hang_id UNIQUE FK -> khach_hang, trang_thai ENUM, ngay_tao)
--      *Chú ý: KHÔNG lưu số dư bừa bãi hoặc nếu lưu thì phải đối chiếu được với sổ cái!*
--   b) but_toan (id, ma_giao_dich VARCHAR(64) NOT NULL, vi_id FK -> vi_tien,
--      loai ENUM('DEBIT','CREDIT'), so_tien DECIMAL(14,2) CHECK (so_tien > 0),
--      idempotency_key VARCHAR(100) UNIQUE, ghi_chu, ngay_tao)
-- Viết SQL bên dưới:


-- Câu 2: Thực hành JSON & Generated Column
-- Tạo bảng `su_kien_he_thong` gồm:
--   id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
--   loai_su_kien VARCHAR(50) NOT NULL,
--   payload JSON NOT NULL,
--   ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
-- Sau đó INSERT 3 dòng JSON khác nhau (vd: {"user_id": 1, "ip": "10.0.0.1", "amount": 500000})
-- Viết SQL bên dưới:


-- Câu 3: Truy vấn dữ liệu bên trong cột JSON
-- Dùng JSON_VALUE(payload, '$.user_id') và JSON_VALUE(payload, '$.amount')
-- để lọc các sự kiện có amount >= 200000.
-- Viết SQL bên dưới:


-- Câu 4: Đánh Index lên một trường bên trong JSON!
-- Thêm 1 Generated Column `user_id_idx INT AS (CAST(JSON_VALUE(payload, '$.user_id') AS UNSIGNED)) STORED`
-- vào bảng `su_kien_he_thong` rồi CREATE INDEX lên cột đó.
-- Chạy EXPLAIN SELECT * FROM su_kien_he_thong WHERE user_id_idx = 1; để kiểm chứng!
-- Viết SQL bên dưới:

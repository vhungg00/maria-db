-- ============================================================================
-- BÀI TẬP BÁM SÁT TÀI LIỆU BUỔI 6:
-- "Thiết kế CSDL và quan hệ giữa các bảng (MariaDB)"
-- Chạy thử qua Docker: ./run-sql.sh practice/buoi_6_thiet_ke_csdl.sql
-- Reset sạch DB bất cứ lúc nào: docker compose down -v && docker compose up -d
-- ============================================================================

-- ============================================================================
-- PHẦN 1: TỪ BẢNG PHẲNG LỖI -> CHUẨN HÓA 1NF -> 2NF -> 3NF (Slide 5-6, 37-45)
-- ============================================================================

-- Bài 1.1: Chuẩn hóa bảng phẳng `invoice_flat` (Slide 44-45)
-- Đề bài: invoice_flat(invoice_no, customer_name, customer_phone, product_code, product_name, unit_price, qty)
-- Yêu cầu: Viết lệnh CREATE TABLE cho 4 bảng đạt chuẩn 3NF (đặt tên prefix `b6_` để khỏi trùng):
--   1) b6_customers (id PK, name, phone UNIQUE)
--   2) b6_products  (code PK, name, unit_price DECIMAL(15,2))
--   3) b6_invoices  (invoice_no PK, customer_id FK, issued_at DATETIME)
--   4) b6_invoice_items (invoice_no PK FK, product_code PK FK, qty INT CHECK > 0, unit_price DECIMAL(15,2))
--      *Câu hỏi: Tại sao `unit_price` xuất hiện ở CẢ `b6_products` và `b6_invoice_items` mà KHÔNG vi phạm 3NF?*
-- Viết SQL bên dưới:


-- ============================================================================
-- PHẦN 2: QUAN HỆ 1-1, 1-N, N-N & BẢNG TRUNG GIAN (Slide 13-14, 24-32)
-- ============================================================================

-- Bài 2.1: Hệ thống Thư viện (Slide 13-14)
-- Viết DDL cho 6 bảng (dùng `ENGINE=InnoDB` và đặt tên ràng buộc theo quy ước `pk_`, `fk_`, `uq_`, `ck_`):
--   - b6_authors, b6_books, b6_book_authors (quan hệ n-n)
--   - b6_readers, b6_reader_cards (quan hệ 1-1: PK cũng là FK!)
--   - b6_loans (1-n x2: độc giả mượn cùng 1 cuốn nhiều lần, returned_at NULL = chưa trả)
-- Viết SQL bên dưới:


-- ============================================================================
-- PHẦN 3: RÀNG BUỘC, MÃ LỖI MARIADB & UNIQUE VỚI XÓA MỀM (Slide 48-55)
-- ============================================================================

-- Bài 3.1: Tạo bảng `b6_users` và `b6_projects` với đầy đủ ràng buộc có tên (Slide 49, 54-55):
--   - `b6_users`: email UNIQUE + CHECK định dạng '%_@_%.__%', full_name CHECK không chỉ khoảng trắng, is_active DEFAULT 1
--   - `b6_projects`:
--       + Tên project không trùng trong cùng chủ sở hữu: UNIQUE (owner_id, name)
--       + Tên không rỗng: CHECK (CHAR_LENGTH(TRIM(name)) > 0)
--       + end_date >= start_date: CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date)
--       + budget >= 0: CHECK (budget IS NULL OR budget >= 0)
--       + FK owner_id -> b6_users(id) ON DELETE RESTRICT ON UPDATE CASCADE
-- Viết SQL bên dưới:


-- Bài 3.2: Thử vi phạm và ghi chú ĐÚNG mã lỗi MariaDB (Slide 51, 78):
--   1) Chèn trùng email hoặc trùng (owner_id, name) -> Mã lỗi: ____ (1062)
--   2) Chèn project với owner_id = 999 không tồn tại -> Mã lỗi: ____ (1452)
--   3) Xóa user đang sở hữu project (RESTRICT)       -> Mã lỗi: ____ (1451)
--   4) Chèn budget = -100 hoặc tên chỉ có '   '      -> Mã lỗi: ____ (4025)
--   5) Chèn thiếu cột NOT NULL không có DEFAULT      -> Mã lỗi: ____ (1364)
-- Viết các câu lệnh thử vi phạm bên dưới (bỏ comment từng câu để chạy):


-- Bài 3.3: BẪY UNIQUE + XÓA MỀM (Soft Delete) bằng Cột sinh PERSISTENT (Slide 53):
-- Thêm `deleted_at DATETIME NULL` và cột sinh:
--   active_email VARCHAR(255) AS (IF(deleted_at IS NULL, email, NULL)) PERSISTENT
-- Thay UNIQUE(email) bằng UNIQUE(active_email).
-- Kiểm chứng:
--   1) Chèn email 'test@x.vn' -> OK
--   2) Xóa mềm dòng đó (`UPDATE ... SET deleted_at = NOW()`)
--   3) Đăng ký lại email 'test@x.vn' -> OK!
--   4) Thử đăng ký trùng 'test@x.vn' lần nữa khi dòng mới chưa xóa mềm -> bị chặn lỗi 1062!
-- Viết SQL bên dưới:


-- ============================================================================
-- PHẦN 4: CASE STUDY 8 BẢNG `task_manager` & MỞ RỘNG (Slide 66-78, 83)
-- ============================================================================

-- Bài 4.1: Mở rộng Schema Task (Slide 83 - Bài tập về nhà #6):
-- Dựa trên thiết kế 8 bảng trong Slide 69-74 (`users`, `projects`, `project_members`,
-- `tags`, `tasks`, `task_tags`, `task_dependencies`, `comments`),
-- hãy viết DDL cho 2 bảng mở rộng:
--   1) `attachments` (id, task_id FK CASCADE, uploaded_by FK RESTRICT, file_name, storage_key, size_bytes CHECK > 0, created_at)
--   2) `task_watchers` (người theo dõi task: quan hệ n-n giữa tasks và users, PK phức hợp chặn theo dõi trùng)
-- Viết SQL bên dưới:


-- ============================================================================
-- PHẦN 5: TÍNH NĂNG ĐỘC QUYỀN SIÊU XỊN CỦA MARIADB (Slide 61 & Slide 84)
-- ============================================================================

-- Bài 5.1: Chặn đặt lịch họp trùng giờ NGAY Ở TẦNG DB bằng `WITHOUT OVERLAPS` (Slide 84)!
-- MariaDB (10.5.3+) hỗ trợ Application-Time Period ngay trong PRIMARY KEY / UNIQUE:
--   CREATE TABLE IF NOT EXISTS meeting_bookings (
--       room_id BIGINT UNSIGNED NOT NULL,
--       starts_at DATETIME NOT NULL,
--       ends_at DATETIME NOT NULL,
--       title VARCHAR(150) NOT NULL,
--       PERIOD FOR booking_time (starts_at, ends_at),
--       PRIMARY KEY (room_id, booking_time WITHOUT OVERLAPS)
--   ) ENGINE=InnoDB;
-- Hãy tạo bảng trên và thử INSERT:
--   1) Phòng 1: 09:00 -> 11:00 (OK)
--   2) Phòng 1: 11:00 -> 12:00 (OK - sát giờ, không chồng lấn)
--   3) Phòng 1: 10:00 -> 10:30 (LỖI 1062 - trùng khoảng thời gian!)
--   4) Phòng 2: 10:00 -> 10:30 (OK - khác phòng)
-- Viết SQL bên dưới:


-- Bài 5.2: Tự động lưu lịch sử thay đổi bằng `WITH SYSTEM VERSIONING` (Slide 61):
-- Tạo bảng `task_price_history (id INT PRIMARY KEY, name VARCHAR(100), budget DECIMAL(12,2)) WITH SYSTEM VERSIONING;`
-- INSERT 1 dòng -> UPDATE budget sau vài giây -> thử truy vấn dữ liệu quá khứ bằng:
--   SELECT *, ROW_START, ROW_END FROM task_price_history FOR SYSTEM_TIME ALL;
-- Viết SQL bên dưới:

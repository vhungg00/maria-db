-- ============================================================================
-- BÀI 2 (Giai đoạn 1): INSERT, UPDATE, DELETE, UPSERT & Toàn vẹn dữ liệu
-- Chạy thử: ./run-sql.sh practice/bai_02.sql
-- Reset DB bất cứ lúc nào: docker compose down -v && docker compose up -d
-- ============================================================================
-- KIẾN THỨC CỐT LÕI:
--   - INSERT INTO ... VALUES (...), (...);              -- chèn nhiều dòng 1 lần
--   - INSERT INTO ... ON DUPLICATE KEY UPDATE ...;      -- UPSERT (có rồi thì update)
--   - UPDATE ... SET ... WHERE ...;                     -- LUÔN có WHERE!
--   - DELETE FROM ... WHERE ...;                        -- chú ý CASCADE vs RESTRICT
--   - CHECK / UNIQUE / FOREIGN KEY bảo vệ dữ liệu ở tầng DB (không chỉ dựa vào code FE/BE)
-- ============================================================================

-- Câu 1: INSERT nhiều dòng
-- Thêm 2 sản phẩm mới vào danh mục 'Phụ kiện' (danh_muc_id = 3):
--   1) 'Bàn phím Keychron K2', giá 2.200.000, tồn kho 12
--   2) 'Sạc Anker 65W', giá 850.000, tồn kho 40
-- Viết SQL bên dưới:


-- Câu 2: UPDATE có điều kiện + tính toán
-- Tăng giá tất cả sản phẩm thuộc danh mục 'Laptop' thêm 5%,
-- nhưng CHỈ áp dụng cho sản phẩm có ton_kho < 10.
-- (Gợi ý: có thể JOIN trong UPDATE hoặc dùng subquery ở WHERE)
-- Viết SQL bên dưới:


-- Câu 3: UPSERT (INSERT ... ON DUPLICATE KEY UPDATE)
-- Nhập thêm 10 khách hàng (hoặc 1 khách hàng) với email 'an.nguyen@example.com':
-- Nếu email chưa tồn tại thì thêm mới ('Nguyễn Văn An', 'an.nguyen@example.com', 'Hà Nội');
-- Nếu email ĐÃ tồn tại (trùng UNIQUE) thì cập nhật thanh_pho thành 'Hải Phòng'.
-- Viết SQL bên dưới:


-- Câu 4: Kiểm chứng ràng buộc toàn vẹn (Constraint)
-- a) Thử chạy 1 câu INSERT sản phẩm có gia = -50000 -> quan sát lỗi CHECK constraint.
-- b) Thử chạy 1 câu DELETE FROM danh_muc WHERE id = 1 -> tại sao MariaDB từ chối?
-- c) Thử chạy DELETE FROM don_hang WHERE id = 4 -> kiểm tra bảng chi_tiet_don_hang
--    xem các dòng có don_hang_id = 4 biến mất như thế nào (nhờ ON DELETE CASCADE).
-- Viết SQL bên dưới (chạy từng câu để xem hành vi):


-- Câu 5: Transaction nhỏ chống sửa nhầm
-- Bọc 1 thao tác: trừ 2 cái 'iPhone 15' trong san_pham, kiểm tra kết quả bằng SELECT,
-- sau đó ROLLBACK để dữ liệu quay về như cũ (không bị thay đổi thật).
-- Viết SQL bên dưới:

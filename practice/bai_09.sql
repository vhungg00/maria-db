-- ============================================================================
-- BÀI 9 (Giai đoạn 2): Transaction, ACID & Isolation Levels (Thực hành 2 Terminal)
-- ============================================================================
-- HƯỚNG DẪN MỞ 2 PHIÊN MARIADB SONG SONG BẰNG DOCKER:
--   Mở 2 cửa sổ Terminal (Terminal A và Terminal B), ở cả 2 chạy lệnh:
--     docker exec -it learn_mariadb mariadb -uhocvien -phocvienpass hoc_mariadb
--
-- KIẾN THỨC CỐT LÕI:
--   - Mặc định MariaDB bật autocommit = 1 (mỗi câu lệnh là 1 transaction tự commit).
--   - START TRANSACTION; ... COMMIT; (lưu) hoặc ROLLBACK; (hoàn tác).
--   - Isolation Level mặc định của MariaDB/InnoDB là REPEATABLE READ:
--       Khi Terminal A bắt đầu transaction và SELECT 1 lần, nó sẽ nhìn thấy 1 "ảnh chụp"
--       (MVCC Snapshot) cố định — dù Terminal B có UPDATE và COMMIT, Terminal A vẫn thấy
--       giá trị cũ cho đến khi A kết thúc transaction!
-- ============================================================================

-- LAB 1: Thực hành SAVEPOINT & ROLLBACK từng phần (chạy trên 1 terminal)
/*
START TRANSACTION;
UPDATE san_pham SET ton_kho = ton_kho - 1 WHERE id = 1;
SAVEPOINT tru_lan_1;
UPDATE san_pham SET ton_kho = ton_kho - 5 WHERE id = 2;
-- Phát hiện bước 2 sai -> chỉ hoàn tác về tru_lan_1, giữ nguyên bước 1:
ROLLBACK TO SAVEPOINT tru_lan_1;
SELECT id, ten_san_pham, ton_kho FROM san_pham WHERE id IN (1, 2);
ROLLBACK; -- hoàn tác toàn bộ để giữ DB sạch
*/

-- LAB 2: Quan sát MVCC (REPEATABLE READ) trên 2 Terminal
-- [Terminal A]:
--   SELECT @@transaction_isolation;          -- xem mức cô lập hiện tại (REPEATABLE-READ)
--   START TRANSACTION;
--   SELECT id, gia FROM san_pham WHERE id = 1;  -- nhớ giá ban đầu (19500000)
--
-- [Terminal B]:
--   START TRANSACTION;
--   UPDATE san_pham SET gia = 21000000 WHERE id = 1;
--   COMMIT;                                  -- B đã COMMIT xong!
--
-- [Terminal A]:
--   SELECT id, gia FROM san_pham WHERE id = 1;
--   --> Câu hỏi 1: Tại sao A vẫn thấy 19500000 dù B đã COMMIT?
--   SELECT id, gia FROM san_pham WHERE id = 1 FOR UPDATE;
--   --> Câu hỏi 2: Tại sao thêm FOR UPDATE (Current Read) thì A lại thấy 21000000?
--   COMMIT;

-- LAB 3: Đổi sang READ COMMITTED và lặp lại LAB 2 để thấy sự khác biệt:
-- [Terminal A]:
--   SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
--   START TRANSACTION;
--   SELECT id, gia FROM san_pham WHERE id = 1;
-- [Terminal B]: UPDATE gia -> COMMIT
-- [Terminal A]: SELECT lại -> lần này A có thấy ngay giá mới của B không?

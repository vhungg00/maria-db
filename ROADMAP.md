# Lộ trình Học MariaDB + Docker + Java Spring Boot (Dành cho Senior FE)

> **Mục tiêu:** Làm chủ MariaDB (thiết kế schema, SQL nâng cao, tối ưu index, transaction/locking), kết hợp Java Spring Boot chuẩn production và xây dựng 1 dự án Capstone có logic khó, thiết thực.
>
> **Tài liệu PDF đi kèm & bài tập tương ứng:**
> - Buổi 5 (`SQL nâng cao: JOIN, CTE, Window, UNION`) -> `practice/buoi_5_sql_nang_cao.sql`
> - Buổi 6 (`Thiết kế CSDL MariaDB: ERD, 3NF, Constraints, Task Manager`) -> `practice/buoi_6_thiet_ke_csdl.sql`
> - Buổi 7 (`Tối ưu truy vấn: Index, EXPLAIN, Slow Log, Isolation Level`) -> `practice/buoi_7_toi_uu_va_transaction.sql`

---

## Giai đoạn 1: MariaDB Thực Chiến & Tư Duy Thiết Kế Dữ Liệu (Tuần 1–2)
- [ ] **Bài 1:** Thứ tự thực thi SQL (`FROM -> WHERE -> GROUP BY -> HAVING -> SELECT -> ORDER BY`), `SELECT`, `WHERE`, `JOIN` (`INNER` vs `LEFT`), `GROUP BY / HAVING`
- [ ] **Bài 2:** Thao tác dữ liệu & toàn vẹn (`INSERT`, `UPDATE`, `DELETE`, `UPSERT / ON DUPLICATE KEY UPDATE`, `FOREIGN KEY`, `CHECK`, `UNIQUE`, `CASCADE/RESTRICT`)
- [ ] **Bài 3:** Subquery, Derived Table & **CTE (`WITH`)** — viết SQL sạch và dễ bảo trì
- [ ] **Bài 4:** **Window Functions** (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, `SUM() OVER`, `LAG`, `LEAD`, `PARTITION BY`)
- [ ] **Bài 5:** **Recursive CTE** (truy vấn dữ liệu dạng cây / đồ thị / công thức đa tầng)
- [ ] **Bài 6:** Thiết kế Schema (1NF–3NF, Denormalization có chủ đích, kiểu dữ liệu `DECIMAL`, `DATETIME` vs `TIMESTAMP`, `JSON`, `BIGINT` vs `UUID`)

## Giai đoạn 2: MariaDB Chuyên Sâu — Index, Performance & Concurrency (Tuần 3)
- [ ] **Bài 7:** B-Tree Index, Composite Index (*Leftmost Prefix*), Covering Index
- [ ] **Bài 8:** Sinh 500k–1 triệu dòng dữ liệu giả trong Docker & đọc `EXPLAIN` / `EXPLAIN ANALYZE` tối ưu query
- [ ] **Bài 9:** Transaction, ACID & Isolation Levels (`READ COMMITTED`, `REPEATABLE READ`, `SERIALIZABLE`)
- [ ] **Bài 10:** Thực hành Concurrency: Tái hiện **Race Condition** & **Deadlock** trên 2 phiên song song; xử lý bằng Pessimistic Lock (`SELECT ... FOR UPDATE`), Optimistic Lock (`version`), Atomic Update
- [ ] **Bài 11:** `VIEW`, `TRIGGER`, `STORED PROCEDURE`, `EVENT SCHEDULER` (khi nào nên dùng và khi nào nên đẩy lên Java)

## Giai đoạn 3: Java Spring Boot + MariaDB Chuẩn Production (Tuần 4–5)
- [ ] **Bài 12:** Khởi tạo Spring Boot + kết nối MariaDB (HikariCP) + Docker Compose Full-stack
- [ ] **Bài 13:** Quản lý schema bằng **Flyway Migration** (thay cho `ddl-auto: update`)
- [ ] **Bài 14:** Spring Data JPA / Hibernate vs Native SQL / JdbcClient — khắc phục **N+1 Query**, phân trang, Batch Insert
- [ ] **Bài 15:** `@Transactional` chuẩn chỉnh (Proxy trap, Propagation, Rollback, Locking trong Spring Data JPA)
- [ ] **Bài 16:** Viết Integration Test (Testcontainers) & Concurrency Test (bắn 50–100 thread đồng thời kiểm chứng tính đúng đắn dữ liệu)

## Giai đoạn 4: Dự án Capstone (Tuần 6+)
> **Chưa chốt đề tài — sẽ chọn sau khi xong Giai đoạn 1–2.** 3 ý tưởng tiềm năng đã lưu lại:

1. **Kitchen FIFO & Recipe BOM ERP (Kho bếp F&B theo lô FIFO & Tính giá vốn công thức đa tầng)**
   - *Logic khó:* Recursive CTE bung công thức đa tầng (BOM), thuật toán trừ kho FIFO/FEFO nhiều lô giá khác nhau để tính giá vốn (COGS) chuẩn từng đơn, Pessimistic Locking chống tồn kho âm khi nhiều POS bán cùng lúc, Window Functions phân tích thất thoát & biến động giá nhập.
   - *FE:* Cây công thức (Recipe Tree Builder), Dashboard cảnh báo lô sắp hết hạn & biên lợi nhuận real-time.

2. **TimeBank & Circular Barter Engine (Ngân hàng thời gian & Ghép kèo trao đổi kỹ năng vòng tròn)**
   - *Logic khó:* Double-Entry Ledger (kế toán kép bất biến chuẩn Fintech, tổng hệ thống luôn = 0), Escrow State Machine (khóa credit -> xác nhận/tranh chấp -> tự giải ngân), Graph Cycle Detection bằng Recursive CTE (tìm vòng trao đổi `A -> B -> C -> A`), Idempotency-Key chống click đúp.
   - *FE:* Sơ đồ trực quan hóa mạng lưới ghép kèo vòng tròn (Graph UI), lịch sử sổ cái realtime.

3. **Dynamic Slot Booking & Waitlist Engine (Đặt sân thể thao/Studio động & Hàng đợi giữ cọc)**
   - *Logic khó:* Chống Double-Booking dưới tải cao (interval overlap + `SELECT ... FOR UPDATE`), Auto-Release TTL 10 phút + hàng đợi Waitlist tự động nhả slot, Dynamic Pricing theo khung giờ vàng/thường + Voucher chống race condition.
   - *FE:* Timeline Calendar tương tác drag-to-book nhiều sân kiểu Google Calendar / Figma.

---

## Nhật ký tiến độ
- **2026-12-24:** Cài xong OrbStack, dựng MariaDB 11.4 + phpMyAdmin bằng Docker Compose, sẵn sàng bắt đầu Giai đoạn 1.

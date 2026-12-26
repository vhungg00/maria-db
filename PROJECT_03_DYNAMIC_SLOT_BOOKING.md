# Dự án 3: Dynamic Slot Booking & Waitlist Engine
> **Hệ thống đặt sân thể thao / Studio theo khung giờ động, giữ chỗ TTL 10 phút, hàng đợi Waitlist & giá động**
>
> *Tài liệu thiết kế tổng quan: Kiến trúc, Chức năng, Database Schema, UI/Wireframe (kèm mẫu thiết kế trên Excel) và Lộ trình triển khai kết hợp học MariaDB + Spring Boot.*

---

## 1. Tại sao dự án này là "bài thi kinh điển" của hệ thống tải cao?

Đặt lịch/đặt sân nhìn tưởng đơn giản, nhưng cực kỳ nhiều "cạm bẫy" ở tầng Database & Concurrency mà CRUD bình thường sẽ sập ngay khi mở bán khung giờ vàng (18:00–20:00). Dự án 3 rèn cho bạn tư duy xử lý **Interval Overlap, Locking tải cao, TTL Auto-Release, hàng đợi Waitlist và Voucher chống Race Condition** — bám sát toàn bộ Giai đoạn 1–3 trong [ROADMAP.md](ROADMAP.md) và dùng cả **tính năng độc quyền cực mạnh của MariaDB (`WITHOUT OVERLAPS`)** trong tài liệu Buổi 6:

| Bài toán thực tế ở sân Pickleball / Cầu lông / Studio | Kỹ thuật MariaDB & Backend tương ứng |
| --- | --- |
| 2 người cùng bấm đặt **Sân 1 khung 18:00–19:30** (hoặc 1 người đặt `18:00–19:30`, người kia đặt `19:00–20:00` bị chồng 30 phút) ở cùng 1 mili-giây | Kiểm tra **Interval Overlap** + **`SELECT ... FOR UPDATE`** (hoặc chặn cứng ở tầng DB bằng **`PERIOD FOR ... WITHOUT OVERLAPS`** của MariaDB 10.5+) |
| Khách giữ sân chờ quét QR thanh toán trong 10 phút (`HOLD`). Nếu bỏ đi không trả tiền, đúng 10 phút phải tự nhả sân cho người khác | **TTL State Machine (`HOLD -> CONFIRMED / EXPIRED`)** + Background Job tự giải phóng slot |
| Sân giờ vàng đã kín → khách bấm vào **Hàng đợi (Waitlist)**. Ngay khi có người hủy hoặc hết hạn 10 phút, hệ thống tự động gọi đúng người xếp hàng đầu tiên mà không gọi trùng 2 người | **Waitlist FIFO Queue** + **`SELECT ... FOR UPDATE SKIP LOCKED`** (kỹ thuật queue chuẩn production trong InnoDB) |
| Đặt từ `16:30` đến `18:30` vắt ngang 2 khung giá (giờ thường `100k/h` đến 17:00, giờ vàng `180k/h` từ 17:00) + áp mã giảm giá chỉ có đúng 10 suất | **Dynamic Pricing Engine** + **Atomic Conditional Update** (`WHERE used_count < max_uses`) chống xài lố Voucher |
| Chủ sân muốn xem **Bản đồ nhiệt tỷ lệ lấp đầy (Occupancy Heatmap)** theo khung giờ & thứ trong tuần trên bảng 500.000 lượt đặt | **Composite Index** + **`EXPLAIN ANALYZE`** + **Window Functions (`SUM() OVER`, `PERCENT_RANK`)** |

---

## 2. Kiến trúc hệ thống & Tech Stack

```text
+-----------------------------------------------------------------------+
|  FRONTEND (React / Next.js hoặc Vue — thế mạnh UI tương tác của bạn)  |
|  - Timeline Calendar kéo-thả nhiều sân kiểu Google Calendar / Figma   |
|  - Checkout Drawer: Tính giá động theo từng đoạn giờ + Countdown 10:00|
|  - Waitlist Panel & Thông báo realtime khi sân vừa được nhả           |
|  - Dashboard Heatmap tỷ lệ lấp đầy & Doanh thu theo khung giờ         |
+-----------------------------------+-----------------------------------+
                                    | REST API + SSE / WebSocket (cập nhật slot)
                                    v
+-----------------------------------------------------------------------+
|  BACKEND (Java 21 + Spring Boot 3.x)                                  |
|  - BookingService (@Transactional, chống Double-Booking, HOLD 10 phút)|
|  - PricingService (Tách đoạn khung giờ thường/vàng/cuối tuần + Voucher)|
|  - WaitlistWorker (@Scheduled quét HOLD hết hạn & promote hàng đợi)   |
|  - Flyway Migration + Testcontainers + Concurrency Test (100 threads) |
+-----------------------------------+-----------------------------------+
                                    | JDBC (HikariCP)
                                    v
+-----------------------------------------------------------------------+
|  DATABASE (MariaDB 11.4 trong Docker Compose)                         |
|  - InnoDB Row Lock / SKIP LOCKED / Atomic Update / Composite Index    |
|  - (Tùy chọn nâng cao) MariaDB Application-Time `WITHOUT OVERLAPS`    |
+-----------------------------------------------------------------------+
```

---

## 3. Danh sách chức năng chi tiết (5 Module)

### Module 1: Quản lý Cơ sở & Sân / Phòng Studio (Resources)
- CRUD danh sách sân/phòng (ví dụ: *Sân Pickleball 1–4*, *Studio Quay phim A–B*), giờ mở/đóng cửa (`06:00–22:00`), bước thời gian tối thiểu (`30 phút`), trạng thái (`ACTIVE`, `MAINTENANCE`).
- Khóa lịch bảo trì (Maintenance Block) hiển thị màu xám trên Calendar.

### Module 2: Đặt sân Chống Trùng lịch & Giữ chỗ TTL 10 phút (Core Booking Engine)
- **Bước 1 — Giữ chỗ (`POST /api/bookings/hold`):**
  - Khách kéo chọn khoảng thời gian `[starts_at, ends_at)` trên 1 sân.
  - Hệ thống kiểm tra chồng lấn với mọi booking đang `CONFIRMED` hoặc đang `HOLD` còn hạn (`hold_expires_at > NOW()`).
  - Nếu trống → tạo booking trạng thái `HOLD` với `hold_expires_at = NOW() + 10 phút`.
- **Bước 2 — Thanh toán & Xác nhận (`POST /api/bookings/{id}/confirm`):**
  - Khách bấm "Giả lập thanh toán QR thành công" trước khi hết 10 phút → chuyển `HOLD` → `CONFIRMED` (nếu đã quá hạn thì báo lỗi hết thời gian giữ chỗ).
- **Bước 3 — Tự động nhả chỗ (Auto-Release Job):**
  - Worker chạy định kỳ (mỗi 15–30 giây) tìm các `HOLD` đã quá hạn → chuyển sang `EXPIRED` → kích hoạt kiểm tra **Waitlist** ngay lập tức!

### Module 3: Hàng đợi Waitlist Tự động (Auto-Promote Queue)
- Khi một khung giờ đã kín, khách có thể bấm **"Đăng ký chờ nếu có người hủy"**.
- Khi booking `HOLD` hết hạn hoặc có khách `CANCELLED`:
  1. Worker lấy người đứng đầu danh sách chờ trùng khung giờ đó bằng `SELECT ... FOR UPDATE SKIP LOCKED` (đảm bảo nhiều worker chạy song song không lấy trùng 1 người).
  2. Tự động tạo 1 booking `HOLD` mới (10 phút) hoặc gửi thông báo ưu tiên (`OFFERED`) cho người đó giữ sân.
  3. Nếu người đó bỏ qua sau 10 phút → tự động nhảy sang người xếp hàng tiếp theo!

### Module 4: Bảng giá Động & Voucher chống Race Condition
- **Dynamic Pricing Rules:** Cấu hình quy tắc giá theo loại sân, thứ trong tuần (`MON–FRI` vs `SAT–SUN`), khung giờ (`06:00–11:00`, `11:00–17:00`, `17:00–22:00` giờ vàng).
  - Ví dụ: đặt `16:30–18:30` tự động tách tính `0.5h × 100k + 1.5h × 180k = 320.000 đ` và hiển thị rõ từng dòng (Price Breakdown) trên UI.
- **Voucher / Mã giảm giá giới hạn lượt:**
  - Chống 50 người cùng bấm áp mã chỉ còn 1 suất bằng **Atomic Update** ở DB + ràng buộc `UNIQUE(voucher_id, user_id)` không cho 1 người dùng 2 lần.
  - Nếu booking `HOLD` hết hạn/bị hủy → tự hoàn lại 1 lượt sử dụng cho Voucher.

### Module 5: Dashboard Vận hành & Heatmap Lấp đầy (Analytics)
- **Heatmap Tỷ lệ lấp đầy (Occupancy Rate %):** Biểu đồ nhiệt 7 ngày × 16 khung giờ để chủ sân biết giờ nào vắng (cần tung voucher) và giờ nào quá tải (cần tăng giá giờ vàng).
- **Báo cáo tỷ lệ bỏ cọc (`EXPIRED / Total Holds`)**, doanh thu theo sân, hiệu quả từng mã Voucher.

---

## 4. Thiết kế Cơ sở dữ liệu (MariaDB Schema)

### 4.1. Sơ đồ quan hệ bảng (ERD tóm tắt)

```text
resources (Sân 1..4 / Studio A..B)
  ├──1:N── pricing_rules (day_type, start_time, end_time, price_per_hour)
  ├──1:N── bookings (user_id, starts_at, ends_at, status, hold_expires_at, final_price)
  │            ├──N:1── vouchers (code UNIQUE, max_uses, used_count, discount_type)
  │            └──1:N── booking_price_breakdowns (rule_name, minutes, subtotal)
  └──1:N── waitlist_entries (user_id, desired_start, desired_end, status, priority_at)
```

### 4.2. Các bảng cốt lõi & chiến lược khóa

1. **`resources`**: `id`, `code (UNIQUE)`, `name`, `resource_type`, `open_time`, `close_time`, `status ENUM('ACTIVE','MAINTENANCE')`.
2. **`pricing_rules`**: `id`, `resource_id (FK)`, `rule_name`, `day_type ENUM('WEEKDAY','WEEKEND','HOLIDAY')`, `start_time TIME`, `end_time TIME`, `price_per_hour DECIMAL(12,2)`, `priority INT`.
3. **`bookings`**:
   - `id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY`
   - `booking_code VARCHAR(32) UNIQUE`
   - `resource_id BIGINT UNSIGNED NOT NULL (FK)`
   - `user_id BIGINT UNSIGNED NOT NULL`
   - `starts_at DATETIME NOT NULL`
   - `ends_at DATETIME NOT NULL`
   - `status ENUM('HOLD','CONFIRMED','EXPIRED','CANCELLED') NOT NULL`
   - `hold_expires_at DATETIME NULL`
   - `voucher_id BIGINT UNSIGNED NULL (FK)`
   - `base_price DECIMAL(12,2)`, `discount_amount DECIMAL(12,2)`, `final_price DECIMAL(12,2)`
   - `CHECK (ends_at > starts_at)`
   - **2 Composite Index cực quan trọng:**
     - `INDEX idx_booking_overlap (resource_id, status, starts_at, ends_at)` → tăng tốc check trùng lịch & vẽ Timeline Calendar.
     - `INDEX idx_hold_expiry (status, hold_expires_at)` → giúp Worker quét các `HOLD` hết hạn trong `< 1ms`!
4. **`vouchers`**: `id`, `code VARCHAR(40) UNIQUE`, `discount_type ENUM('PERCENT','FIXED')`, `discount_value DECIMAL(12,2)`, `max_uses INT CHECK (max_uses > 0)`, `used_count INT NOT NULL DEFAULT 0`, `valid_from DATETIME`, `valid_to DATETIME`, `CHECK (used_count <= max_uses)`.
5. **`voucher_usages`**: `id`, `voucher_id (FK)`, `user_id`, `booking_id (FK)`, `UNIQUE (voucher_id, user_id)` *(mỗi người dùng 1 lần)*.
6. **`waitlist_entries`**: `id`, `resource_id (FK)`, `user_id`, `desired_start DATETIME`, `desired_end DATETIME`, `status ENUM('WAITING','OFFERED','BOOKED','EXPIRED','CANCELLED')`, `created_at DATETIME` + `INDEX idx_waitlist_fifo (resource_id, status, created_at, id)`.

### 4.3. Xem trước 3 câu SQL "xương sống" của dự án

**1) Chống Double-Booking (Khóa theo `resource_id` rồi kiểm tra Interval Overlap):**
```sql
START TRANSACTION;

-- Bước 1: Khóa dòng sân (nhỏ gọn, serialize các request đặt CÙNG 1 sân, không ảnh hưởng sân khác!)
SELECT id FROM resources WHERE id = ? AND status = 'ACTIVE' FOR UPDATE;

-- Bước 2: Kiểm tra chồng lấn khoảng thời gian [starts_at, ends_at)
-- Hai khoảng [A, B) và [C, D) chồng nhau KHI VÀ CHỈ KHI: A < D AND B > C
SELECT COUNT(*) AS conflict_count
FROM bookings
WHERE resource_id = ?
  AND (
      status = 'CONFIRMED'
      OR (status = 'HOLD' AND hold_expires_at > NOW())
  )
  AND starts_at < ?   -- new_ends_at
  AND ends_at   > ?;  -- new_starts_at

-- Nếu conflict_count = 0 -> INSERT booking mới trạng thái 'HOLD' -> COMMIT;
-- Nếu conflict_count > 0 -> ROLLBACK và báo sân đã kín (mời vào Waitlist)!
```
> **Bonus độc quyền MariaDB (nâng cao từ Buổi 6):** Bạn còn có thể tách một bảng phụ `active_booking_slots` dùng `PERIOD FOR slot_time (starts_at, ends_at)` + `PRIMARY KEY (resource_id, slot_time WITHOUT OVERLAPS)` để **chính MariaDB ném lỗi `1062`** nếu bất kỳ bug code nào lỡ chèn trùng lịch!

**2) Trừ lượt Voucher an toàn tuyệt đối bằng Atomic Conditional Update:**
```sql
UPDATE vouchers
SET used_count = used_count + 1
WHERE code = ?
  AND NOW() BETWEEN valid_from AND valid_to
  AND used_count < max_uses;
-- Kiểm tra rowsAffected: == 1 là chiếm suất thành công, == 0 là hết mã hoặc hết hạn!
```

**3) Lấy người đứng đầu Waitlist an toàn khi nhiều Worker chạy song song (`SKIP LOCKED`):**
```sql
SELECT id, user_id, desired_start, desired_end
FROM waitlist_entries
WHERE resource_id = ?
  AND status = 'WAITING'
  AND desired_start >= ?
  AND desired_end   <= ?
ORDER BY created_at ASC, id ASC
LIMIT 1
FOR UPDATE SKIP LOCKED;
```

---

## 5. Thiết kế UI (Wireframe 4 màn hình + Cách design trên Excel)

### Màn 1: Timeline Calendar Kéo-Thả nhiều sân (Kiểu Google Calendar / Figma)
```text
+------------------------------------------------------------------------------+
| [SlotBooking Pro]  Lịch đặt sân | Hàng đợi Waitlist | Giá & Voucher | Heatmap |
+------------------------------------------------------------------------------+
| [< Hôm nay: T5, 24/12/2026 >]   [Loại: Pickleball ▾]  [⚡ Test 50 người đặt 1 sân] |
+-------+-------------------+-------------------+-------------------+----------+
| Giờ   | Sân 1 (Trong nhà) | Sân 2 (Trong nhà) | Sân 3 (Ngoài trời)| Ghi chú  |
+-------+-------------------+-------------------+-------------------+----------+
| 16:00 | [Trống - 100k/h]  | [Trống - 100k/h]  | [XÁM: Bảo trì]    | Giờ thường|
| 16:30 | ╔═══════════════╗ | [Trống - 100k/h]  | [XÁM: Bảo trì]    |          |
| 17:00 | ║ ĐANG KÉO CHỌN ║ | ╔═══════════════╗ | [Trống - 160k/h]  | 🔥 GIỜ   |
| 17:30 | ║  16:30-18:30  ║ | ║ ĐÃ ĐẶT (An)   ║ | ╔═══════════════╗ |    VÀNG  |
| 18:00 | ╚═══════════════╝ | ║  17:00-18:30  ║ | ║ GIỮ CHỖ 07:42 ║ |          |
| 18:30 | [Trống - 180k/h]  | ╚═══════════════╝ | ╚═══════════════╝ |          |
| 19:00 | [Trống - 180k/h]  | [🔔 2 người chờ]  | [Trống - 160k/h]  |          |
+-------+-------------------+-------------------+-------------------+----------+
| * Kéo chuột trên ô trống để đặt; click vào ô đã kín để bấm "Vào hàng đợi Waitlist" |
+------------------------------------------------------------------------------+
```

### Màn 2: Checkout Drawer — Dynamic Pricing Breakdown + Countdown 10:00 + Voucher
```text
+--------------------------------------------------+
| XÁC NHẬN ĐẶT SÂN #BK-8821                        |
| ⏱️ Đang giữ sân cho bạn: [ 09:48 ]                |
+--------------------------------------------------+
| Sân: Sân 1 (Trong nhà)                           |
| Thời gian: 24/12/2026 | 16:30 -> 18:30 (2 giờ)   |
+--------------------------------------------------+
| CHI TIẾT GIÁ ĐỘNG (Dynamic Pricing):             |
|  • 16:30 - 17:00 (Giờ thường 100k/h) :   50.000đ |
|  • 17:00 - 18:30 (Giờ vàng   180k/h) :  270.000đ |
|  Tạm tính                            :  320.000đ |
|                                                  |
| Mã giảm giá: [ GIAM50K      ] [Áp dụng]          |
|  (Còn 3/10 suất — trừ -50.000đ ✅)               |
+--------------------------------------------------+
| TỔNG THANH TOÁN                      :  270.000đ |
|                                                  |
| [✅ Thanh toán ngay]       [Hủy & Nhả sân ngay]   |
+--------------------------------------------------+
```

### Màn 3: Waitlist & Auto-Release Monitor (Xem hàng đợi nhảy realtime)
```text
+------------------------------------------------------------------------------+
| HÀNG ĐỢI WAITLIST & AUTO-RELEASE MONITOR                                     |
+------------------------------------------------------------------------------+
| ĐANG GIỮ CHỖ TẠM (HOLD):                                                     |
|  • #BK-8820 | Sân 3 | 17:30-18:30 | Còn 00:12 giây -> [⚡ Ép hết hạn test ngay]|
+------------------------------------------------------------------------------+
| HÀNG ĐỢI SÂN 3 (17:30 - 18:30):                                              |
|  #1 | Trần Thị Bình   | Đăng ký lúc 17:02:11 | Trạng thái: [WAITING]         |
|  #2 | Lê Hoàng Cường  | Đăng ký lúc 17:05:40 | Trạng thái: [WAITING]         |
|  --> Khi #BK-8820 về 00:00: tự chuyển EXPIRED và đẩy #1 Bình lên OFFERED!    |
+------------------------------------------------------------------------------+
```

### Màn 4: Dashboard Heatmap Tỷ lệ Lấp đầy (Occupancy Analytics)
```text
+------------------------------------------------------------------------------+
| TỶ LỆ LẤP ĐẦY SÂN THEO KHUNG GIỜ (30 NGÀY QUA)                               |
| Khung giờ |  T2  |  T3  |  T4  |  T5  |  T6  |  T7  |  CN  |                 |
| 06h - 11h | 35%  | 30%  | 40%  | 35%  | 45%  | 85%  | 90%  |                 |
| 11h - 17h | 20%  | 18%  | 22%  | 25%  | 30%  | 70%  | 75%  | <-- Nên giảm giá|
| 17h - 22h | 92%  | 95%  | 96%  | 94%  | 98%  | 100% | 95%  | <-- Giờ vàng 🔥 |
+------------------------------------------------------------------------------+
```

### 5.1. Hướng dẫn thiết kế / prototype nhanh trên Excel (`SlotBooking_Prototype.xlsx`)

Giao diện lịch theo cột giờ của Dự án 3 là **hợp thiết kế trên Excel nhất trong cả 3 dự án**! Bạn có thể dựng nhanh 1 workbook **5 sheet**:

| Sheet | Mục đích | Cách dựng nhanh trên Excel |
| --- | --- | --- |
| `01_Timeline_UI` | Thiết kế thẳng màn hình Calendar (Màn 1) | Hàng = các mốc `06:00, 06:30, ..., 22:00`; Cột = `Sân 1`, `Sân 2`, `Sân 3`, `Sân 4`; Merge ô + tô màu Xanh (`CONFIRMED`), Vàng (`HOLD`), Xám (`Bảo trì`) để hình dung UI cực nhanh |
| `02_Pricing_Rules` | Bảng cấu hình giá động | `resource`, `day_type`, `start_time`, `end_time`, `price_per_hour` |
| `03_Bookings` | Dữ liệu đơn đặt + công thức test overlap | `booking_id`, `resource`, `starts_at`, `ends_at`, `status`, `hold_expires_at`, `voucher`, `final_price` — thêm cột `is_overlap` dùng `COUNTIFS` kiểm tra trùng lịch! |
| `04_Waitlist_Vouchers` | Theo dõi hàng đợi FIFO & lượt mã giảm giá | Bảng Waitlist xếp theo `created_at` + Bảng Voucher (`max_uses`, `used_count`, `remaining (=max-used)`) |
| `05_Heatmap_Dashboard` | Bảng Pivot / Conditional Formatting Color Scale | Ma trận `Khung giờ × Thứ trong tuần` tô dải màu Xanh → Vàng → Đỏ theo % lấp đầy |

---

## 6. Lộ trình vừa học vừa làm (Gắn vào `ROADMAP.md`)

- **Chặng 1 (Bài 1–6):** Tạo DB `slot_booking_db` trên MariaDB Docker, thiết kế 6 bảng ở Mục 4, thực hành luôn tính năng độc quyền `PERIOD FOR ... WITHOUT OVERLAPS` của MariaDB 11.4 để xem DB tự chặn trùng giờ như thế nào.
- **Chặng 2 (Bài 7–10):**
  - Bơm 300.000 dòng lịch sử đặt sân (`seq_1_to_300000`) → benchmark tốc độ truy vấn lịch trống và Heatmap trước/sau khi đánh `idx_booking_overlap`.
  - Mở 2 Terminal tái hiện lỗi **Double-Booking** & **lố lượt Voucher** khi không lock → sửa triệt để bằng `FOR UPDATE` và Atomic Update.
- **Chặng 3 (Bài 12–15):** Dựng Spring Boot + Flyway + `BookingService` (`HOLD` 10 phút), `PricingService` (tách khung giờ), `WaitlistWorker` (`@Scheduled` + `SKIP LOCKED`).
- **Chặng 4 (Bài 16):** Viết Concurrency Test bắn **100 thread cùng đặt 1 khung giờ & cùng giành 10 mã voucher** → assert đúng **1 booking thành công** và **tối đa 10 lượt voucher**, không bao giờ có 2 booking chồng giờ!
- **Chặng 5 (Frontend):** Làm Timeline Calendar kéo-thả mượt mà (drag-to-book + countdown 10 phút + nút Stress Test 50 request).

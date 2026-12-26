# Dự án 2: TimeBank & Circular Barter Engine
> **Ngân hàng thời gian & Hệ thống ghép kèo trao đổi kỹ năng vòng tròn chuẩn sổ cái Fintech**
>
> *Tài liệu thiết kế tổng quan: Kiến trúc, Chức năng, Database Schema, UI/Wireframe (kèm mẫu thiết kế trên Excel) và Lộ trình triển khai kết hợp học MariaDB + Spring Boot.*

---

## 1. Tại sao dự án này cực kỳ "ăn điểm" cho Backend & Fintech mindset?

Nếu Dự án 1 rèn tư duy **ERP / Kho vận / BOM**, thì Dự án 2 rèn thẳng tư duy **Fintech & Graph Algorithm trong SQL**. Thay vì lưu một cột `balance` rồi cộng trừ tùy tiện (rất dễ lệch tiền, mất vết khi có tranh chấp), bạn sẽ xây dựng một **Sổ cái kế toán kép bất biến (Immutable Double-Entry Ledger)** kết hợp thuật toán **tìm vòng tròn trao đổi kỹ năng (`A -> B -> C -> A`)** ngay trong MariaDB:

| Bài toán thực tế trong TimeBank / Barter | Kỹ thuật MariaDB & Backend tương ứng |
| --- | --- |
| A cần học *React* (B dạy được), B cần *Thiết kế Figma* (C làm được), C cần *Review CV tiếng Anh* (A làm được) → ghép thành vòng `A -> B -> C -> A` mà không cần ai bỏ tiền mặt | **Recursive CTE (`WITH RECURSIVE`)** duyệt đồ thị có hướng tìm chu trình (Graph Cycle Detection) & chống lặp vô hạn |
| Người dùng chuyển 2 giờ tín dụng (Time Credit) cho nhau — tuyệt đối không được "đẻ thêm tiền" hoặc "bốc hơi tiền" dù hệ thống crash giữa chừng | **Double-Entry Ledger** (mọi giao dịch luôn có tổng `DEBIT` = `CREDIT`, tổng toàn hệ thống luôn = `0`) + **ACID Transaction** |
| A chốt thuê B dạy 2 tiếng: phải "khóa tạm" 2 credit của A ở trung gian (Escrow); B dạy xong A xác nhận thì tiền mới chảy sang B; nếu tranh chấp thì Admin phán xử; quá 48h không bấm gì thì tự giải ngân | **Escrow State Machine** (`HELD -> RELEASED / REFUNDED / DISPUTED`) + Scheduler / MariaDB Event |
| Người dùng bấm nút "Chuyển Credit" 2 lần liên tiếp (mạng lag) hoặc A chuyển B cùng lúc B chuyển A | **Idempotency-Key (`UNIQUE`)** + **Pessimistic Lock (`SELECT ... FOR UPDATE`)** khóa theo `account_id ASC` chống **Deadlock** |
| Hiển thị sao kê biến động số dư sau từng giao dịch giống app ngân hàng | **Window Functions (`SUM() OVER (PARTITION BY ... ORDER BY ...)`)** tính Running Balance & **Keyset Pagination** |

---

## 2. Kiến trúc hệ thống & Tech Stack

```text
+-----------------------------------------------------------------------+
|  FRONTEND (React / Next.js hoặc Vue)                                  |
|  - Mạng lưới Ghép kèo vòng tròn (Interactive Graph UI: React Flow /   |
|    Cytoscape / D3)                                                    |
|  - Chợ Kỹ năng (Offer / Need) & Chốt kèo Escrow                       |
|  - Ví Time Credit & Sao kê Sổ cái realtime                            |
|  - Màn Audit Sổ cái & Demo Stress Test (Click đúp / Chuyển chéo A↔B)  |
+-----------------------------------+-----------------------------------+
                                    | REST API + Idempotency-Key Header
                                    v
+-----------------------------------------------------------------------+
|  BACKEND (Java 21 + Spring Boot 3.x)                                  |
|  - LedgerService (Double-Entry bất biến, không bao giờ UPDATE dòng cũ)|
|  - EscrowService (State Machine + Scheduled Auto-Release)             |
|  - BarterMatcherService (Gọi Recursive CTE tìm vòng 2–4 người)        |
|  - Flyway Migration + Testcontainers + Concurrency Test               |
+-----------------------------------+-----------------------------------+
                                    | JDBC (HikariCP)
                                    v
+-----------------------------------------------------------------------+
|  DATABASE (MariaDB 11.4 trong Docker Compose)                         |
|  - InnoDB (REPEATABLE READ, Row Lock, CHECK / UNIQUE Constraints)     |
|  - Recursive CTE (Graph Cycle), Window Functions, Composite Index     |
+-----------------------------------------------------------------------+
```

---

## 3. Danh sách chức năng chi tiết (5 Module)

### Module 1: Hồ sơ Thành viên & Chợ Kỹ năng (Skills Offer / Want)
- Mỗi user đăng ký có ví Time Credit (tặng sẵn credit khởi đầu trích từ ví `SYSTEM_MINT` để sổ cái luôn cân bằng = 0).
- User khai báo:
  - **Kỹ năng cung cấp (`OFFER`):** Ví dụ *"Code Review React — 1 credit/giờ"*.
  - **Kỹ năng đang cần (`WANT`):** Ví dụ *"Thiết kế UI Figma"*, *"Luyện nói IELTS"*.
- Tìm kiếm & lọc theo danh mục kỹ năng, mức credit/giờ, đánh giá uy tín.

### Module 2: Công cụ Ghép kèo Vòng tròn (Circular Barter Matcher)
- **Ghép 2 chiều (Direct Swap):** `A <-> B` (A có thứ B cần, B có thứ A cần).
- **Ghép vòng tròn 3–4 người (Multi-hop Cycle):** `A -> B -> C -> A` (A làm cho B, B làm cho C, C làm cho A — giải quyết bài toán *"trùng hợp nhu cầu"* mà trao đổi tay đôi không khớp được!).
- Người dùng bấm **"Tìm vòng ghép cho tôi"** → hệ thống chạy `WITH RECURSIVE` trả về các vòng khả thi, kèm nút gửi lời mời xác nhận đồng thuận tới các thành viên trong vòng.
- Khi cả vòng cùng `ACCEPT`, hệ thống tự động tạo bộ kèo Escrow tương ứng cho từng cạnh trong vòng.

### Module 3: Ví Time Credit & Sổ cái Kế toán kép (Double-Entry Ledger)
- Hệ thống có 3 loại tài khoản (`accounts`):
  - `USER_WALLET`: Ví của từng thành viên (số dư không được âm).
  - `ESCROW_HOLD`: Tài khoản trung gian giữ tiền cho các kèo đang thực hiện.
  - `SYSTEM_MINT`: Tài khoản phát hành credit ban đầu (cho phép âm để tổng mọi tài khoản trong toàn hệ thống luôn = `0`).
- **Nguyên tắc vàng (Immutable Ledger):**
  - Không bao giờ sửa hoặc xóa dòng trong bảng `ledger_entries`. Muốn hoàn tiền thì ghi thêm bút toán đảo ngược (*Reversal*).
  - Mỗi `ledger_transaction` gồm tối thiểu 2 dòng (`DEBIT` âm ở ví gửi, `CREDIT` dương ở ví nhận) có tổng `SUM(amount) = 0`.
  - Mọi API ghi nhận giao dịch bắt buộc gửi `idempotency_key` để chống gửi trùng khi mạng chập chờn.

### Module 4: Luồng Escrow & Xử lý Tranh chấp (Escrow State Machine)
- Vòng đời 1 kèo trao đổi (`escrow_contracts`):
  1. `PENDING_ACCEPT` → Người nhận đồng ý làm → khóa credit từ ví người thuê vào `ESCROW_HOLD` → chuyển sang `LOCKED`.
  2. `LOCKED` → Người thực hiện bấm "Đã hoàn thành buổi học/task" → chuyển sang `DELIVERED` (đặt `auto_release_at = NOW() + 48h`).
  3. `DELIVERED` →
     - Người thuê bấm **Xác nhận OK** (hoặc quá 48h hệ thống tự chạy) → giải ngân từ `ESCROW_HOLD` sang ví người thực hiện → `RELEASED`.
     - Người thuê bấm **Khiếu nại** → chuyển sang `DISPUTED` → Admin xem bằng chứng và quyết định `RELEASED` (trả người làm) hoặc `REFUNDED` (hoàn ví người thuê).

### Module 5: Kiểm toán Sổ cái & Thống kê (Audit & Analytics)
- **Nút "Kiểm toán toàn hệ thống" (Invariant Check):** Chạy 1 câu SQL kiểm tra:
  1. Tổng mọi bút toán trong `ledger_entries` có đúng bằng `0` không?
  2. Số dư cached `accounts.balance` có khớp 100% với `SUM(ledger_entries.amount)` không?
- **Sao kê tài khoản (Running Balance):** Xem lịch sử tăng/giảm số dư từng thời điểm bằng `SUM() OVER`.
- **Xếp hạng thành viên đóng góp nhiều giờ nhất** (`DENSE_RANK`) & tỷ lệ hoàn thành kèo đúng hạn.

---

## 4. Thiết kế Cơ sở dữ liệu (MariaDB Schema)

### 4.1. Sơ đồ quan hệ bảng (ERD tóm tắt)

```text
users
  ├──1:1── accounts (USER_WALLET / ESCROW_HOLD / SYSTEM_MINT, balance, version)
  ├──1:N── user_skills (skill_id, direction: OFFER / WANT, hourly_rate)
  │            └──> skills (id, name, category)
  └──1:N── escrow_contracts (payer_id, payee_id, amount, status, auto_release_at)
               └──> ledger_transactions (idempotency_key UNIQUE, ref_type, ref_id)
                        └──1:N── ledger_entries (account_id, amount +/-, entry_type, created_at)
```

### 4.2. Các bảng cốt lõi

1. **`users`**: `id`, `username (UNIQUE)`, `email (UNIQUE)`, `full_name`, `reputation_score DECIMAL(3,2)`, `created_at`.
2. **`skills`** & **`user_skills`**:
   - `skills(id, name UNIQUE, category)`
   - `user_skills(id, user_id FK, skill_id FK, direction ENUM('OFFER','WANT'), rate_credits DECIMAL(10,2), UNIQUE(user_id, skill_id, direction))`
   - **Index tối ưu tìm ghép kèo:** `INDEX idx_skill_dir (skill_id, direction, user_id)`.
3. **`accounts`**: `id`, `owner_user_id (NULL cho tài khoản hệ thống)`, `account_type ENUM('USER_WALLET','ESCROW_HOLD','SYSTEM_MINT')`, `balance DECIMAL(14,2) NOT NULL DEFAULT 0`, `allow_negative BOOLEAN DEFAULT FALSE`, `version INT NOT NULL DEFAULT 0`, `CHECK (allow_negative = TRUE OR balance >= 0)`.
4. **`ledger_transactions`**: `id`, `tx_code (UNIQUE)`, `idempotency_key VARCHAR(100) UNIQUE NOT NULL`, `tx_type ENUM('MINT','ESCROW_LOCK','ESCROW_RELEASE','ESCROW_REFUND','DIRECT_TRANSFER')`, `ref_id BIGINT`, `description`, `created_at DATETIME`.
5. **`ledger_entries`** *(bảng bất biến - chỉ INSERT, cấm UPDATE/DELETE)*:
   - `id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY`
   - `transaction_id BIGINT UNSIGNED NOT NULL (FK)`
   - `account_id BIGINT UNSIGNED NOT NULL (FK)`
   - `amount DECIMAL(14,2) NOT NULL CHECK (amount <> 0)` *(âm = DEBIT, dương = CREDIT)*
   - `created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP`
   - **Composite Index:** `INDEX idx_acc_time (account_id, created_at, id)` → tối ưu tuyệt đối cho trang Sao kê (Keyset Pagination + Running Balance).
6. **`escrow_contracts`**: `id`, `cycle_group_id (NULL nếu kèo đơn)`, `payer_id`, `payee_id`, `skill_id`, `credit_amount DECIMAL(14,2) CHECK (credit_amount > 0)`, `status ENUM('PENDING','LOCKED','DELIVERED','RELEASED','DISPUTED','REFUNDED','CANCELLED')`, `auto_release_at DATETIME`, `created_at`, `updated_at`.

### 4.3. Xem trước 2 câu SQL "xương sống" của dự án

**1) Tìm vòng tròn trao đổi kỹ năng 3 người (`A -> B -> C -> A`) bằng `WITH RECURSIVE`:**
```sql
-- Cạnh có hướng: u_from CẦN kỹ năng mà u_to CUNG CẤP
WITH RECURSIVE barter_edges AS (
    SELECT DISTINCT
        w.user_id AS from_user,
        o.user_id AS to_user,
        w.skill_id
    FROM user_skills w
    JOIN user_skills o
      ON w.skill_id = o.skill_id
     AND w.direction = 'WANT'
     AND o.direction = 'OFFER'
     AND w.user_id <> o.user_id
),
cycle_search AS (
    -- Anchor: bắt đầu từ user đang đăng nhập (ví dụ user_id = 1)
    SELECT
        e.from_user AS start_user,
        e.to_user AS current_user,
        CAST(CONCAT(e.from_user, '->', e.to_user) AS CHAR(200)) AS user_path,
        CAST(e.skill_id AS CHAR(200)) AS skill_path,
        1 AS depth
    FROM barter_edges e
    WHERE e.from_user = 1

    UNION ALL

    -- Recursive: đi tiếp tối đa 3-4 bước, tránh đi lại node trung gian
    SELECT
        cs.start_user,
        e.to_user,
        CONCAT(cs.user_path, '->', e.to_user),
        CONCAT(cs.skill_path, ',', e.skill_id),
        cs.depth + 1
    FROM cycle_search cs
    JOIN barter_edges e ON e.from_user = cs.current_user
    WHERE cs.depth < 3
      AND cs.current_user <> cs.start_user
      AND (
          e.to_user = cs.start_user
          OR LOCATE(CONCAT('->', e.to_user, '->'), CONCAT('->', cs.user_path, '->')) = 0
      )
)
SELECT user_path, skill_path, depth
FROM cycle_search
WHERE current_user = start_user
  AND depth >= 2; -- depth = 2 là swap 2 người, depth = 3 là vòng 3 người!
```

**2) Sao kê Running Balance chuẩn ngân hàng & Kiểm toán tổng sổ cái = 0:**
```sql
-- Sao kê số dư chạy sau từng giao dịch của 1 ví
SELECT
    le.id,
    lt.tx_code,
    lt.tx_type,
    le.amount,
    SUM(le.amount) OVER (
        PARTITION BY le.account_id
        ORDER BY le.created_at ASC, le.id ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_balance,
    le.created_at
FROM ledger_entries le
JOIN ledger_transactions lt ON lt.id = le.transaction_id
WHERE le.account_id = ?
ORDER BY le.created_at DESC, le.id DESC;

-- Câu kiểm toán hệ thống (bắt buộc luôn trả về 0.00!)
SELECT SUM(amount) AS system_ledger_imbalance FROM ledger_entries;
```

---

## 5. Thiết kế UI (Wireframe 4 màn hình + Cách design trên Excel)

### Màn 1: Sơ đồ Ghép kèo Vòng tròn (Circular Barter Graph UI — điểm nhấn portfolio!)
```text
+------------------------------------------------------------------------------+
| [TimeBank Engine]   Ghép kèo vòng tròn | Chợ kỹ năng | Kèo Escrow | Sổ cái |
+------------------------------------------------------------------------------+
| Bạn đang cung cấp: [React/TS]    Bạn đang cần: [Figma UI]   [🔍 Tìm vòng ghép] |
+------------------------------------------------------------------------------+
| SƠ ĐỒ VÒNG TRAO ĐỔI TÌM THẤY (Vòng #1 - 3 người - 0đ tiền mặt)               |
|                                                                              |
|                    [ 👤 Bạn (An) ]                                           |
|                     /            ▲                                           |
|      dạy React (2h)/              \ dạy IELTS (2h)                           |
|                   ▼                \                                         |
|         [ 👤 Bình ] -------------> [ 👤 Cường ]                               |
|                    làm Figma (2h)                                            |
|                                                                              |
|  [✅ Chấp nhận tham gia vòng này]   [Xem chi tiết 3 kèo Escrow sẽ tạo]        |
+------------------------------------------------------------------------------+
```

### Màn 2: Quản lý Kèo & Trạng thái Escrow (State Machine Timeline)
```text
+------------------------------------------------------------------------------+
| KÈO ESCROW #ESC-204: Bình thiết kế Figma cho An (2.0 Time Credits)           |
+------------------------------------------------------------------------------+
|  [● PENDING] ──► [● LOCKED (2.0 Cr giữ ở Escrow)] ──► [◉ DELIVERED] ──► [○ RELEASED] |
|                                                        Tự giải ngân sau: 41h |
+------------------------------------------------------------------------------+
| Bên thuê: Nguyễn Văn An   | Bên làm: Trần Thị Bình   | Mã khóa: TX-9901      |
| Ghi chú bàn giao: "Đã gửi link Figma 4 màn hình Dashboard + Component Kit"   |
|                                                                              |
|   [✅ Xác nhận & Giải ngân cho Bình]     [⚠️ Mở tranh chấp (Dispute)]         |
+------------------------------------------------------------------------------+
```

### Màn 3: Ví & Sao kê Sổ cái Kế toán kép (Ledger Statement)
```text
+------------------------------------------------------------------------------+
| VÍ CỦA BẠN:  8.50 Credits    | Đang giữ trong Escrow: 2.00 Credits           |
| Tổng sổ cái toàn hệ thống:   | [✅ 0.00 (Cân bằng tuyệt đối)]                 |
+---------+--------------------+------------+------------+------------+--------+
| Thời gian| Mã GD / Loại      | Mô tả      | Biến động  | Số dư sau  | Ref    |
+---------+--------------------+------------+------------+------------+--------+
| 20:15   | TX-9902 RELEASE    | Dạy React  | +2.00 Cr   | 8.50 Cr    | ESC-199|
| 18:00   | TX-9901 ESCROW_LOCK| Thuê Figma | -2.00 Cr   | 6.50 Cr    | ESC-204|
| 09:00   | TX-9800 MINT       | Quà mở ví  | +8.50 Cr   | 8.50 Cr    | INIT   |
+---------+--------------------+------------+------------+------------+--------+
```

### Màn 4: Phòng Lab Stress Test Fintech (Demo Idempotency & Deadlock)
```text
+------------------------------------------------------------------------------+
| FINTECH CONCURRENCY LAB (Tự kiểm chứng Backend + MariaDB)                    |
+--------------------------------------+---------------------------------------+
| TEST 1: CHỐNG CLICK ĐÚP (Idempotency)| TEST 2: CHUYỂN CHÉO A↔B (Deadlock)    |
| Gửi 10 request cùng 1 IdempotencyKey | 20 thread A->B và 20 thread B->A cùng |
| [⚡ Bắn 10 request trùng]             | lúc trong 1 giây                      |
| Kết quả:                             | [⚡ Chạy Deadlock Stress Test]         |
|  • 1 lần ghi sổ cái thật             | Kết quả:                              |
|  • 9 lần trả lại kết quả cũ (200 OK) |  • 0 lỗi ERROR 1213 Deadlock          |
|  • Tổng hệ thống vẫn = 0.00 ✅        |  • Tổng A + B không đổi 1 xu ✅        |
+--------------------------------------+---------------------------------------+
```

### 5.1. Hướng dẫn thiết kế / prototype nhanh trên Excel (`TimeBank_Prototype.xlsx`)

Tạo 1 file Excel **5 sheet** để vừa dựng wireframe vừa kiểm thử sổ cái kép bằng tay:

| Sheet | Mục đích | Cột & công thức kiểm chứng |
| --- | --- | --- |
| `01_Users_Skills` | Danh sách user & kỹ năng `OFFER`/`WANT` | `user_id`, `name`, `offer_skill`, `want_skill`, `rate_cr` |
| `02_Barter_Cycles` | Tự nối tay các vòng `A->B->C->A` để đối chiếu SQL Recursive CTE | `cycle_id`, `step_1`, `step_2`, `step_3`, `status` |
| `03_Escrow_Orders` | Bảng theo dõi trạng thái Escrow | `escrow_id`, `payer`, `payee`, `credits`, `status`, `auto_release_at` |
| `04_Double_Entry_Ledger` | Sổ cái bất biến (mỗi GD 2 dòng) | `tx_id`, `account`, `debit`, `credit`, `net (=credit-debit)` — **ô tổng đáy cột `net` dùng `=SUM(...)` phải luôn = `0`!** |
| `05_Account_Balances` | Bảng cân đối tự tính bằng `SUMIF` từ sheet 04 | `account`, `balance (=SUMIF(Ledger!B:B, A2, Ledger!E:E))` |

---

## 6. Lộ trình vừa học vừa làm (Gắn vào `ROADMAP.md`)

- **Chặng 1 (Bài 1–6):** Tạo DB `timebank_db` trên MariaDB Docker, thiết kế 6 bảng trên, chèn 10 user có đồ thị kỹ năng tạo được ít nhất 2 vòng tròn 3 người → chạy `WITH RECURSIVE` tìm đúng vòng + chạy `SUM() OVER` tính Running Balance.
- **Chặng 2 (Bài 7–10):** Mở 2 Terminal tái hiện **Deadlock** khi A chuyển B đồng thời B chuyển A (không sắp xếp thứ tự khóa) → sửa bằng quy tắc khóa `WHERE id IN (acc1, acc2) ORDER BY id ASC FOR UPDATE`.
- **Chặng 3 (Bài 12–15):** Dựng Spring Boot + Flyway + `LedgerService` (`@Transactional`, `Idempotency-Key`, Escrow State Machine + `@Scheduled` auto-release).
- **Chặng 4 (Bài 16):** Viết Concurrency Test bắn 50 thread chuyển tiền chéo + click đúp → assert `SUM(ledger_entries.amount) == 0` và không có ví user nào âm.
- **Chặng 5 (Frontend):** Vẽ đồ thị vòng tròn bằng React Flow / Cytoscape + Màn Sao kê & Stress Test Lab.

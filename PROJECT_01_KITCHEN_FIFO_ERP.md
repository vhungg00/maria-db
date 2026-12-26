# Dự án 1: Kitchen FIFO & Recipe BOM ERP
> **Kho bếp F&B theo lô FIFO/FEFO & Tính giá vốn công thức đa tầng (Multi-level BOM)**
>
> *Tài liệu thiết kế tổng quan: Kiến trúc, Chức năng, Database Schema, UI/Wireframe (kèm mẫu thiết kế trên Excel) và Lộ trình triển khai kết hợp học MariaDB + Spring Boot.*

---

## 1. Tại sao làm dự án này thay vì học lý thuyết chay?

Học SQL thuần trên 5 bảng mẫu dễ bị chán vì không thấy "nỗi đau" thật. Bài toán **Kho bếp F&B** giải quyết trực tiếp những vấn đề hóc búa ngoài đời thực, đồng thời **ép bạn dùng toàn bộ kiến thức ăn tiền nhất** trong [ROADMAP.md](ROADMAP.md):

| Bài toán thực tế ở quán ăn / chuỗi F&B | Kỹ thuật MariaDB & Backend tương ứng |
| --- | --- |
| 1 ổ *Bánh mì đặc biệt* gồm *Sốt Pate* (làm từ gan + bơ) và *Thịt xá xíu* (làm từ ba chỉ + mật ong) → bán 10 ổ phải biết cần bao nhiêu gram nguyên liệu gốc | **Recursive CTE (`WITH RECURSIVE`)** bung công thức đa tầng (BOM) |
| Cùng là *Thịt ba chỉ*, lô nhập hôm qua giá `120k/kg` (còn 2kg), lô hôm nay giá `135k/kg` (còn 10kg). Bán hết 3kg thì giá vốn phải tính đúng `2×120k + 1×135k` và trừ đúng lô cũ/hạn gần nhất trước | Thuật toán **FIFO / FEFO** + Bảng phân bổ lô (`order_batch_allocations`) |
| Giờ cao điểm trưa, 3 máy POS cùng bấm bán 50 ổ bánh mì cùng lúc → không được phép để tồn kho âm hoặc trừ đúp cùng 1 lô | **Transaction + Pessimistic Lock (`SELECT ... FOR UPDATE`)** + khóa theo thứ tự cố định chống **Deadlock** |
| Chủ quán muốn biết: món nào lời nhất? Giá nhập thịt tháng này tăng bao nhiêu % so với lô trước? Lô nào sắp hết hạn trong 3 ngày? Thất thoát kho thực tế vs lý thuyết? | **Window Functions (`LAG`, `SUM() OVER`, `DENSE_RANK`)** + **Composite Index** + **`EXPLAIN ANALYZE`** |
| Phải đảm bảo chạy thật không bug khi có 50 request đồng thời | **Spring Boot + Flyway Migration + Testcontainers + Concurrency Test** |

---

## 2. Kiến trúc hệ thống & Tech Stack

```text
+-----------------------------------------------------------------------+
|  FRONTEND (React / Next.js hoặc Vue — repo tách riêng)                  |
|  - Dashboard Cảnh báo & Lợi nhuận                                     |
|  - Kho theo Lô (DataGrid kiểu Excel) + 2D Kho Bếp Spatial Map (Canvas)|
|  - Visual Recipe BOM Node-Graph Editor (Figma / n8n style Canvas)     |
|  - Màn POS giả lập + Live Concurrency FIFO Visualizer (Canvas 60fps)  |
+-----------------------------------+-----------------------------------+
                                    | REST API (JSON)
                                    v
+-----------------------------------------------------------------------+
|  BACKEND (Java 21 + Spring Boot 3.x)                                  |
|  - Flyway Migration (quản lý schema chuẩn production)                 |
|  - Spring Data JPA (CRUD đơn giản) + JdbcClient / Native SQL (BOM,    |
|    FIFO, Window Functions báo cáo để làm chủ SQL, tránh N+1)          |
|  - @Transactional + Locking + Idempotency-Key chống bấm đúp POS       |
+-----------------------------------+-----------------------------------+
                                    | JDBC (HikariCP)
                                    v
+-----------------------------------------------------------------------+
|  DATABASE (MariaDB 11.4 chạy trong Docker Compose hiện tại)           |
|  - InnoDB Engine (ACID, Row-level Locking, MVCC)                      |
|  - Recursive CTE, Window Functions, Composite Index, Check Constraint |
+-----------------------------------------------------------------------+
```

---

## 3. Danh sách chức năng chi tiết (5 Module)

### Module 1: Quản lý Danh mục Nguyên liệu & Định mức
- CRUD nguyên liệu gốc (Thịt ba chỉ, Gan heo, Bơ, Vỏ bánh mì...) và bán thành phẩm (Sốt pate, Thịt xá xíu).
- Phân loại rõ 3 nhóm item:
  - `RAW` (nguyên liệu nhập kho — có lô FIFO)
  - `SEMI` (bán thành phẩm chế biến trung gian — có công thức riêng)
  - `FINISHED` (món bán trên menu POS — có giá bán & công thức)
- Đơn vị chuẩn lưu kho (ví dụ: `g`, `ml`, `cai`) + ngưỡng cảnh báo tồn kho thấp (`min_stock_alert`).

### Module 2: Quản lý Kho theo Lô (Inventory Batches — FIFO / FEFO)
- **Nhập kho (Stock In):** Mỗi lần nhập tạo 1 **Lô (Batch)** mới với: mã lô, nguyên liệu, số lượng nhập ban đầu (`initial_qty`), số lượng còn lại (`remaining_qty`), đơn giá nhập (`unit_cost`), ngày nhập (`received_at`), hạn sử dụng (`expiry_date`), nhà cung cấp.
- **Chiến lược xuất kho:**
  - **FEFO** (*First Expired, First Out*): Ưu tiên trừ lô sắp hết hạn trước (`ORDER BY expiry_date ASC, received_at ASC, id ASC`) — chuẩn F&B thực tế.
  - **FIFO** (*First In, First Out*): Khi không có hạn sử dụng, ưu tiên lô nhập trước.
- **Xuất hủy / Hỏng / Hết hạn (Wastage / Disposal):** Ghi nhận hủy lô quá hạn, tính vào chi phí thất thoát.
- **Kiểm kê cuối ngày (Stocktake Adjustment):** Nhập tồn thực tế cuối ngày → hệ thống tự so sánh với tồn sổ sách (Theoretical vs Actual) để ra tỷ lệ thất thoát bếp.
- **Thẻ kho bất biến (Stock Ledger / Movements):** Mọi biến động (`IN`, `OUT_SALE`, `OUT_WASTE`, `ADJUST`) đều ghi log không xóa sửa.

### Module 3: Công thức đa tầng (Multi-level Recipe BOM)
- Tạo công thức cho `SEMI` và `FINISHED`, cho phép lồng nhiều tầng (ví dụ: `Bánh mì đặc biệt` → `Sốt Pate` → `Gan heo` + `Bơ`).
- Hỗ trợ **hệ số hao hụt sơ chế (`waste_rate_pct`)** hoặc tỷ lệ thành phẩm: ví dụ cần `100g` thịt sống để có `80g` thịt chín.
- **Chống vòng lặp vô hạn (Cycle Prevention):** Không cho phép A chứa B rồi B lại chứa A.
- **Tính giá vốn chuẩn (Standard Cost) & Giá vốn thực tế (FIFO COGS):** Tự động tính tổng giá vốn 1 phần ăn và **Food Cost %** (`Giá vốn / Giá bán × 100%`) → cảnh báo đỏ nếu Food Cost > 35%.

### Module 4: Bán hàng POS & Trừ kho tự động (Core Engine)
- Nhận đơn hàng từ POS (kèm `idempotency_key` chống nhấn đúp tạo 2 đơn).
- Luồng xử lý bên trong **1 Transaction duy nhất**:
  1. Bung toàn bộ danh sách món trong đơn thành tổng lượng **nguyên liệu gốc (`RAW`)** cần dùng bằng **Recursive CTE**.
  2. Sắp xếp danh sách `ingredient_id` tăng dần (**quy tắc vàng chống Deadlock**).
  3. Khóa các lô còn hàng (`remaining_qty > 0` và chưa hết hạn) bằng `SELECT ... FOR UPDATE`.
  4. Kiểm tra đủ tổng tồn kho không → nếu thiếu thì `ROLLBACK` và trả rõ thiếu nguyên liệu nào, thiếu bao nhiêu.
  5. Chạy vòng lặp trừ dần từng lô theo thứ tự FEFO/FIFO → cập nhật `remaining_qty`, ghi vào `order_batch_allocations` (lưu chính xác đơn này ăn của lô nào, bao nhiêu gram, đơn giá bao nhiêu) và ghi `stock_movements`.
  6. Tính ra **COGS (giá vốn thực tế)** và **Gross Profit (lãi gộp)** chuẩn từng đồng cho đơn hàng.
- **Hủy đơn / Hoàn kho (Void Order):** Tùy chọn hoàn trả lại đúng lô cũ hoặc ghi nhận hủy bếp nếu món đã nấu xong.

### Module 5: Dashboard Phân tích & Cảnh báo (Window Functions)
- **Cảnh báo khẩn (Actionable Alerts):**
  - Lô sắp hết hạn trong `<= 3 ngày` (nhắc bếp ưu tiên xả hàng / chạy promo).
  - Nguyên liệu chạm mức tồn kho thấp (`total_remaining <= min_stock_alert`).
- **Biến động giá nhập (Price Drift):** Dùng `LAG(unit_cost) OVER (PARTITION BY ingredient_id ORDER BY received_at)` để cảnh báo ngay khi nhà cung cấp tăng giá > 10% so với lần nhập trước.
- **Doanh thu & Lợi nhuận lũy kế theo ngày:** Dùng `SUM(...) OVER (ORDER BY sale_date)`.
- **Xếp hạng hiệu quả Menu (Menu Engineering):** Top món bán chạy nhất, món biên lợi nhuận cao nhất/thấp nhất (`DENSE_RANK()`).

### Module 6: Canvas Nâng Cao & Trực Quan Hóa (Heavy FE + MariaDB JSON)
- **Visual Recipe BOM Node-Graph Editor (Figma / n8n style):**
  - Kéo-thả các Node (`RAW`, `SEMI`, `FINISHED`), nối dây Bezier hiển thị định lượng & `% hao hụt`, pan/zoom tới tọa độ con trỏ chuột, Snap-to-Grid, Auto-Layout DAG (`dagre` / `elkjs`), Minimap và Inspector Panel.
  - **DFS Cycle Detection realtime trên FE** chặn nối vòng lặp `A → B → A` ngay lúc hover port (đồng thời BE kiểm tra lại trước khi lưu).
  - **Live Simulation Slider (`1 → 100 phần`):** chạy hiệu ứng hạt sáng dòng giá vốn dọc dây Bezier (Canvas 60fps) và tự tô đỏ node sắp thiếu kho.
  - Lưu tọa độ `(x, y)` của từng node vào cột `layout_json JSON` trên MariaDB (`GET/PUT /api/v1/recipes/{id}/graph`).
- **2D Kho Bếp Spatial Map (HTML5 Canvas / Konva.js):**
  - Bản đồ mặt bằng 2D chia 3 khu vực (**Zone A: Tủ Đông `-18°C`**, **Zone B: Tủ Mát `4°C`**, **Zone C: Kệ Khô**) với từng ô kệ (`A1..C4`).
  - Kéo-thả lô hàng vào từng ô kệ (`PATCH /api/v1/batches/{id}/location`), tự tô **bản đồ nhiệt hạn sử dụng** (Đỏ nhấp nháy `≤ 1 ngày`, Vàng `2–3 ngày`, Xanh an toàn).
- **Live Concurrency FIFO Visualizer (HTML5 Canvas 60fps):**
  - Sân khấu trực quan hóa 50 request từ 3 máy POS bắn đồng thời qua cổng khóa `SELECT ... FOR UPDATE`, rút cạn thanh tiến độ `Lô #1 (DEPLETED)` rồi tràn sang `Lô #2 (ACTIVE)`.
  - Hỗ trợ nút **Toggle `Lock ON` vs `Lock OFF`** và **Slow-motion `0.25x`** (`POST /api/v1/orders/stress-test`) để chứng kiến trực tiếp sự khác biệt giữa có lock (tồn cuối = `0`) và mất lock (Lost Update tồn âm).

---

## 4. Thiết kế Cơ sở dữ liệu (MariaDB Schema)

### 4.1. Sơ đồ quan hệ bảng (ERD tóm tắt)

```text
items (RAW / SEMI / FINISHED)
  ├──< recipe_items (parent_item_id -> child_item_id, qty, waste_pct)
  ├──< inventory_batches (batch_code, initial_qty, remaining_qty, unit_cost, expiry_date)
  │        ├──< order_batch_allocations (order_id, batch_id, qty_used, unit_cost_snapshot)
  │        └──< stock_movements (IN / OUT_SALE / OUT_WASTE / ADJUST)
  └──< pos_order_items (order_id, item_id, qty, unit_price)
           └──> pos_orders (idempotency_key, status, total_revenue, total_cogs, created_at)
```

### 4.2. Các bảng cốt lõi & điểm ăn tiền về thiết kế

1. **`items`**: `id`, `sku (UNIQUE)`, `name`, `item_type ('RAW','SEMI','FINISHED')`, `base_unit` (`g`, `ml`, `pcs`), `selling_price DECIMAL(14,2)`, `min_stock DECIMAL(14,3)`, `is_active`, *(mở rộng V3: `layout_json JSON` lưu tọa độ Canvas Node-Graph)*.
2. **`recipe_items`**: `parent_item_id`, `child_item_id`, `quantity DECIMAL(14,4) CHECK (quantity > 0)`, `waste_pct DECIMAL(5,2) DEFAULT 0`, `PRIMARY KEY (parent_item_id, child_item_id)`, `CHECK (parent_item_id <> child_item_id)`.
3. **`inventory_batches`**: `id`, `batch_code (UNIQUE)`, `item_id (FK -> items)`, `supplier_name`, `initial_qty DECIMAL(14,3)`, `remaining_qty DECIMAL(14,3) CHECK (remaining_qty >= 0)`, `unit_cost DECIMAL(14,4)`, `received_at DATETIME`, `expiry_date DATE`, `status ('ACTIVE','DEPLETED','EXPIRED')`, *(mở rộng V3: `warehouse_zone VARCHAR(20)`, `shelf_code VARCHAR(20)` cho bản đồ kho 2D)*.
   - **Composite Index ăn tiền:** `INDEX idx_fifo_pick (item_id, status, expiry_date, received_at, id)` → giúp truy vấn tìm lô FEFO/FIFO cực nhanh, không bị `Using filesort`!
4. **`pos_orders`**: `id`, `order_code (UNIQUE)`, `idempotency_key VARCHAR(100) UNIQUE`, `status ENUM('COMPLETED','VOIDED')`, `total_revenue DECIMAL(14,2)`, `total_cogs DECIMAL(14,2)`, `created_at DATETIME`.
5. **`pos_order_items`**: `id`, `order_id (FK)`, `item_id (FK)`, `quantity INT CHECK (quantity > 0)`, `unit_price DECIMAL(14,2)`.
6. **`order_batch_allocations`**: `id`, `order_id (FK)`, `batch_id (FK)`, `item_id (FK)`, `qty_used DECIMAL(14,3)`, `unit_cost DECIMAL(14,4)` → **đây là bảng chứng minh từng đồng giá vốn lấy từ lô nào**.
7. **`stock_movements`**: `id`, `item_id`, `batch_id`, `movement_type ENUM('IN','OUT_SALE','OUT_WASTE','ADJUST')`, `qty_change DECIMAL(14,3)`, `ref_type`, `ref_id`, `note`, `created_at`.

### 4.3. Xem trước 2 câu SQL "xương sống" của dự án

**1) Bung BOM đa tầng để biết 1 đơn cần bao nhiêu nguyên liệu gốc (`RAW`):**
```sql
WITH RECURSIVE bom_tree AS (
    -- Anchor: lấy các món trong đơn hàng
    SELECT
        oi.item_id,
        CAST(oi.quantity AS DECIMAL(18, 4)) AS required_qty,
        0 AS depth
    FROM pos_order_items oi
    WHERE oi.order_id = ?

    UNION ALL

    -- Recursive: bung tiếp nếu item hiện tại là thành phẩm / bán thành phẩm
    SELECT
        r.child_item_id AS item_id,
        CAST(bt.required_qty * r.quantity * (1 + r.waste_pct / 100) AS DECIMAL(18, 4)) AS required_qty,
        bt.depth + 1
    FROM bom_tree bt
    JOIN recipe_items r ON r.parent_item_id = bt.item_id
    WHERE bt.depth < 10 -- chặn an toàn nếu lỡ có vòng lặp
)
SELECT
    i.id AS ingredient_id,
    i.name,
    SUM(bt.required_qty) AS total_raw_needed
FROM bom_tree bt
JOIN items i ON i.id = bt.item_id
WHERE i.item_type = 'RAW'
GROUP BY i.id, i.name
ORDER BY i.id ASC; -- sắp xếp cố định để bước FOR UPDATE sau không bao giờ bị Deadlock!
```

**2) Khóa lô FEFO/FIFO chuẩn chống Race Condition:**
```sql
SELECT id, batch_code, remaining_qty, unit_cost, expiry_date
FROM inventory_batches
WHERE item_id = ?
  AND status = 'ACTIVE'
  AND remaining_qty > 0
  AND (expiry_date IS NULL OR expiry_date >= CURDATE())
ORDER BY expiry_date ASC, received_at ASC, id ASC
FOR UPDATE;
```

---

## 5. Thiết kế UI (Wireframe 4 màn hình + Cách design trên Excel)

Bạn là Senior FE nên UI của dự án này làm theo phong cách **Back-office / Operations Dashboard gọn, mật độ thông tin cao** (kiểu Linear / Airtable / Excel Pro) sẽ cực kỳ hợp nghiệp vụ ERP và rất dễ demo.

### Màn 1: Dashboard Tổng quan Bếp & Cảnh báo
```text
+------------------------------------------------------------------------------+
| [Kitchen FIFO ERP]   Dashboard | Kho theo lô | Công thức BOM | POS & Đơn | Báo cáo |
+------------------------------------------------------------------------------+
| [Doanh thu hôm nay]  [Giá vốn FIFO]   [Lãi gộp / Food Cost%]  [Cảnh báo gấp] |
|   18.500.000 đ        5.920.000 đ      12.580.000 đ (32.0%)    3 lô sắp hết hạn |
+------------------------------------------------------------------------------+
| CẢNH BÁO CẦN XỬ LÝ NGAY                       | BIẾN ĐỘNG GIÁ NHẬP (LAG %)   |
| [ĐỎ]   Thịt ba chỉ (Lô #B01) - Hết hạn ngày mai | Thịt ba chỉ: 135k (+12.5% ↑) |
| [VÀNG] Gan heo (Lô #B04) - Còn 2 ngày          | Bơ lạt:      210k (+0.0%  -) |
| [CAM]  Vỏ bánh mì - Tồn 15 cái (< min 30)      | Mật ong:     180k (-5.2%  ↓) |
+------------------------------------------------------------------------------+
| BIỂU ĐỒ DOANH THU vs GIÁ VỐN LŨY KẾ 7 NGÀY (Area / Line Chart)               |
|  ▲                                              ___--- Doanh thu             |
|  │                                     ___---‾‾‾                             |
|  │                         ___---‾‾‾‾‾‾         --- Giá vốn FIFO             |
|  └──────────────────────────────────────────────────────────► Ngày           |
+------------------------------------------------------------------------------+
```

### Màn 2: Quản lý Kho theo Lô (Inventory Batches — giống Excel DataGrid)
```text
+------------------------------------------------------------------------------+
| KHO THEO LÔ (FIFO / FEFO)        [Lọc: Tất cả | Sắp hết hạn | Sắp hết] [+ Nhập lô mới] |
+---------+--------------+----------+----------+-----------+------------+------+
| Mã lô   | Nguyên liệu  | Nhập ban | Còn lại  | Giá nhập  | Hạn dùng   | TT   |
+---------+--------------+----------+----------+-----------+------------+------+
| B-0501  | Thịt ba chỉ  | 5.000 g  | 1.200 g  | 120 đ/g   | 2026-12-25 | [ĐỎ] |
| B-0503  | Thịt ba chỉ  | 10.000 g | 10.000 g | 135 đ/g   | 2026-12-29 | [XANH]|
| B-0502  | Gan heo      | 3.000 g  | 450 g    |  95 đ/g   | 2026-12-26 | [VÀNG]|
| B-0504  | Vỏ bánh mì   | 100 cái  | 15 cái   | 3.500 đ   | 2026-12-25 | [CAM] |
+---------+--------------+----------+----------+-----------+------------+------+
| * Click vào từng dòng mở Drawer bên phải xem "Thẻ kho" (Stock Movements của lô đó) |
+------------------------------------------------------------------------------+
```

### Màn 3: Recipe Tree Builder (Cây công thức đa tầng & Tính Food Cost Live)
```text
+--------------------------------------+---------------------------------------+
| DANH SÁCH MÓN / BÁN THÀNH PHẨM       | CÂY CÔNG THỨC: Bánh Mì Đặc Biệt       |
| [+ Tạo công thức]                    | Giá bán: 35.000 đ | Giá vốn: 11.840 đ |
|                                      | Food Cost: 33.8%  | Lãi gộp: 23.160 đ |
| > [FINISHED] Bánh Mì Đặc Biệt        +---------------------------------------+
|   [FINISHED] Cơm Xá Xíu              | ▼ Bánh Mì Đặc Biệt (1 ổ)              |
|   [SEMI]     Sốt Pate                |   ├── [RAW]  Vỏ bánh mì: 1 cái (3.500đ)|
|   [SEMI]     Thịt Xá Xíu             |   ├── [SEMI] Sốt Pate: 50g            |
|                                      |   │     ├── [RAW] Gan heo: 30g (2.850đ)|
|                                      |   │     └── [RAW] Bơ lạt:  10g (2.100đ)|
|                                      |   └── [SEMI] Thịt Xá Xíu: 80g         |
|                                      |         ├── [RAW] Ba chỉ: 96g  (2.880đ)|
|                                      |         └── [RAW] Mật ong: 8g  (  510đ)|
|                                      |                                       |
|                                      | [+ Thêm nguyên liệu] [Xem dạng bảng RAW]|
+--------------------------------------+---------------------------------------+
```

### Màn 4: Màn POS Giả lập + "FIFO Deduction Inspector" (Màn demo cực ăn điểm!)
```text
+--------------------------------------+---------------------------------------+
| POS BÁN HÀNG (Giả lập thu ngân)      | VẾT TRỪ KHO FIFO CỦA ĐƠN #ORD-1024    |
|                                      | (Bán 15 ổ Bánh Mì Đặc Biệt — 525.000đ)|
|  [Bánh Mì Đặc Biệt - 35k]  (-) 15 (+) +---------------------------------------+
|  [Cơm Xá Xíu       - 45k]  (-)  0 (+) | 1. Bung BOM tổng nguyên liệu RAW:     |
|                                      |    • Thịt ba chỉ: cần 1.440 g         |
|  [🚀 Xác nhận bán & Trừ kho]          |    • Gan heo:     cần   450 g         |
|  [⚡ Stress Test: Bắn 20 đơn song song]|                                       |
|                                      | 2. Phân bổ trừ lô FIFO (Thịt ba chỉ): |
|                                      |    • Lô B-0501: -1.200g × 120đ (HẾT!) |
|                                      |    • Lô B-0503: -  240g × 135đ        |
|                                      |    => Tổng COGS Thịt: 176.400 đ       |
+--------------------------------------+---------------------------------------+
```
> **Điểm cực hay của nút `[⚡ Stress Test: Bắn 20 đơn song song]`:** Bạn vừa test được FE vừa nhìn trực quan Backend + MariaDB xử lý `SELECT ... FOR UPDATE` mà **không bị âm kho**, khác hẳn khi tắt lock!

---

### Màn 5: Visual Recipe BOM Node-Graph Editor (Dark-mode Canvas kiểu Figma / n8n)
```text
+------------------------------------------------------------------------------+
| [+ Node] [🔍 100%] [⊞ Snap] [🛡️ Cycle OK] [⚡ Auto-Layout] [💾 Lưu Layout]   |
+------------------------------------------------------+-----------------------+
|  LAYER 1 (RAW)      LAYER 2 (SEMI)    LAYER 3 (MENU) | INSPECTOR             |
| [🔵 Vỏ bánh] ─────────────────────────► ┌──────────┐ | Node: Thịt Xá Xíu     |
| [🔵 Gan heo ] ─0.6g(+10%)► [🟣 Pate ] ─►│🟢 Bánh Mì│ | Pos:  x:420, y:280    |
| [🔵 Bơ lạt  ] ─0.2g──────►              │  Đặc Biệt│ | Giá:  169.2 đ/g       |
| [🔴 Ba chỉ! ] ─1.2g(+5%)─► [🟣 Xá Xíu]─►│ FC: 63.6%│ |-----------------------|
| [🔵 Mật ong ] ─0.1g──────►              └──────────┘ | 🧭 MINIMAP            |
| 🎚️ Simulation Slider: [1 ━━●━━━━━━ 100 ổ] (60fps)    |  [■]─►[■]─►[■■]       |
+------------------------------------------------------+-----------------------+
```

### Màn 6: 2D Kho Bếp Spatial Map & Live Concurrency FIFO Visualizer (Canvas 60fps)
```text
+------------------------------------------------------------------------------+
| 🗺️ MẶT BẰNG KHO 2D (Konva / Canvas — Kéo-thả lô vào kệ, Heatmap hạn dùng)    |
| [❄️ TỦ ĐÔNG: A1 Ba chỉ L2 | A2 Gan L2]  [🧊 TỦ MÁT: B1 🔴Ba chỉ L1 | B2 🟡Gan] |
| [📦 KỆ KHÔ:  C1 🔴Vỏ bánh | C2 Gạo ST25 | C3 Mật ong | C4 Kéo thả...]        |
+------------------------------------------------------------------------------+
| ⚡ LIVE CONCURRENCY FIFO VISUALIZER (Toggle: 🔒 Lock ON vs 🔓 Lock OFF)      |
| [POS #1..3: 50 req] ••► [🔒 SELECT ... FOR UPDATE] ━━► Lô #1 [░░░░] 0g HẾT!  |
|                                                    ━━► Lô #2 [████░] 6,880g  |
| [▶ Replay] [🐢 Slow-motion 0.25x]  Lock ON: Tồn=0 ✅ | Lock OFF: Tồn=-75 💥  |
+------------------------------------------------------------------------------+
```

### 5.1. Bản thiết kế UI hoàn chỉnh trên Excel (`Kitchen_FIFO_ERP_UI_Design.xlsx`)

Toàn bộ 7 màn hình + bảng màu Tailwind + API Contract đã được dựng sẵn thành file Excel có màu sắc, biểu đồ và công thức chạy thật tại `../kitchen-fifo-erp-be/docs/Kitchen_FIFO_ERP_UI_Design.xlsx`:

| Sheet | Màn hình / Nội dung | Điểm nổi bật |
| --- | --- | --- |
| `01_UI_Dashboard` | Màn 1: Dashboard Tổng quan & Cảnh báo | 4 KPI Cards, bảng cảnh báo Đỏ/Vàng/Cam, bảng `LAG()`, biểu đồ cột 7 ngày |
| `02_UI_Kho_Lo_FIFO` | Màn 2: Kho theo Lô (DataGrid) | 8 lô khớp 100% seed data, Modal Nhập lô mới, Drawer Thẻ kho |
| `03_UI_Recipe_BOM` | Màn 3: Cây BOM & Food Cost | Cây 3 cấp + ô vàng `J20` cho phép sửa số lượng để tự tính đủ/thiếu kho |
| `04_UI_POS_FIFO_Lab` | Màn 4: POS & FIFO Inspector | Mô phỏng 15 ổ ăn hết Lô #1 rồi tràn sang Lô #2 + Stress Test 20 đơn |
| `05_Design_System_API` | Design System & API Contract | Bảng màu mẫu + mã HEX + class Tailwind + đủ 12 REST API endpoints |
| `06_Canvas_BOM_Graph` | Màn 5: Visual BOM Node-Graph Canvas | Dark-mode canvas kiểu Figma/n8n, Inspector, Minimap, Simulation Slider |
| `07_Canvas_Kho2D_FIFO` | Màn 6: Kho 2D + FIFO 60fps Visualizer | Bản đồ nhiệt 3 khu kho 2D + sân khấu 50 request qua khóa `FOR UPDATE` |

---

## 6. Lộ trình vừa học vừa làm (Gắn thẳng vào `ROADMAP.md` để đỡ chán)

Thay vì cày hết 16 bài rời rạc rồi mới làm dự án, bạn có thể **học tới đâu, xây Dự án 1 tới đó** theo 5 chặng:

- **Chặng 1 — Database Foundation (Học Bài 1 → Bài 6 trong ROADMAP):**
  - Tạo database mới `kitchen_erp` ngay trên container `learn_mariadb` đang có.
  - Tự tay thiết kế 7 bảng ở Mục 4, thêm dữ liệu mẫu (Bánh mì, Sốt Pate, Thịt Xá Xíu, 2–3 lô giá khác nhau).
  - Viết chạy thật **Recursive CTE** bung BOM và các query báo cáo `JOIN / GROUP BY / Window Functions`.
- **Chặng 2 — Hiệu năng & Concurrency bằng SQL thuần (Học Bài 7 → Bài 10):**
  - Bơm 300.000 dòng lịch sử `pos_orders` + `stock_movements`, đánh Composite Index `idx_fifo_pick` và đo tốc độ bằng `EXPLAIN ANALYZE`.
  - Mở 2 cửa sổ DBeaver/Terminal giả lập 2 máy POS cùng trừ 1 lô cuối cùng → tự mắt thấy lỗi bán âm kho và sửa bằng `SELECT ... FOR UPDATE`.
- **Chặng 3 — Backend Spring Boot + Flyway (Học Bài 12 → Bài 15):**
  - Cài JDK 21, khởi tạo Spring Boot project, chuyển toàn bộ schema sang **Flyway Migration** (`V1__init_schema.sql`).
  - Viết REST API cho: Nhập lô (`POST /api/batches`), Cây BOM (`GET /api/recipes/{id}/tree`), Bán hàng trừ kho FIFO (`POST /api/orders`).
- **Chặng 4 — Test chuẩn Senior (Học Bài 16):**
  - Viết Integration Test bằng **Testcontainers (MariaDB)**.
  - Viết **Concurrency Test** bắn 50 thread cùng đặt hàng khi kho chỉ đủ cho 10 đơn → assert đúng 10 đơn thành công, 40 đơn báo hết hàng, tồn kho cuối = `0` (không bao giờ âm!).
- **Chặng 5 — Frontend UI (Thế mạnh của bạn):**
  - Dựng 4 màn hình ở Mục 5 (kèm nút Stress Test bắn song song) để có 1 sản phẩm hoàn chỉnh đưa vào portfolio.

---

## Bước đầu tiên làm ngay cho đỡ chán
1. Chạy `docker compose up -d` và kết nối **DBeaver**.
2. Tạo database `kitchen_erp` + 7 bảng ở Mục 4 (mình có thể viết cùng bạn từng bước hoặc để bạn tự thiết kế rồi mình review).
3. Chạy thử câu SQL **Recursive CTE bung công thức Bánh Mì Đặc Biệt** và thấy nó tự tính ra số gram thịt/gan/bơ + tiền giá vốn ngay trên DBeaver!

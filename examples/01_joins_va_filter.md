# Code Mẫu SQL — Phần 1: Các dạng JOIN & Bẫy WHERE vs ON

> Toàn bộ ví dụ dưới đây chạy trực tiếp trên database **`hoc_mariadb`** hiện tại của bạn (`init/01_sample_data.sql`).
> Bạn có thể copy từng đoạn chạy trên phpMyAdmin (`http://localhost:8080`) để đối chiếu kết quả từng dòng.

---

### Dữ liệu gốc để dễ theo dõi

**Bảng `khach_hang` (4 dòng):**
| id | ho_ten | thanh_pho |
|---|---|---|
| 1 | Nguyễn Văn An | Hà Nội |
| 2 | Trần Thị Bình | TP.HCM |
| 3 | Lê Hoàng Cường | Đà Nẵng |
| 4 | Phạm Minh Dung | Hà Nội |

**Bảng `don_hang` (4 dòng):**
| id | khach_hang_id | ngay_dat | trang_thai |
|---|---|---|---|
| 1 | 1 | 2026-05-01 10:30:00 | hoan_thanh |
| 2 | 2 | 2026-05-02 14:15:00 | hoan_thanh |
| 3 | 1 | 2026-05-05 09:00:00 | dang_giao |
| 4 | 3 | 2026-05-06 16:45:00 | cho_xu_ly |

---

## Mẫu 1. `INNER JOIN` — Chỉ giữ các dòng khớp nhau ở cả 2 bảng

```sql
SELECT kh.ho_ten, dh.id AS ma_don, dh.trang_thai
FROM khach_hang kh
INNER JOIN don_hang dh ON kh.id = dh.khach_hang_id
ORDER BY dh.id;
```

**Kết quả:**

| ho_ten | ma_don | trang_thai |
|---|---|---|
| Nguyễn Văn An | 1 | hoan_thanh |
| Trần Thị Bình | 2 | hoan_thanh |
| Nguyễn Văn An | 3 | dang_giao |
| Lê Hoàng Cường | 4 | cho_xu_ly |

**Giải thích:**
- `INNER JOIN` (viết tắt là `JOIN`) chỉ giữ các cặp dòng khớp điều kiện `kh.id = dh.khach_hang_id`.
- **Phạm Minh Dung** (`id = 4`) không có đơn hàng nào -> **bị loại**.
- **Nguyễn Văn An** có 2 đơn (`1` và `3`) -> **xuất hiện 2 lần**.
- Tổng: **4 dòng**.

---

## Mẫu 2. `LEFT JOIN` — Giữ TẤT CẢ dòng bảng bên trái

```sql
SELECT kh.ho_ten, dh.id AS ma_don, dh.trang_thai
FROM khach_hang kh
LEFT JOIN don_hang dh ON kh.id = dh.khach_hang_id
ORDER BY kh.id, dh.id;
```

**Kết quả:**

| ho_ten | ma_don | trang_thai |
|---|---|---|
| Nguyễn Văn An | 1 | hoan_thanh |
| Nguyễn Văn An | 3 | dang_giao |
| Trần Thị Bình | 2 | hoan_thanh |
| Lê Hoàng Cường | 4 | cho_xu_ly |
| Phạm Minh Dung | NULL | NULL |

**Giải thích:**
- `LEFT JOIN` giữ nguyên **toàn bộ khách hàng** (bảng bên trái `khach_hang`).
- **Phạm Minh Dung** không khớp đơn nào -> vẫn được giữ lại, các cột của bảng phải (`ma_don`, `trang_thai`) điền thành **`NULL`**.
- Tổng: **5 dòng** (4 đơn + 1 dòng `NULL` của Dung).

---

## Mẫu 3. `LEFT JOIN ... WHERE ... IS NULL` (Anti-Join) — Tìm bản ghi KHÔNG có liên kết

```sql
SELECT kh.id, kh.ho_ten, kh.thanh_pho
FROM khach_hang kh
LEFT JOIN don_hang dh ON kh.id = dh.khach_hang_id
WHERE dh.id IS NULL;
```

**Kết quả:**

| id | ho_ten | thanh_pho |
|---|---|---|
| 4 | Phạm Minh Dung | Hà Nội |

**Giải thích:**
- Bước 1: `LEFT JOIN` tạo ra 5 dòng giống Mẫu 2.
- Bước 2: `WHERE dh.id IS NULL` chỉ lọc giữ những khách hàng không ghép được với đơn nào.
- *Lưu ý:* Trong SQL phải viết `IS NULL`, **không** viết `= NULL` (vì mọi phép so sánh với `NULL` đều trả về `UNKNOWN`).

---

## Mẫu 4. `RIGHT JOIN` — Giữ TẤT CẢ dòng bảng bên phải

```sql
SELECT ct.don_hang_id, sp.ten_san_pham, ct.so_luong
FROM chi_tiet_don_hang ct
RIGHT JOIN san_pham sp ON ct.san_pham_id = sp.id
ORDER BY sp.id, ct.don_hang_id;
```

**Kết quả:**

| don_hang_id | ten_san_pham | so_luong |
|---|---|---|
| 1 | iPhone 15 | 1 |
| 4 | Samsung Galaxy S24 | 1 |
| 2 | MacBook Air M3 | 1 |
| NULL | ThinkPad X1 Carbon | NULL |
| 1 | Tai nghe AirPods Pro | 1 |
| 2 | Chuột Logitech MX Master 3S | 2 |
| 3 | Chuột Logitech MX Master 3S | 1 |

**Giải thích:**
- `RIGHT JOIN` ngược lại với `LEFT JOIN`: giữ toàn bộ bảng bên phải (`san_pham`).
- **ThinkPad X1 Carbon** chưa từng có ai mua -> vẫn hiện ra với `don_hang_id = NULL`, `so_luong = NULL`.
- **Chuột Logitech MX Master 3S** xuất hiện trong 2 đơn (`2` và `3`) -> hiện 2 dòng.
- *Kinh nghiệm đi làm:* Thực tế dev hay đảo thứ tự bảng để viết `LEFT JOIN` thay cho `RIGHT JOIN` cho thuận mắt đọc từ trái sang phải.

---

## Mẫu 5. BẪY KINH ĐIỂN — Đặt điều kiện lọc ở `WHERE` vs ở `ON` trong `LEFT JOIN`

**Bài toán:** Liệt kê **tất cả khách hàng** kèm mã đơn hàng **`hoan_thanh`** của họ (khách chưa có đơn hoàn thành vẫn phải hiện ra!).

### Cách viết SAI (lọc bảng phải trong `WHERE`):
```sql
SELECT kh.ho_ten, dh.id AS ma_don, dh.trang_thai
FROM khach_hang kh
LEFT JOIN don_hang dh ON kh.id = dh.khach_hang_id
WHERE dh.trang_thai = 'hoan_thanh'
ORDER BY kh.id;
```

**Kết quả (SAI mục tiêu):**

| ho_ten | ma_don | trang_thai |
|---|---|---|
| Nguyễn Văn An | 1 | hoan_thanh |
| Trần Thị Bình | 2 | hoan_thanh |

**Tại sao sai?** Vì `WHERE` chạy **SAU** `LEFT JOIN`. Khi `LEFT JOIN` sinh ra dòng `(Phạm Minh Dung, NULL, NULL)` và `(Lê Hoàng Cường, 4, cho_xu_ly)`, điều kiện `WHERE dh.trang_thai = 'hoan_thanh'` loại sạch cả Cường lẫn Dung -> vô tình biến `LEFT JOIN` thành **`INNER JOIN`**!

### Cách viết ĐÚNG (đưa điều kiện lọc bảng phải lên `ON`):
```sql
SELECT kh.ho_ten, dh.id AS ma_don, dh.trang_thai
FROM khach_hang kh
LEFT JOIN don_hang dh
  ON kh.id = dh.khach_hang_id
 AND dh.trang_thai = 'hoan_thanh'
ORDER BY kh.id;
```

**Kết quả (ĐÚNG):**

| ho_ten | ma_don | trang_thai |
|---|---|---|
| Nguyễn Văn An | 1 | hoan_thanh |
| Trần Thị Bình | 2 | hoan_thanh |
| Lê Hoàng Cường | NULL | NULL |
| Phạm Minh Dung | NULL | NULL |

**Giải thích:** Điều kiện trong `ON` lọc bảng `don_hang` **TRƯỚC/TRONG LÚC ghép**, nên toàn bộ khách hàng bảng trái vẫn được giữ nguyên. Cường (chỉ có đơn `cho_xu_ly`) và Dung (không có đơn) đều xuất hiện với `NULL`.

---

## Mẫu 6. `JOIN` nhiều bảng liên tiếp (3–4 bảng)

```sql
SELECT
    dh.id AS ma_don,
    kh.ho_ten,
    sp.ten_san_pham,
    ct.so_luong,
    (ct.so_luong * ct.don_gia) AS thanh_tien
FROM don_hang dh
JOIN khach_hang kh        ON dh.khach_hang_id = kh.id
JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
JOIN san_pham sp          ON ct.san_pham_id = sp.id
ORDER BY dh.id, sp.id;
```

**Kết quả:**

| ma_don | ho_ten | ten_san_pham | so_luong | thanh_tien |
|---|---|---|---|---|
| 1 | Nguyễn Văn An | iPhone 15 | 1 | 19500000.00 |
| 1 | Nguyễn Văn An | Tai nghe AirPods Pro | 1 | 5500000.00 |
| 2 | Trần Thị Bình | MacBook Air M3 | 1 | 27500000.00 |
| 2 | Trần Thị Bình | Chuột Logitech MX Master 3S | 2 | 4800000.00 |
| 3 | Nguyễn Văn An | Chuột Logitech MX Master 3S | 1 | 2400000.00 |
| 4 | Lê Hoàng Cường | Samsung Galaxy S24 | 1 | 17900000.00 |

**Giải thích:** Đơn `1` và đơn `2` mỗi đơn có 2 món nên nở thành 2 dòng; tổng 6 dòng tương ứng đúng 6 dòng trong `chi_tiet_don_hang`.

# Code Mẫu SQL — Phần 2: `GROUP BY`, `HAVING`, `COALESCE` & Bẫy `COUNT`

> Chạy trực tiếp trên database **`hoc_mariadb`** (`init/01_sample_data.sql`).

---

## Mẫu 1. Bẫy kinh điển: `COUNT(*)` vs `COUNT(col)` vs `COUNT(DISTINCT col)`

```sql
SELECT
    kh.thanh_pho,
    COUNT(*)               AS count_sao_SAI,
    COUNT(DISTINCT kh.id)  AS so_khach_DUNG,
    COUNT(dh.id)           AS so_don_hang_DUNG
FROM khach_hang kh
LEFT JOIN don_hang dh ON kh.id = dh.khach_hang_id
GROUP BY kh.thanh_pho
ORDER BY kh.thanh_pho;
```

**Kết quả:**

| thanh_pho | count_sao_SAI | so_khach_DUNG | so_don_hang_DUNG |
|---|---|---|---|
| Đà Nẵng | 1 | 1 | 1 |
| Hà Nội | 3 | 2 | 2 |
| TP.HCM | 1 | 1 | 1 |

**Giải thích (nhìn kỹ dòng Hà Nội!):**
- Sau `LEFT JOIN`, nhóm **Hà Nội** có **3 dòng**:
  1. `(An, đơn 1)`
  2. `(An, đơn 3)`
  3. `(Dung, NULL)`
- `COUNT(*)` đếm **tất cả các dòng** (kể cả dòng `NULL`) -> ra **3** (không phải số khách, cũng không phải số đơn!).
- `COUNT(DISTINCT kh.id)` chỉ đếm các `kh.id` khác nhau (`1` và `4`) -> ra **2 khách**.
- `COUNT(dh.id)` **bỏ qua giá trị `NULL`** (chỉ đếm đơn `1` và `3`, bỏ qua dòng `NULL` của Dung) -> ra **2 đơn**.

> **Quy tắc nhớ đời:** Khi `GROUP BY` sau `LEFT JOIN`, **không bao giờ dùng `COUNT(*)`** để đếm bảng phải! Hãy dùng `COUNT(bang_phai.id)`.

---

## Mẫu 2. `WHERE` vs `HAVING` — Lọc trước khi gom vs Lọc sau khi gom

**Bài toán:** Tìm các danh mục có **tổng giá trị tồn kho (`SUM(gia * ton_kho)`) > 400 triệu**, nhưng chỉ tính các sản phẩm có `ton_kho >= 5`.

```sql
SELECT
    dm.ten_danh_muc,
    COUNT(sp.id)            AS so_san_pham,
    SUM(sp.gia * sp.ton_kho) AS tong_gia_tri_ton
FROM danh_muc dm
JOIN san_pham sp ON dm.id = sp.danh_muc_id
WHERE sp.ton_kho >= 5
GROUP BY dm.id, dm.ten_danh_muc
HAVING SUM(sp.gia * sp.ton_kho) > 400000000
ORDER BY tong_gia_tri_ton DESC;
```

**Kết quả:**

| ten_danh_muc | so_san_pham | tong_gia_tri_ton |
|---|---|---|
| Điện thoại | 2 | 650500000.00 |

**Giải thích:**
- `WHERE sp.ton_kho >= 5` chạy **trước `GROUP BY`**: lọc từng sản phẩm lẻ.
- Sau `GROUP BY`, 3 danh mục có tổng tồn:
  - Điện thoại: `19.5M * 15 + 17.9M * 20 = 650,500,000` (qua cửa `HAVING`)
  - Laptop: `27.5M * 8 + 32M * 5 = 380,000,000` (bị loại vì `<= 400M`)
  - Phụ kiện: `5.5M * 30 + 2.4M * 25 = 225,000,000` (bị loại vì `<= 400M`)
- `HAVING` chạy **sau `GROUP BY`** để lọc theo kết quả hàm tổng hợp (`SUM`, `COUNT`, `AVG`).

---

## Mẫu 3. `COALESCE` — Biến `NULL` thành `0` khi tính tổng tiền theo khách hàng

```sql
SELECT
    kh.ho_ten,
    COUNT(DISTINCT dh.id)                      AS so_don_hoan_thanh,
    COALESCE(SUM(ct.so_luong * ct.don_gia), 0) AS tong_chi_tieu
FROM khach_hang kh
LEFT JOIN don_hang dh
       ON kh.id = dh.khach_hang_id
      AND dh.trang_thai = 'hoan_thanh'
LEFT JOIN chi_tiet_don_hang ct
       ON dh.id = ct.don_hang_id
GROUP BY kh.id, kh.ho_ten
ORDER BY tong_chi_tieu DESC, kh.id;
```

**Kết quả:**

| ho_ten | so_don_hoan_thanh | tong_chi_tieu |
|---|---|---|
| Trần Thị Bình | 1 | 32300000.00 |
| Nguyễn Văn An | 1 | 25000000.00 |
| Lê Hoàng Cường | 0 | 0.00 |
| Phạm Minh Dung | 0 | 0.00 |

**Giải thích:**
- Cả 2 phép nối đều phải dùng **`LEFT JOIN`** (nếu `chi_tiet_don_hang` dùng `INNER JOIN` thì Cường và Dung sẽ biến mất!).
- Với Cường và Dung, `SUM(ct.so_luong * ct.don_gia)` trả về `NULL` vì không có dòng chi tiết nào -> `COALESCE(..., 0)` đổi `NULL` thành `0.00`.
- Phải dùng `COUNT(DISTINCT dh.id)` vì đơn 1 của An có 2 dòng chi tiết -> nếu chỉ viết `COUNT(dh.id)` sẽ bị đếm nhầm thành `2` đơn!

---

## Mẫu 4. Pivot bảng bằng `SUM(CASE WHEN ...)` — Đếm theo từng trạng thái thành cột

```sql
SELECT
    kh.ho_ten,
    SUM(CASE WHEN dh.trang_thai = 'hoan_thanh' THEN 1 ELSE 0 END) AS don_hoan_thanh,
    SUM(CASE WHEN dh.trang_thai = 'dang_giao'  THEN 1 ELSE 0 END) AS don_dang_giao,
    SUM(CASE WHEN dh.trang_thai = 'cho_xu_ly'  THEN 1 ELSE 0 END) AS don_cho_xu_ly
FROM khach_hang kh
LEFT JOIN don_hang dh ON kh.id = dh.khach_hang_id
GROUP BY kh.id, kh.ho_ten
ORDER BY kh.id;
```

**Kết quả:**

| ho_ten | don_hoan_thanh | don_dang_giao | don_cho_xu_ly |
|---|---|---|---|
| Nguyễn Văn An | 1 | 1 | 0 |
| Trần Thị Bình | 1 | 0 | 0 |
| Lê Hoàng Cường | 0 | 0 | 1 |
| Phạm Minh Dung | 0 | 0 | 0 |

**Giải thích:**
- Kỹ thuật **Conditional Aggregation** cực hay dùng cho trang Dashboard báo cáo: thay vì gọi 3 câu query riêng lẻ cho 3 trạng thái, chỉ cần quét bảng **1 lần duy nhất**!
- Nhờ có `ELSE 0`, khách không có đơn như Dung tự động hiển thị `0` thay vì `NULL`.

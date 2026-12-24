# Code Mẫu SQL — Phần 3: Subquery, `EXISTS`, CTE (`WITH`) & Window Functions

> Chạy trực tiếp trên database **`hoc_mariadb`** (`init/01_sample_data.sql`).

---

## Mẫu 1. Scalar Subquery — So sánh với giá trung bình toàn bảng

```sql
SELECT
    ten_san_pham,
    gia,
    ROUND(gia - (SELECT AVG(gia) FROM san_pham), 0) AS chenh_lech_so_voi_tb
FROM san_pham
WHERE gia > (SELECT AVG(gia) FROM san_pham)
ORDER BY gia DESC;
```

**Kết quả:**

| ten_san_pham | gia | chenh_lech_so_voi_tb |
|---|---|---|
| ThinkPad X1 Carbon | 32000000.00 | 14533333 |
| MacBook Air M3 | 27500000.00 | 10033333 |
| iPhone 15 | 19500000.00 | 2033333 |
| Samsung Galaxy S24 | 17900000.00 | 433333 |

**Giải thích:**
- Giá trung bình của 6 sản phẩm là `104,800,000 / 6 ≈ 17,466,667`.
- Subquery trả về đúng 1 con số duy nhất (Scalar Subquery) nên dùng trực tiếp được trong `WHERE` và `SELECT`.
- Hai sản phẩm Phụ kiện (`5.5M` và `2.4M`) thấp hơn mức trung bình nên bị loại.

---

## Mẫu 2. `EXISTS` & `NOT EXISTS` — Kiểm tra tồn tại (an toàn hơn `IN` / `NOT IN`)

```sql
-- Tìm sản phẩm CHƯA TỪNG xuất hiện trong bất kỳ đơn hàng nào
SELECT sp.id, sp.ten_san_pham, sp.gia
FROM san_pham sp
WHERE NOT EXISTS (
    SELECT 1
    FROM chi_tiet_don_hang ct
    WHERE ct.san_pham_id = sp.id
);
```

**Kết quả:**

| id | ten_san_pham | gia |
|---|---|---|
| 4 | ThinkPad X1 Carbon | 32000000.00 |

**Giải thích:**
- Với mỗi sản phẩm ở bảng ngoài, `NOT EXISTS` kiểm tra xem có dòng nào khớp trong `chi_tiet_don_hang` không.
- `SELECT 1` chỉ là quy ước (SQL không quan tâm cột trả về bên trong `EXISTS`, chỉ quan tâm có dòng hay không).
- Ưu điểm so với `NOT IN`: **không bao giờ chết vì giá trị `NULL`** và dừng ngay khi gặp dòng khớp đầu tiên.

---

## Mẫu 3. CTE (`WITH`) — Chia nhỏ câu query phức tạp thành từng bước dễ đọc

```sql
WITH tong_don AS (
    SELECT
        dh.id AS ma_don,
        dh.khach_hang_id,
        dh.ngay_dat,
        SUM(ct.so_luong * ct.don_gia) AS tong_tien
    FROM don_hang dh
    JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
    GROUP BY dh.id, dh.khach_hang_id, dh.ngay_dat
)
SELECT
    td.ma_don,
    kh.ho_ten,
    td.ngay_dat,
    td.tong_tien
FROM tong_don td
JOIN khach_hang kh ON td.khach_hang_id = kh.id
WHERE td.tong_tien >= 20000000
ORDER BY td.tong_tien DESC;
```

**Kết quả:**

| ma_don | ho_ten | ngay_dat | tong_tien |
|---|---|---|---|
| 2 | Trần Thị Bình | 2026-05-02 14:15:00 | 32300000.00 |
| 1 | Nguyễn Văn An | 2026-05-01 10:30:00 | 25000000.00 |

**Giải thích:**
- Thay vì lồng Subquery ngoằn ngoèo trong `FROM (...)`, CTE `tong_don` đặt tên rõ ràng cho bước trung gian (tính tổng từng đơn) rồi `SELECT` ở dưới đọc thẳng như 1 bảng bình thường.

---

## Mẫu 4. Window Function `ROW_NUMBER()` — Lấy sản phẩm đắt nhất MỖI danh mục

```sql
WITH xep_hang AS (
    SELECT
        dm.ten_danh_muc,
        sp.ten_san_pham,
        sp.gia,
        ROW_NUMBER() OVER (
            PARTITION BY sp.danh_muc_id
            ORDER BY sp.gia DESC
        ) AS rn
    FROM san_pham sp
    JOIN danh_muc dm ON sp.danh_muc_id = dm.id
)
SELECT ten_danh_muc, ten_san_pham, gia
FROM xep_hang
WHERE rn = 1
ORDER BY gia DESC;
```

**Kết quả:**

| ten_danh_muc | ten_san_pham | gia |
|---|---|---|
| Laptop | ThinkPad X1 Carbon | 32000000.00 |
| Điện thoại | iPhone 15 | 19500000.00 |
| Phụ kiện | Tai nghe AirPods Pro | 5500000.00 |

**Giải thích:**
- `PARTITION BY sp.danh_muc_id`: chia 6 sản phẩm thành 3 "nhóm cửa sổ" theo danh mục (nhưng **không gộp dòng** như `GROUP BY`).
- `ORDER BY sp.gia DESC`: đánh số `rn = 1, 2...` từ đắt đến rẻ trong từng danh mục.
- Vì Window Function không dùng trực tiếp được trong `WHERE`, ta bọc trong CTE `xep_hang` rồi lọc `WHERE rn = 1` ở ngoài.

---

## Mẫu 5. Window Function `SUM() OVER (...)` — Doanh thu cộng dồn (Running Total)

```sql
WITH tong_don AS (
    SELECT
        dh.id AS ma_don,
        dh.ngay_dat,
        SUM(ct.so_luong * ct.don_gia) AS tong_tien
    FROM don_hang dh
    JOIN chi_tiet_don_hang ct ON dh.id = ct.don_hang_id
    GROUP BY dh.id, dh.ngay_dat
)
SELECT
    ma_don,
    ngay_dat,
    tong_tien,
    SUM(tong_tien) OVER (ORDER BY ngay_dat, ma_don) AS doanh_thu_cong_don
FROM tong_don
ORDER BY ngay_dat, ma_don;
```

**Kết quả:**

| ma_don | ngay_dat | tong_tien | doanh_thu_cong_don |
|---|---|---|---|
| 1 | 2026-05-01 10:30:00 | 25000000.00 | 25000000.00 |
| 2 | 2026-05-02 14:15:00 | 32300000.00 | 57300000.00 |
| 3 | 2026-05-05 09:00:00 | 2400000.00 | 59700000.00 |
| 4 | 2026-05-06 16:45:00 | 17900000.00 | 77600000.00 |

**Giải thích:**
- Mỗi dòng giữ nguyên `tong_tien` của riêng đơn đó, còn cột `doanh_thu_cong_don` tự cộng dồn từ dòng đầu tiên đến dòng hiện tại theo thứ tự thời gian (`25M -> 57.3M -> 59.7M -> 77.6M`).

---

## Mẫu 6. Window Function `LAG()` — So sánh đơn hiện tại với đơn liền trước của CÙNG khách

```sql
SELECT
    kh.ho_ten,
    dh.id AS ma_don,
    dh.ngay_dat,
    LAG(dh.ngay_dat) OVER (
        PARTITION BY dh.khach_hang_id
        ORDER BY dh.ngay_dat
    ) AS ngay_don_truoc,
    DATEDIFF(
        dh.ngay_dat,
        LAG(dh.ngay_dat) OVER (PARTITION BY dh.khach_hang_id ORDER BY dh.ngay_dat)
    ) AS so_ngay_cach_nhau
FROM don_hang dh
JOIN khach_hang kh ON dh.khach_hang_id = kh.id
ORDER BY kh.id, dh.ngay_dat;
```

**Kết quả:**

| ho_ten | ma_don | ngay_dat | ngay_don_truoc | so_ngay_cach_nhau |
|---|---|---|---|---|
| Nguyễn Văn An | 1 | 2026-05-01 10:30:00 | NULL | NULL |
| Nguyễn Văn An | 3 | 2026-05-05 09:00:00 | 2026-05-01 10:30:00 | 4 |
| Trần Thị Bình | 2 | 2026-05-02 14:15:00 | NULL | NULL |
| Lê Hoàng Cường | 4 | 2026-05-06 16:45:00 | NULL | NULL |

**Giải thích:**
- `LAG(col)` lấy giá trị của **dòng ngay phía trước** trong cùng phân vùng (`PARTITION BY khach_hang_id`).
- Đơn đầu tiên của mỗi khách không có đơn trước đó -> `NULL`.
- Với **Nguyễn Văn An**, đơn 3 (`05/05`) nhìn ngược về đơn 1 (`01/05`) -> tính ra khoảng cách giữa 2 lần mua là **4 ngày** (rất hay dùng để phân tích hành vi quay lại của khách hàng!).

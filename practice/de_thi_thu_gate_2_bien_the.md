# Đề thi thử Gate 2 — Lần 2 (Bản biến thể 60 câu)

- **Phạm vi:** MariaDB 11.4 cấu hình mặc định (`auto-commit` bật, `REPEATABLE READ`, `strict mode`) và JDK 21.
- **Cấu trúc:** 50 câu SQL & CSDL + 10 câu Java Core (giữ nguyên tỉ trọng & toàn bộ các bẫy của đề gốc, đổi mới toàn bộ bảng dữ liệu và tình huống).
- **Thời gian gợi ý:** 45–60 phút (không tra đáp án).
- **Đáp án & giải thích chi tiết:** xem sau khi làm xong tại [dap_an_de_thi_thu_gate_2_bien_the.md](file:///Users/hungtv/Documents/workplace/area-be/maria-db/practice/dap_an_de_thi_thu_gate_2_bien_the.md) (hoặc gửi danh sách đáp án kiểu `1B 2A 3D...` để mình chấm giúp!).

---

### Câu 1 *(Ôn tập Java Core)*
Đoạn code sau in ra gì?

```java
String s = "mariadb11";
System.out.print(s.substring(1, 5) + "|" + s.indexOf('a') + "|");
System.out.println(s.lastIndexOf('a') + "|" + s.charAt(5));
```

- A. `ariad|1|4|d`
- B. `aria|1|4|d`
- C. `mari|1|4|a`
- D. `aria|2|5|d`

---

### Câu 2 *(SELECT, hàm, gom nhóm)*
Câu truy vấn sau trả về bao nhiêu?

**Bảng `staff`**

| id | name | branch |
|---:|---|---|
| 1 | Minh | HCM |
| 2 | Lan | Hà Nội |
| 3 | Huy | `NULL` |
| 4 | Nga | HCM |
| 5 | Tuấn | Đà Nẵng |
| 6 | Vy | `NULL` |
| 7 | Khánh | Cần Thơ |

```sql
SELECT COUNT(*) FROM staff WHERE branch <> 'HCM';
```

- A. 3
- B. 5
- C. 2
- D. 7

---

### Câu 3 *(Transaction)*
Đoạn lệnh sau chạy trong một phiên. Câu `SELECT` cuối ra bao nhiêu?

**Bảng `ticket`**

| id | title |
|---:|---|
| 1 | Lỗi giỏ hàng |
| 2 | Đổi mật khẩu |
| 3 | Xuất báo cáo |
| 4 | Gửi email |

```sql
START TRANSACTION;
DELETE FROM ticket WHERE id IN (3, 4);
CREATE INDEX ix_ticket_title ON ticket (title);
ROLLBACK;
SELECT COUNT(*) FROM ticket;
```

- A. 4
- B. 0
- C. Báo lỗi ở `CREATE INDEX`
- D. 2

---

### Câu 4 *(Ôn tập Java Core)*
Đoạn code sau in ra gì?

```java
static int calc() {
    int x = 10;
    try {
        x = 20;
        return x;
    } finally {
        x = 30;
        System.out.print("end ");
    }
}
System.out.println(calc());
```

- A. `20 end`
- B. `end 30`
- C. `end 20`
- D. `30`

---

### Câu 5 *(SELECT, hàm, gom nhóm)*
Câu truy vấn sau trả về bao nhiêu?

**Bảng `kho_a`**

| id | city |
|---:|---|
| 1 | HCM |
| 2 | HCM |
| 3 | HCM |
| 4 | Cần Thơ |

**Bảng `kho_b`**

| id | city |
|---:|---|
| 1 | HCM |
| 2 | Đà Nẵng |
| 3 | Đà Nẵng |

```sql
SELECT COUNT(*) FROM (
    SELECT city FROM kho_a
    UNION
    SELECT city FROM kho_b
) t;
```

- A. 4
- B. 3
- C. 7
- D. 5

---

### Câu 6 *(Index và EXPLAIN)*
Trên server production, đội vận hành muốn tự động ghi lại các truy vấn chạy lâu hơn 2 giây để đem đi `EXPLAIN` tối ưu, mà không làm nặng hệ thống. Nên cấu hình cặp tham số nào?

- A. `general_log = ON`, `long_query_time = 2`
- B. `slow_query_log = ON`, `long_query_time = 2`
- C. `max_statement_time = 2`, `slow_query_log = OFF`
- D. `innodb_lock_wait_timeout = 2`, `log_output = FILE`

---

> **Câu 7 đến Câu 10 dùng chung bảng sau. Mỗi câu bắt đầu lại từ dữ liệu ban đầu.**
>
> **Bảng `wallet`**
>
> | id | owner | balance |
> |---:|---|---:|
> | 1 | Nam | 500 |

### Câu 7 *(Transaction)*
Hai phiên chạy theo đúng thứ tự sau (cấu hình mặc định của MariaDB). Câu `SELECT` thứ hai của phiên A trả về bao nhiêu?

```sql
-- Phiên A
START TRANSACTION;
SELECT balance FROM wallet WHERE id = 1; -- ra 500
-- Phiên B (auto-commit)
UPDATE wallet SET balance = 800 WHERE id = 1;
-- Phiên A
SELECT balance FROM wallet WHERE id = 1;
```

- A. 500
- B. 800
- C. Đứng chờ phiên B
- D. `NULL`

---

### Câu 8 *(Transaction)*
Phiên A chạy tiếp ngay sau Câu 7 (trước khi `COMMIT`). Câu `SELECT` cuối của phiên A trả về bao nhiêu?

```sql
-- Phiên A
UPDATE wallet SET balance = balance - 100 WHERE id = 1;
SELECT balance FROM wallet WHERE id = 1;
COMMIT;
```

- A. 400
- B. 500
- C. 700
- D. 800

---

### Câu 9 *(Transaction)*
Phiên B sửa ví nhưng **chưa `COMMIT`**. Câu `SELECT ... FOR UPDATE` của phiên A chạy thì xảy ra điều gì?

```sql
-- Phiên B
START TRANSACTION;
UPDATE wallet SET balance = 0 WHERE id = 1;
-- Phiên A (phiên B chưa COMMIT)
SELECT balance FROM wallet WHERE id = 1 FOR UPDATE;
```

- A. Trả về 500 ngay lập tức
- B. Trả về 0 ngay lập tức
- C. Đứng chờ phiên B kết thúc giao dịch (quá `innodb_lock_wait_timeout` thì báo lỗi 1205)
- D. Báo lỗi Deadlock 1213 ngay lập tức

---

### Câu 10 *(Transaction)*
Hai request cùng nạp thêm 100 vào ví: đọc `balance` (cả hai đều đọc được 500), cộng 100 trong Java, rồi chạy `UPDATE wallet SET balance = ? WHERE id = 1`. Kết quả cuối cùng là 600 thay vì 700 (bị mất 1 lần nạp). Cách nào sau đây **KHÔNG** sửa được lỗi này?

- A. Ghi trực tiếp bằng `UPDATE wallet SET balance = balance + 100 WHERE id = 1`
- B. Đọc bằng `SELECT balance FROM wallet WHERE id = 1 FOR UPDATE` trong transaction
- C. Thêm cột `version`, cập nhật kèm `WHERE id = 1 AND version = ?` (optimistic lock)
- D. Đổi isolation level sang `READ COMMITTED` rồi vẫn đọc-tính trong Java rồi ghi như cũ

---

### Câu 11 *(Ôn tập Java Core)*
Đoạn code sau in ra gì?

```java
Map<String, Integer> scores = new HashMap<>();
scores.put("math", 8);
Integer a = scores.put("math", 9);
Integer b = scores.putIfAbsent("math", 10);
Integer c = scores.putIfAbsent("phys", 7);
System.out.println(scores.size() + " " + a + " " + b + " " + c + " " + scores.get("math"));
```

- A. `2 8 9 null 9`
- B. `2 8 10 null 10`
- C. `2 null 9 null 9`
- D. `3 8 9 7 9`

---

### Câu 12 *(Ôn tập Java Core)*
Đoạn code sau in ra gì?

```java
class Vehicle {
    int fee() { return 20; }
}
class Truck extends Vehicle {
    @Override int fee() { return super.fee() * 3; }
}
Vehicle v = new Truck();
Truck t = (Truck) v;
System.out.println(v.fee() + " " + ((Vehicle) t).fee());
```

- A. `20 20`
- B. `60 20`
- C. `20 60`
- D. `60 60`

---

### Câu 13 *(SELECT, hàm, gom nhóm)*
Muốn lấy các chi nhánh có từ 3 nhân viên trở lên. Phần đầu câu là `SELECT branch, COUNT(*) AS so_nv FROM staff`. Phần sau nào đúng?

- A. `WHERE COUNT(*) >= 3 GROUP BY branch`
- B. `HAVING COUNT(*) >= 3 GROUP BY branch`
- C. `GROUP BY branch HAVING COUNT(*) >= 3`
- D. `GROUP BY branch WHERE COUNT(*) >= 3`

---

> **Câu 14 đến Câu 26 dùng chung 2 bảng sau.** `mentor_id` là `id` của người hướng dẫn trực tiếp học viên đó.
>
> **Bảng `student`**
>
> | id | name | city | mentor_id |
> |---:|---|---|---:|
> | 1 | Khoa | HCM | `NULL` |
> | 2 | Linh | Hà Nội | 1 |
> | 3 | Minh | HCM | 1 |
> | 4 | Ngọc | Đà Nẵng | 2 |
> | 5 | Phúc | `NULL` | 4 |
>
> **Bảng `tuition`**
>
> | id | student_id | amount | status |
> |---:|---:|---:|---|
> | 201 | 1 | 400 | PAID |
> | 202 | 1 | 600 | PAID |
> | 203 | 2 | 1000 | PAID |
> | 204 | 2 | 400 | REFUNDED |
> | 205 | 3 | 600 | PAID |
> | 206 | 4 | 300 | PAID |

### Câu 14 *(JOIN, subquery, CTE, window function)*
Muốn lấy khoản học phí lớn nhất của mỗi học viên. Câu sau chạy thì sao?

```sql
SELECT id, student_id, amount
FROM tuition
WHERE RANK() OVER (PARTITION BY student_id ORDER BY amount DESC) = 1;
```

- A. Mỗi học viên trả về 1 khoản lớn nhất
- B. Báo lỗi
- C. Chỉ trả về 1 khoản lớn nhất của cả bảng
- D. Trả về tất cả các dòng của bảng `tuition`

---

### Câu 15 *(JOIN, subquery, CTE, window function)*
Câu nào lấy đúng những học viên **chưa có bất kỳ khoản đóng học phí nào**? Phần đầu là `SELECT s.name FROM student s`.

- A. `JOIN tuition t ON t.student_id = s.id WHERE t.id IS NULL`
- B. `LEFT JOIN tuition t ON t.student_id = s.id AND t.id IS NULL`
- C. `LEFT JOIN tuition t ON t.student_id = s.id WHERE t.id = NULL`
- D. `LEFT JOIN tuition t ON t.student_id = s.id WHERE t.id IS NULL`

---

### Câu 16 *(JOIN, subquery, CTE, window function)*
Câu sau trả về những ai?

```sql
WITH tong_hp AS (
    SELECT student_id, SUM(amount) AS tong
    FROM tuition
    WHERE status = 'PAID'
    GROUP BY student_id
)
SELECT s.name
FROM tong_hp h JOIN student s ON s.id = h.student_id
WHERE h.tong = (SELECT MAX(tong) FROM tong_hp)
ORDER BY s.name;
```

- A. Khoa
- B. Linh
- C. Khoa, Linh
- D. Báo lỗi vì CTE `tong_hp` được dùng hai lần

---

### Câu 17 *(JOIN, subquery, CTE, window function)*
Cột `da_dong` của **Linh** và **Phúc** lần lượt là gì?

```sql
SELECT s.name,
       (SELECT SUM(t.amount) FROM tuition t
        WHERE t.student_id = s.id AND t.status = 'PAID') AS da_dong
FROM student s
ORDER BY s.id;
```

- A. `1400` và `NULL`
- B. `1000` và `NULL`
- C. `1000` và `0`
- D. `1400` và `0`

---

### Câu 18 *(JOIN, subquery, CTE, window function)*
Câu truy vấn sau trả về bao nhiêu dòng?

```sql
SELECT s.name
FROM student s
JOIN tuition t ON t.student_id = s.id
WHERE t.amount >= 400
ORDER BY s.name;
```

- A. 5
- B. 3
- C. 4
- D. 6

---

### Câu 19 *(JOIN, subquery, CTE, window function)*
Câu truy vấn sau trả về bao nhiêu?

```sql
SELECT COUNT(*)
FROM student s JOIN tuition t
WHERE t.status = 'PAID';
```

- A. 5
- B. 6
- C. Báo lỗi vì thiếu điều kiện `ON`
- D. 25

---

### Câu 20 *(JOIN, subquery, CTE, window function)*
Câu truy vấn sau trả về kết quả thế nào?

```sql
SELECT s.name, COUNT(t.id) AS so_lan
FROM student s
LEFT JOIN tuition t ON t.student_id = s.id
WHERE t.status = 'PAID'
GROUP BY s.id, s.name
ORDER BY s.id;
```

- A. 5 dòng, Phúc có `so_lan` là 0
- B. 5 dòng, Phúc có `so_lan` là `NULL`
- C. 4 dòng, không có Phúc
- D. 4 dòng, Linh có `so_lan` là 2

---

### Câu 21 *(JOIN, subquery, CTE, window function)*
Muốn sửa Câu 20 sao cho vẫn giữ lại Phúc với `so_lan = 0`. Sửa thế nào?

- A. Đổi `COUNT(t.id)` thành `COUNT(*)`
- B. Chuyển điều kiện `t.status = 'PAID'` từ `WHERE` lên mệnh đề `ON`
- C. Đổi `LEFT JOIN` thành `RIGHT JOIN`
- D. Thêm `t.status` vào `GROUP BY`

---

### Câu 22 *(JOIN, subquery, CTE, window function)*
Câu truy vấn đệ quy sau trả về gì?

```sql
WITH RECURSIVE cay AS (
    SELECT id, name, 0 AS cap FROM student WHERE id = 1
    UNION ALL
    SELECT s.id, s.name, cay.cap + 1
    FROM student s JOIN cay ON s.mentor_id = cay.id
)
SELECT name, cap FROM cay ORDER BY cap, id;
```

- A. 5 dòng, Phúc có `cap` là 3
- B. 5 dòng, Phúc có `cap` là 2
- C. 4 dòng, không có Phúc
- D. Lặp vô hạn rồi báo lỗi

---

### Câu 23 *(JOIN, subquery, CTE, window function)*
Cột `luy_ke` lần lượt ra gì, và cột `tong_chung` ở dòng đầu tiên là bao nhiêu?

```sql
SELECT id, amount,
       SUM(amount) OVER (ORDER BY id) AS luy_ke,
       SUM(amount) OVER () AS tong_chung
FROM tuition
WHERE id IN (201, 202, 206)
ORDER BY id;
```

- A. `1300, 1300, 1300` và `1300`
- B. `400, 600, 300` và `400`
- C. `400, 1000, 1300` và `400`
- D. `400, 1000, 1300` và `1300`

---

### Câu 24 *(JOIN, subquery, CTE, window function)*
Dòng của **Phúc** trong kết quả có `so_khoan` bằng bao nhiêu?

```sql
SELECT s.name, COUNT(*) AS so_khoan
FROM student s
LEFT JOIN tuition t ON t.student_id = s.id
GROUP BY s.id, s.name
ORDER BY s.id;
```

- A. 0
- B. `NULL`
- C. 1
- D. Không có dòng của Phúc

---

### Câu 25 *(JOIN, subquery, CTE, window function)*
Muốn lấy những học viên chưa làm mentor cho ai. Câu sau trả về gì?

```sql
SELECT name FROM student
WHERE id NOT IN (SELECT mentor_id FROM student)
ORDER BY id;
```

- A. Minh, Phúc
- B. Không có dòng nào
- C. Khoa, Linh, Ngọc
- D. Báo lỗi vì cột `mentor_id` chứa `NULL`

---

### Câu 26 *(JOIN, subquery, CTE, window function)*
Dòng của khoản **206 (`amount = 300`)** có `rn, rk, drk` lần lượt là gì?

```sql
SELECT id, amount,
       ROW_NUMBER() OVER (ORDER BY amount DESC) AS rn,
       RANK() OVER (ORDER BY amount DESC) AS rk,
       DENSE_RANK() OVER (ORDER BY amount DESC) AS drk
FROM tuition
ORDER BY amount DESC, id;
```

- A. `6, 6, 4`
- B. `6, 5, 4`
- C. `6, 6, 6`
- D. `4, 4, 4`

---

### Câu 27 *(Thiết kế CSDL)*
Đoạn lệnh sau chạy xong, câu `SELECT` cuối trả về bao nhiêu?

```sql
CREATE TABLE member (
    id INT NOT NULL PRIMARY KEY,
    card_no VARCHAR(20) NULL,
    CONSTRAINT uk_member_card UNIQUE (card_no)
);
INSERT INTO member VALUES (1, NULL), (2, NULL), (3, NULL), (4, 'C01');
SELECT COUNT(*) FROM member;
```

- A. 2
- B. 1
- C. Báo lỗi trùng `uk_member_card`
- D. 4

---

### Câu 28 *(SELECT, hàm, gom nhóm)*
Câu sau trả về hai giá trị nào?

```sql
SELECT DATE_ADD('2024-01-31', INTERVAL 1 MONTH), DATEDIFF('2024-03-01', '2024-02-01');
```

- A. `2024-02-28` và `28`
- B. `2024-02-29` và `29`
- C. `2024-03-02` và `29`
- D. `2024-02-29` và `30`

---

### Câu 29 *(Index và EXPLAIN)*
Chạy `EXPLAIN` cho một câu `SELECT` trên bảng `invoice` có 500.000 dòng, thấy `type = ALL`, `key = NULL`, `rows = 498200`. Kết luận nào đúng?

- A. Câu truy vấn chắc chắn trả về 498.200 dòng kết quả
- B. MariaDB đang sử dụng toàn bộ các index có trên bảng `invoice`
- C. MariaDB phải quét toàn bảng (ước lượng đọc khoảng 498.200 dòng) rồi mới lọc
- D. Bảng bị hỏng index nên không lọc được theo điều kiện `WHERE`

---

### Câu 30 *(Ôn tập Java Core)*
Đoạn code sau in ra gì?

```java
class Parent {
    Parent() { System.out.print(tag() + " "); }
    String tag() { return "P"; }
}
class Child extends Parent {
    private int level = 5;
    Child() { System.out.print(level); }
    @Override String tag() { return "C" + level; }
}
new Child();
```

- A. `C0 5`
- B. `C5 5`
- C. `P 5`
- D. `Cnull 5`

---

### Câu 31 *(SELECT, hàm, gom nhóm)*
Câu sau trả về hai giá trị nào?

**Bảng `user_info`**

| id | full_name | nickname |
|---:|---|---|
| 1 | Hùng | `NULL` |

```sql
SELECT CONCAT(full_name, ' (', nickname, ')'),
       CONCAT(full_name, ' (', COALESCE(nickname, 'trống'), ')')
FROM user_info;
```

- A. `Hùng ()` và `Hùng (trống)`
- B. `Hùng (NULL)` và `Hùng (trống)`
- C. `NULL` và `Hùng (trống)`
- D. `NULL` và `NULL`

---

### Câu 32 *(Index và EXPLAIN)*
Cột `tax_code VARCHAR(20)` của bảng `company` đã có index. Phần đầu các câu là `SELECT * FROM company`. Câu nào buộc MariaDB phải quét toàn bảng (`type = ALL`)?

- A. `WHERE tax_code = '0101234567'`
- B. `WHERE tax_code IN ('0101234567', '0309876543')`
- C. `WHERE tax_code = 101234567`
- D. `WHERE tax_code LIKE '0101%'`

---

### Câu 33 *(SELECT, hàm, gom nhóm)*
API trả danh sách sách, **mỗi trang 15 dòng**, trang đầu là **trang 1**. Lấy **trang 5** thì viết thế nào?

- A. `LIMIT 15 OFFSET 75`
- B. `LIMIT 15 OFFSET 60`
- C. `LIMIT 60 OFFSET 15`
- D. `LIMIT 75 OFFSET 15`

---

### Câu 34 *(Index và EXPLAIN)*
Phát biểu nào **ĐÚNG** về B-tree index trong InnoDB (MariaDB)?

- A. Index lưu sẵn kết quả các câu `SELECT` đã chạy như bộ nhớ cache
- B. Các giá trị khóa được sắp thứ tự trong cây cân bằng, giúp dò vài tầng thay vì quét hết bảng, và dùng được cho `=`, khoảng (`>`, `<`, `BETWEEN`), `LIKE 'abc%'`, `ORDER BY`
- C. Index chỉ nằm trên RAM, tắt server là mất và phải tạo lại
- D. Thêm càng nhiều index thì cả `SELECT` lẫn `INSERT/UPDATE/DELETE` đều chạy nhanh hơn

---

### Câu 35 *(Kiểu dữ liệu, tạo bảng, ghi dữ liệu)*
Đoạn lệnh sau chạy thì kết quả ra sao?

```sql
CREATE TABLE coupon (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(4) NOT NULL
);
INSERT INTO coupon (code) VALUES ('SALE50');
SELECT COUNT(*) FROM coupon;
```

- A. Lưu `'SALE'`, `COUNT(*)` ra 1
- B. Lưu `'SALE50'`, `COUNT(*)` ra 1
- C. Lưu chuỗi rỗng, `COUNT(*)` ra 1
- D. Báo lỗi, `COUNT(*)` ra 0

---

### Câu 36 *(Thiết kế CSDL)*
Bảng `course` đã có cột `price`. Tại sao bảng `enrollment` (đăng ký khóa học) vẫn lưu thêm cột `paid_price`?

- A. Để tránh phải `JOIN` sang `course` khi đếm số học viên
- B. Để giữ đúng mức học phí tại thời điểm đăng ký, dù sau này giá khóa học thay đổi
- C. Vì `course.price` có thể trùng nhau giữa nhiều khóa học
- D. Vì chuẩn 3NF bắt buộc bảng con phải sao chép cột giá từ bảng cha

---

### Câu 37 *(Kiểu dữ liệu, tạo bảng, ghi dữ liệu)*
Cột `code` của bảng `voucher` có ràng buộc `UNIQUE`, và đang có sẵn 1 dòng `(1, 'TET26', 'Tết')`. Đoạn lệnh sau chạy thì sao?

```sql
INSERT INTO voucher (code, note)
VALUES ('HE26', 'Hè'), ('THU26', 'Thu'), ('TET26', 'Trùng'), ('DONG26', 'Đông');
SELECT COUNT(*) FROM voucher;
```

- A. Báo lỗi, `COUNT(*)` ra 1
- B. Báo lỗi, `COUNT(*)` ra 3
- C. Báo lỗi, `COUNT(*)` ra 4
- D. Không lỗi, `COUNT(*)` ra 4

---

### Câu 38 *(Ôn tập Java Core)*
Đoạn code sau in ra gì?

```java
int a = 9, b = 4;
double r = a / b;
System.out.println(r + " " + (double) a / b + " " + (-9 / 4) + " " + (9 % 4));
```

- A. `2.25 2.25 -2 1`
- B. `2.0 2.25 -3 1`
- C. `2.0 2.25 -2 1`
- D. `2.0 2.0 -2 1`

---

### Câu 39 *(Thiết kế CSDL)*
Bảng `doctor (id, full_name, clinic_id, clinic_address)` có khóa chính là `id`. Biết mỗi phòng khám (`clinic_id`) có một địa chỉ (`clinic_address`). Bảng này vi phạm chuẩn hóa nào?

- A. 1NF
- B. 3NF
- C. 2NF
- D. Không vi phạm

---

### Câu 40 *(SELECT, hàm, gom nhóm)*
Cột `shipped_at` có kiểu `DATETIME`. Câu truy vấn sau đếm được bao nhiêu dòng?

**Bảng `shipment`**

| id | shipped_at |
|---:|---|
| 1 | 2026-06-29 14:00:00 |
| 2 | 2026-06-30 00:00:00 |
| 3 | 2026-06-30 08:30:00 |
| 4 | 2026-06-30 22:45:00 |
| 5 | 2026-07-01 00:00:00 |

```sql
SELECT COUNT(*) FROM shipment
WHERE shipped_at BETWEEN '2026-06-01' AND '2026-06-30';
```

- A. 2
- B. 4
- C. 3
- D. 1

---

### Câu 41 *(Kiểu dữ liệu, tạo bảng, ghi dữ liệu)*
Đoạn lệnh sau chạy xong, câu `SELECT` cuối trả về gì?

```sql
CREATE TABLE ticket (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    priority VARCHAR(10) NOT NULL DEFAULT 'LOW'
);
ALTER TABLE ticket MODIFY COLUMN priority VARCHAR(20);
INSERT INTO ticket (title) VALUES ('Lỗi thanh toán');
SELECT priority FROM ticket;
```

- A. `LOW`
- B. Chuỗi rỗng
- C. `NULL`
- D. Báo lỗi ở câu `INSERT`

---

### Câu 42 *(Index và EXPLAIN)*
Câu sau chạy tần suất cao và đang chậm. Nên thêm composite index nào để vừa lọc nhanh vừa bỏ được `Using filesort`?

```sql
SELECT id, amount FROM payment
WHERE user_id = 99 AND method = 'VNPAY'
ORDER BY created_at DESC
LIMIT 10;
```

- A. `(created_at, user_id, method)`
- B. `(method)`
- C. `(created_at)`
- D. `(user_id, method, created_at)`

---

### Câu 43 *(Ôn tập Java Core)*
Đoạn code sau in ra gì?

```java
static String fallback() {
    System.out.print("fb ");
    return "guest";
}
Optional<String> user = Optional.of("Linh");
System.out.print(user.orElseGet(() -> fallback()) + " ");
System.out.print(user.orElse(fallback()));
```

- A. `Linh Linh`
- B. `Linh fb Linh`
- C. `fb Linh Linh`
- D. `fb Linh fb Linh`

---

### Câu 44 *(Thiết kế CSDL)*
Đoạn lệnh sau chạy xong thì sao?

```sql
CREATE TABLE department (id INT NOT NULL PRIMARY KEY);
CREATE TABLE emp (
    id INT NOT NULL PRIMARY KEY,
    dept_id INT NOT NULL,
    CONSTRAINT fk_emp_dept FOREIGN KEY (dept_id) REFERENCES department (id)
);
INSERT INTO department VALUES (1), (2);
INSERT INTO emp VALUES (10, 1), (11, 1), (12, 2);
DELETE FROM department WHERE id = 1;
SELECT COUNT(*) FROM emp;
```

- A. Không lỗi, `COUNT(*)` ra 1
- B. Không lỗi, `COUNT(*)` ra 0
- C. Báo lỗi ở câu `DELETE`, `COUNT(*)` ra 1
- D. Báo lỗi ở câu `DELETE`, `COUNT(*)` vẫn ra 3

---

### Câu 45 *(SELECT, hàm, gom nhóm)*
Câu sau trả về ba giá trị nào?

**Bảng `review`**

| id | customer | rating |
|---:|---|---:|
| 1 | An | 4 |
| 2 | Bình | `NULL` |
| 3 | Chi | 5 |
| 4 | Dũng | `NULL` |
| 5 | Hà | 3 |

```sql
SELECT COUNT(*), COUNT(rating), AVG(rating) FROM review;
```

- A. `5, 3, 4.0000`
- B. `5, 5, 2.4000`
- C. `3, 3, 4.0000`
- D. `5, 3, 2.4000`

---

### Câu 46 *(Kiểu dữ liệu, tạo bảng, ghi dữ liệu)*
Cột `salary` lưu số tiền có tối đa 2 chữ số sau dấu phẩy, yêu cầu cộng trừ chính xác tuyệt đối không sai số dấu phẩy động. Nên chọn kiểu dữ liệu nào?

- A. `FLOAT`
- B. `DOUBLE`
- C. `DECIMAL(15, 2)`
- D. `VARCHAR(20)`

---

### Câu 47 *(Ôn tập Java Core)*
Đoạn code sau in ra gì?

```java
static void show(double x) { System.out.print("double "); }
static void show(Integer x) { System.out.print("Integer "); }
static void show(Object x) { System.out.print("Object "); }

show(10);
show(Integer.valueOf(10));
show("10");
```

- A. `Integer Integer Object`
- B. `double Integer Object`
- C. `Object Integer Object`
- D. Lỗi biên dịch

---

### Câu 48 *(Index và EXPLAIN)*
Bảng `book` có ràng buộc `UNIQUE` trên cột `isbn` (mã dạng `VN-2026-001`). Phần đầu các câu là `SELECT * FROM book`. Câu nào **dùng được** index của ràng buộc này?

- A. `WHERE isbn LIKE '%-001'`
- B. `WHERE LOWER(isbn) = 'vn-2026-001'`
- C. `WHERE LEFT(isbn, 7) = 'VN-2026'`
- D. `WHERE isbn LIKE 'VN-2026%'`

---

### Câu 49 *(Ôn tập Java Core)*
Đoạn code sau in ra gì?

```java
boolean found = Stream.of(3, 5, 6, 8, 9)
    .filter(x -> {
        System.out.print(x + " ");
        return x % 2 == 0;
    })
    .anyMatch(x -> x > 5);
System.out.println(found);
```

- A. `3 5 6 8 9 true`
- B. `6 true`
- C. `3 5 6 true`
- D. `3 5 6 8 true`

---

### Câu 50 *(Index và EXPLAIN)*
Bảng `booking` có index `ix_booking_room_date (room_id, check_in_date)`. Phần đầu các câu là `SELECT * FROM booking`. Câu nào **KHÔNG** dùng được index này để lọc?

- A. `WHERE check_in_date = '2026-07-01'`
- B. `WHERE room_id = 10`
- C. `WHERE room_id = 10 AND check_in_date >= '2026-07-01'`
- D. `WHERE room_id IN (10, 11)`

---

### Câu 51 *(Thiết kế CSDL)*
Bảng `citizen_card` có cột `citizen_id` trỏ sang bảng `citizen`. Mỗi công dân chỉ được có **tối đa 1** thẻ căn cước. Ràng buộc nào trên `citizen_card.citizen_id` bảo đảm điều này?

- A. Chỉ cần `FOREIGN KEY (citizen_id) REFERENCES citizen(id)`
- B. `NOT NULL` trên `citizen_id`
- C. `UNIQUE` trên `citizen_id` (kết hợp với khóa ngoại)
- D. Tạo index thường (`INDEX`) trên `citizen_id`

---

### Câu 52 *(Thiết kế CSDL)*
Một sinh viên (`student`) có thể tham gia nhiều câu lạc bộ (`club`), và một câu lạc bộ có nhiều sinh viên. Thiết kế nào chuẩn nhất?

- A. Thêm cột `club_ids VARCHAR(255)` lưu `'1,4,7'` trong bảng `student`
- B. Thêm cột `club_id` trong bảng `student`
- C. Thêm cột `student_id` trong bảng `club`
- D. Tạo bảng trung gian `student_club (student_id, club_id)` có khóa chính gồm hai cột và hai khóa ngoại

---

### Câu 53 *(Thiết kế CSDL)*
Mỗi bài viết (`post`) bắt buộc thuộc về **đúng 1** chuyên mục (`category`); một chuyên mục có thể có nhiều bài viết. Khóa ngoại đặt thế nào?

- A. `post.category_id`, `NOT NULL`
- B. `post.category_id`, cho phép `NULL`
- C. `category.post_id`, `NOT NULL`
- D. Tạo bảng trung gian `category_post`

---

### Câu 54 *(Kiểu dữ liệu, tạo bảng, ghi dữ liệu)*
Định xóa 1 mặt hàng nhưng quên `WHERE`, rồi vội chạy `ROLLBACK` ngay. Kết nối đang bật `auto-commit` (mặc định). Câu `SELECT` cuối ra bao nhiêu?

**Bảng `item`**

| id | name | qty |
|---:|---|---:|
| 1 | Bút | 10 |
| 2 | Vở | 20 |
| 3 | Thước | 30 |

```sql
DELETE FROM item;
ROLLBACK;
SELECT COUNT(*) FROM item;
```

- A. 3
- B. 0
- C. Báo lỗi ở `ROLLBACK`
- D. Báo lỗi vì `DELETE` không có `WHERE`

---

### Câu 55 *(Thiết kế CSDL)*
Bảng `project_member (project_id, employee_id, role, employee_email)` có khóa chính phức hợp `(project_id, employee_id)`. Bảng này vi phạm chuẩn hóa nào?

- A. 1NF
- B. 3NF
- C. Không vi phạm
- D. 2NF

---

### Câu 56 *(SELECT, hàm, gom nhóm)*
Muốn lấy vận động viên có thời gian chạy ít nhất. Câu sau trả về ai trên MariaDB?

**Bảng `runner`**

| id | name | seconds |
|---:|---|---:|
| 1 | An | 14 |
| 2 | Bình | 11 |
| 3 | Chi | `NULL` |
| 4 | Dũng | 12 |

```sql
SELECT name FROM runner ORDER BY seconds ASC LIMIT 1;
```

- A. Chi
- B. Bình
- C. An
- D. Không trả về dòng nào

---

### Câu 57 *(SELECT, hàm, gom nhóm)*
Câu sau chạy trên bảng `invoice_line (invoice_id, qty, price)` thì sao?

```sql
SELECT invoice_id, qty * price AS line_total
FROM invoice_line
WHERE line_total >= 500000
ORDER BY line_total DESC;
```

- A. Trả về các dòng có thành tiền >= 500000
- B. Trả về mọi dòng của bảng
- C. Trả về 0 dòng
- D. Báo lỗi `Unknown column`

---

### Câu 58 *(Index và EXPLAIN)*
Chạy `EXPLAIN SELECT check_in_date FROM booking WHERE room_id = 10;` trên bảng có index `(room_id, check_in_date)`, cột `Extra` hiện `Using index`. Nghĩa là gì?

- A. MariaDB dùng index để lọc `WHERE` nhưng vẫn phải quay về đọc bảng gốc lấy `check_in_date`
- B. Tất cả các cột câu truy vấn cần đều đã nằm sẵn trong index (covering index), khỏi đọc bảng gốc
- C. MariaDB tự tạo một index tạm cho câu này
- D. MariaDB gợi ý nên thêm index mới

---

### Câu 59 *(Ôn tập Java Core)*
Đoạn code sau in ra gì?

```java
Integer x = 100, y = 100;
Integer m = 200, n = 200;
Long a = 100L;
System.out.println((x == y) + " " + (m == n) + " " + m.equals(n) + " " + a.equals(x));
```

- A. `true false true false`
- B. `true true true false`
- C. `true false true true`
- D. `false false true false`

---

### Câu 60 *(Transaction)*
Hai phiên điều chuyển hàng ngược chiều nhau theo đúng thứ tự sau. Sau câu cuối của phiên B thì điều gì xảy ra?

**Bảng `inventory`**

| id | qty |
|---:|---:|
| 1 | 50 |
| 2 | 50 |

```sql
-- Phiên A
START TRANSACTION;
UPDATE inventory SET qty = qty - 5 WHERE id = 1;
-- Phiên B
START TRANSACTION;
UPDATE inventory SET qty = qty - 10 WHERE id = 2;
-- Phiên A
UPDATE inventory SET qty = qty + 5 WHERE id = 2;
-- Phiên B
UPDATE inventory SET qty = qty + 10 WHERE id = 1;
```

- A. Cả hai phiên đứng chờ nhau mãi mãi đến khi khởi động lại server
- B. Cả hai phiên cùng bị `ROLLBACK`
- C. InnoDB phát hiện Deadlock ngay, hủy (`ROLLBACK`) một phiên với lỗi 1213 để phiên còn lại chạy tiếp
- D. Phiên B chạy xong trước rồi phiên A mới chạy tiếp

# Đáp án & Giải thích — Đề thi thử Gate 2 (Lần 2 — Bản biến thể)

> **Cảnh báo:** Chỉ mở file này sau khi bạn đã tự làm xong [de_thi_thu_gate_2_bien_the.md](file:///Users/hungtv/Documents/workplace/area-be/maria-db/practice/de_thi_thu_gate_2_bien_the.md)!

## Bảng đáp án nhanh (60 câu)

| Câu | ĐA | Câu | ĐA | Câu | ĐA | Câu | ĐA | Câu | ĐA | Câu | ĐA |
|---:|:---:|---:|:---:|---:|:---:|---:|:---:|---:|:---:|---:|:---:|
| 1 | **B** | 11 | **A** | 21 | **B** | 31 | **C** | 41 | **C** | 51 | **C** |
| 2 | **A** | 12 | **D** | 22 | **A** | 32 | **C** | 42 | **D** | 52 | **D** |
| 3 | **D** | 13 | **C** | 23 | **D** | 33 | **B** | 43 | **B** | 53 | **A** |
| 4 | **C** | 14 | **B** | 24 | **C** | 34 | **B** | 44 | **D** | 54 | **B** |
| 5 | **B** | 15 | **D** | 25 | **B** | 35 | **D** | 45 | **A** | 55 | **D** |
| 6 | **B** | 16 | **C** | 26 | **A** | 36 | **B** | 46 | **C** | 56 | **A** |
| 7 | **A** | 17 | **B** | 27 | **D** | 37 | **A** | 47 | **B** | 57 | **D** |
| 8 | **C** | 18 | **A** | 28 | **B** | 38 | **C** | 48 | **D** | 58 | **B** |
| 9 | **C** | 19 | **D** | 29 | **C** | 39 | **B** | 49 | **C** | 59 | **A** |
| 10 | **D** | 20 | **C** | 30 | **A** | 40 | **A** | 50 | **A** | 60 | **C** |

---

## Giải thích chi tiết từng câu

- **Câu 1 (B — `aria|1|4|d`):** Chỉ số chuỗi `"mariadb11"` bắt đầu từ 0: `0:m, 1:a, 2:r, 3:i, 4:a, 5:d...`. `substring(1, 5)` lấy từ chỉ số 1 đến *trước* 5 là `"aria"`; `indexOf('a')` = 1; `lastIndexOf('a')` = 4; `charAt(5)` = `'d'`.
- **Câu 2 (A — `3`):** Mọi phép so sánh với `NULL` (`NULL <> 'HCM'`) đều ra `NULL` (UNKNOWN), không được `WHERE` giữ lại. Loại 2 dòng HCM và 2 dòng `NULL`, còn Lan (Hà Nội), Tuấn (Đà Nẵng), Khánh (Cần Thơ) = 3.
- **Câu 3 (D — `2`):** `CREATE INDEX` là câu DDL nên **tự động `COMMIT`** giao dịch đang mở trước khi chạy. Do đó `DELETE` 2 dòng (3, 4) đã được ghi hẳn, `ROLLBACK` sau đó không gỡ được gì.
- **Câu 4 (C — `end 20`):** Khi gặp `return x;`, Java đánh giá giá trị trả về là `20` và lưu tạm lại rồi mới chạy `finally`. Trong `finally`, việc gán `x = 30` không đổi giá trị `20` đã lưu; `"end "` được in trước khi `calc()` trả về `20` cho `println`.
- **Câu 5 (B — `3`):** `UNION` loại bỏ mọi dòng trùng lặp kể cả trong nội bộ từng bảng, chỉ còn 3 thành phố khác nhau: HCM, Cần Thơ, Đà Nẵng. (`UNION ALL` mới giữ đủ 4 + 3 = 7).
- **Câu 6 (B — `slow_query_log = ON, long_query_time = 2`):** Slow query log chỉ ghi các câu vượt ngưỡng thời gian. `general_log` ghi mọi câu nên cực nặng; `max_statement_time` ngắt câu chạy quá giờ chứ không log.
- **Câu 7 (A — `500`):** Ở mức mặc định `REPEATABLE READ`, câu `SELECT` đầu tiên chụp lại snapshot (500); mọi `SELECT` thường tiếp theo trong cùng giao dịch đều đọc bản snapshot này, không thấy bản 800 của phiên B.
- **Câu 8 (C — `700`):** `UPDATE` không đọc snapshot mà đọc **bản mới nhất đã commit** (800) và khóa dòng đó, tính `800 - 100 = 700` rồi phiên A thấy thay đổi của chính mình. *(Đúng với cấu hình mặc định MariaDB 11.4).*
- **Câu 9 (C — Đứng chờ phiên B / lỗi 1205):** Khác với `SELECT` thường (MVCC không khóa), `SELECT ... FOR UPDATE` phải xin khóa ghi trên dòng `id = 1` đang bị phiên B giữ, nên phiên A bị chặn chờ; vượt `innodb_lock_wait_timeout` thì báo lỗi 1205.
- **Câu 10 (D — Đổi sang `READ COMMITTED`):** Cả `REPEATABLE READ` lẫn `READ COMMITTED` đều không khóa dòng khi đọc `SELECT` thường, nên 2 request vẫn cùng đọc 500 rồi cùng ghi 600. Ba cách còn lại (atomic update, `FOR UPDATE`, optimistic lock `@Version`) đều xử lý được lost update.
- **Câu 11 (A — `2 8 9 null 9`):** `put("math", 9)` ghi đè và trả giá trị cũ `8`. `putIfAbsent("math", 10)` thấy khóa đã có nên **không ghi đè** và trả giá trị hiện tại `9`. `putIfAbsent("phys", 7)` thêm mới và trả `null`.
- **Câu 12 (D — `60 60`):** Gọi method theo cơ chế đa hình (dynamic dispatch) dựa trên object thật lúc chạy là `Truck`. Ép kiểu `(Vehicle)` chỉ đổi kiểu tham chiếu lúc biên dịch, không đổi bản chất object.
- **Câu 13 (C — `GROUP BY branch HAVING COUNT(*) >= 3`):** `WHERE` chạy trước khi gom nhóm nên không dùng được `COUNT(*)`; `HAVING` lọc trên nhóm và bắt buộc đứng sau `GROUP BY`.
- **Câu 14 (B — Báo lỗi):** Window function chỉ được đặt ở `SELECT` và `ORDER BY`, không được dùng trực tiếp trong `WHERE` (lỗi 4015). Muốn lọc phải bọc vào CTE hoặc subquery rồi lọc bên ngoài.
- **Câu 15 (D — `LEFT JOIN ... WHERE t.id IS NULL`):** `LEFT JOIN` giữ học viên không có khoản đóng với cột bảng phải là `NULL`, lọc `WHERE t.id IS NULL` còn đúng Phúc. `= NULL` luôn sai; đặt `t.id IS NULL` ở `ON` giữ cả 5 học viên.
- **Câu 16 (C — `Khoa, Linh`):** Tổng PAID của Khoa = 400 + 600 = 1000, Linh = 1000 (bỏ 204 REFUNDED), Minh = 600, Ngọc = 300. Một CTE dùng lại nhiều lần được trong cùng câu, và so bằng `MAX` lấy đủ cả hai người đồng hạng 1000.
- **Câu 17 (B — `1000` và `NULL`):** Linh chỉ có khoản 203 là PAID (1000). Phúc không có khoản nào, `SUM()` trên tập rỗng luôn trả về `NULL` (muốn ra 0 phải bọc `COALESCE`).
- **Câu 18 (A — `5`):** Có 5 khoản có `amount >= 400` (201, 202 của Khoa; 203, 204 của Linh; 205 của Minh). `JOIN` ra mỗi dòng cho một cặp khớp nên Khoa và Linh đều bị lặp 2 lần -> 5 dòng.
- **Câu 19 (D — `25`):** `JOIN` thiếu `ON` trong MariaDB trở thành `CROSS JOIN`: 5 học viên x 5 khoản PAID = 25 cặp.
- **Câu 20 (C — `4 dòng, không có Phúc`):** `WHERE t.status = 'PAID'` chạy sau `LEFT JOIN`, loại bỏ luôn dòng có `t.status IS NULL` của Phúc (biến `LEFT JOIN` thành `INNER JOIN`).
- **Câu 21 (B — Chuyển `t.status = 'PAID'` lên `ON`):** Đặt điều kiện lọc của bảng phải ở `ON` để quyết định dòng nào được ghép; học viên không ghép được vẫn được `LEFT JOIN` giữ lại và `COUNT(t.id)` ra `0`.
- **Câu 22 (A — `5 dòng, Phúc có cap là 3`):** Khoa (0) -> Linh, Minh (1) -> Ngọc qua Linh (2) -> Phúc qua Ngọc (3).
- **Câu 23 (D — `400, 1000, 1300` và `1300`):** Có `ORDER BY id` trong `OVER` sẽ cộng dồn theo thứ tự (400, 1000, 1300). `OVER ()` không có `ORDER BY` tính tổng toàn bộ tập 3 dòng (1300) cho mọi dòng.
- **Câu 24 (C — `1`):** `LEFT JOIN` vẫn sinh ra 1 dòng cho Phúc (với các cột của `tuition` là `NULL`). `COUNT(*)` đếm số dòng nên ra `1`; muốn đếm số khoản phải dùng `COUNT(t.id)` để ra `0`.
- **Câu 25 (B — Không có dòng nào):** Subquery trả `(NULL, 1, 1, 2, 4)` có chứa `NULL`. `id NOT IN (NULL, ...)` tương đương `id <> NULL AND ...`, luôn ra `UNKNOWN` nên không dòng nào thỏa mãn. Phải loại `NULL` trong subquery hoặc dùng `NOT EXISTS`.
- **Câu 26 (A — `6, 6, 4`):** Sắp giảm dần: `1000 (1,1,1)`, `600 (2,2,2)`, `600 (3,2,2)`, `400 (4,4,3)`, `400 (5,4,3)`, `300 (6,6,4)`. `RANK` nhảy qua số hạng bị trùng, còn `DENSE_RANK` không nhảy.
- **Câu 27 (D — `4`):** `UNIQUE` chỉ cấm các giá trị khác `NULL` trùng nhau; nhiều dòng có giá trị `NULL` vẫn hợp lệ.
- **Câu 28 (B — `2024-02-29` và `29`):** Năm 2024 là năm nhuận nên cộng 1 tháng vào 31/01/2024 lùi về cuối tháng là 29/02/2024; khoảng cách đến 01/03/2024 là 29 ngày.
- **Câu 29 (C — Quét toàn bảng ~498.200 dòng):** `type = ALL` là full table scan. Cột `rows` là số dòng MariaDB **ước lượng phải đọc**, không phải số dòng trả về.
- **Câu 30 (A — `C0 5`):** Constructor `Parent()` chạy trước khi field `level = 5` của `Child` được gán giá trị, lúc đó `level` mang giá trị mặc định của `int` là `0`. `tag()` bị override nên chạy bản của `Child` -> `"C0 "`, sau đó mới gán `level = 5` và in `5`.
- **Câu 31 (C — `NULL` và `Hùng (trống)`):** Chỉ cần một tham số là `NULL`, `CONCAT` trả về `NULL`. `COALESCE` thay `NULL` bằng `'trống'` trước khi nối.
- **Câu 32 (C — `WHERE tax_code = 101234567`):** So cột chuỗi `VARCHAR` với giá trị số buộc MariaDB ép kiểu từng dòng sang số, làm mất tác dụng index (`type = ALL`).
- **Câu 33 (B — `LIMIT 15 OFFSET 60`):** `OFFSET = (trang - 1) * cỡ trang = (5 - 1) * 15 = 60`, lấy `15` dòng tiếp theo (từ dòng 61 đến 75).
- **Câu 34 (B — Khóa sắp thứ tự trong cây cân bằng...):** B-tree nằm trên đĩa (được cache dần vào buffer pool trên RAM khi dùng) và thêm nhiều index sẽ làm chậm các lệnh ghi (`INSERT/UPDATE/DELETE`) vì phải cập nhật cả index.
- **Câu 35 (D — Báo lỗi, `COUNT(*)` ra 0):** Strict mode mặc định của MariaDB 11.4 từ chối chuỗi dài hơn `VARCHAR(4)` với lỗi 1406 và không ghi dòng nào.
- **Câu 36 (B — Giữ đúng mức học phí lúc đăng ký):** `paid_price` lưu sự kiện lịch sử tại thời điểm giao dịch, không phải dữ liệu dư thừa vi phạm chuẩn hóa.
- **Câu 37 (A — Báo lỗi, `COUNT(*)` ra 1):** Một câu `INSERT` nhiều dòng có tính nguyên tử trong InnoDB: gặp lỗi 1062 ở dòng thứ 3 thì cả câu bị hủy (gồm cả 2 dòng đã chèn trước đó).
- **Câu 38 (C — `2.0 2.25 -2 1`):** `9 / 4` là phép chia nguyên ra `2` rồi mới ép thành `2.0`; `(double) a / b` chia thực ra `2.25`; chia nguyên số âm cắt phần lẻ về phía 0 (`-9 / 4 = -2`).
- **Câu 39 (B — `3NF`):** `clinic_address` phụ thuộc `clinic_id`, mà `clinic_id` phụ thuộc khóa chính `id` (phụ thuộc bắc cầu qua cột không khóa -> vi phạm 3NF).
- **Câu 40 (A — `2`):** `'2026-06-30'` khi so với `DATETIME` được hiểu là `2026-06-30 00:00:00`, nên chỉ lấy được dòng 1 và 2, bỏ sót hai đơn lúc 08:30 và 22:45. Đúng phải dùng `>= '2026-06-01' AND shipped_at < '2026-07-01'`.
- **Câu 41 (C — `NULL`):** `MODIFY COLUMN` thay toàn bộ định nghĩa cột; viết thiếu `NOT NULL DEFAULT 'LOW'` làm cột trở thành cho phép `NULL` và mặc định `NULL`.
- **Câu 42 (D — `(user_id, method, created_at)`):** Đặt các cột lọc bằng `=` trước, cột `ORDER BY` đứng sau để dữ liệu khớp điều kiện đã nằm sẵn theo đúng thứ tự ngày trên index, bỏ được `Using filesort`.
- **Câu 43 (B — `Linh fb Linh`):** `orElseGet` chỉ gọi lambda khi `Optional` rỗng nên in `"Linh "` mà không chạy `fallback()`. `orElse(fallback())` **luôn** thực thi `fallback()` trước (in `"fb "`) dù `user` đã có giá trị, rồi mới in `"Linh"`.
- **Câu 44 (D — Báo lỗi ở `DELETE`, `COUNT(*)` vẫn ra 3):** Không khai báo `ON DELETE` thì mặc định là `RESTRICT` (chặn xóa cha khi còn con, lỗi 1451), nên không có dòng nào bị xóa.
- **Câu 45 (A — `5, 3, 4.0000`):** `COUNT(*)` đếm đủ 5 dòng; `COUNT(rating)` và `AVG(rating)` bỏ qua `NULL`: `(4 + 5 + 3) / 3 = 4.0000`.
- **Câu 46 (C — `DECIMAL(15, 2)`):** `FLOAT`/`DOUBLE` lưu số thực nhị phân bị sai số (vd `0.1 + 0.2 = 0.30000000000000004`); tiền tệ bắt buộc dùng `DECIMAL`.
- **Câu 47 (B — `double Integer Object`):** Thứ tự chọn overload lúc biên dịch: đúng kiểu -> nới rộng kiểu nguyên thủy (`int` -> `double`) -> autoboxing (`Integer`). Do đó `show(10)` chọn `double`, `show(Integer.valueOf(10))` khớp đúng `Integer`.
- **Câu 48 (D — `WHERE isbn LIKE 'VN-2026%'`):** `LIKE` có tiền tố cố định dò được theo khoảng trên index (`type = range`). Ký tự `%` ở đầu hoặc bọc hàm (`LOWER`, `LEFT`) quanh cột đều làm mất index (`type = ALL`).
- **Câu 49 (C — `3 5 6 true`):** Stream xử lý lười (lazy) từng phần tử một xuyên suốt pipeline: `3` (loại) -> `5` (loại) -> `6` (qua `filter`, thỏa `anyMatch(x > 5)`) -> dừng ngay, không đụng tới `8` và `9`.
- **Câu 50 (A — `WHERE check_in_date = '2026-07-01'`):** Theo quy tắc Leftmost Prefix, index `(room_id, check_in_date)` không dùng được để lọc nếu bỏ qua cột đầu tiên `room_id`.
- **Câu 51 (C — `UNIQUE` trên `citizen_id`):** Khóa ngoại chỉ bảo đảm `citizen_id` tồn tại ở bảng cha, vẫn cho phép lặp nhiều lần; ràng buộc `UNIQUE` mới chặn thẻ thứ hai (biến 1-n thành 1-1).
- **Câu 52 (D — Bảng trung gian `student_club (student_id, club_id)`):** Quan hệ n-n chuẩn phải tách bảng trung gian với khóa chính phức hợp `(student_id, club_id)` để chống trùng và 2 khóa ngoại.
- **Câu 53 (A — `post.category_id, NOT NULL`):** Quan hệ 1-n đặt khóa ngoại ở phía nhiều (`post`). "Bắt buộc thuộc đúng 1" đòi hỏi `NOT NULL`.
- **Câu 54 (B — `0`):** Khi `auto-commit` bật, `DELETE FROM item;` tự `COMMIT` ngay sau khi chạy xong. `ROLLBACK` phía sau không còn gì để hoàn tác và không báo lỗi.
- **Câu 55 (D — `2NF`):** `employee_email` chỉ phụ thuộc một phần của khóa chính phức hợp `(project_id, employee_id)` (chỉ phụ thuộc `employee_id`) -> phụ thuộc bộ phận, vi phạm 2NF.
- **Câu 56 (A — `Chi`):** MariaDB xếp `NULL` **đứng đầu** khi `ORDER BY ... ASC` (và đứng cuối khi `DESC`). Cần lọc `WHERE seconds IS NOT NULL` trước khi sắp xếp.
- **Câu 57 (D — Báo lỗi `Unknown column`):** Thứ tự thực thi SQL: `FROM` -> `WHERE` -> `GROUP BY` -> `HAVING` -> `SELECT` -> `ORDER BY` -> `LIMIT`. Lúc `WHERE` chạy thì alias `line_total` ở `SELECT` chưa tồn tại (lỗi 1054).
- **Câu 58 (B — Covering index, khỏi đọc bảng gốc):** Cả `room_id` (lọc) và `check_in_date` (trả về) đều có sẵn trong index `(room_id, check_in_date)`, nên InnoDB đọc thẳng từ cây index là đủ.
- **Câu 59 (A — `true false true false`):** `Integer` cache trong khoảng `-128..127` nên `x == y` (100) là `true`, còn `m == n` (200) là `false`. `m.equals(n)` so giá trị ra `true`. `a.equals(x)` so `Long` với `Integer` (khác kiểu) luôn ra `false`.
- **Câu 60 (C — InnoDB phát hiện Deadlock ngay, hủy 1 phiên lỗi 1213):** Hai phiên khóa chéo dòng 1 và 2 tạo vòng chờ. InnoDB phát hiện ngay, `ROLLBACK` một giao dịch (lỗi 1213) để giao dịch còn lại hoàn tất; ứng dụng cần retry và phòng tránh bằng cách khóa theo cùng thứ tự `id`.

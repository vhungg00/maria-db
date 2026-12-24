-- ============================================================================
-- BÀI 5 (Giai đoạn 1): Recursive CTE (Truy vấn cây, đồ thị & chuỗi ngày)
-- Chạy thử: ./run-sql.sh practice/bai_05.sql
-- ============================================================================
-- KIẾN THỨC CỐT LÕI:
--   WITH RECURSIVE ten_cte AS (
--       SELECT ...           -- 1. Anchor member (điểm bắt đầu / gốc)
--       UNION ALL
--       SELECT ...           -- 2. Recursive member (JOIN ngược lại chính ten_cte)
--       FROM bang JOIN ten_cte ON ...
--   )
--   SELECT * FROM ten_cte;
--
--   Ứng dụng thực tế: Cây danh mục nhiều cấp, sơ đồ nhân sự, công thức BOM đa tầng,
--   tìm đường đi/vòng tròn trong đồ thị, và sinh chuỗi ngày liên tục cho biểu đồ!
-- ============================================================================

-- Chạy đoạn setup bảng mẫu dưới đây 1 lần để có dữ liệu cây & BOM thực hành:
CREATE TABLE IF NOT EXISTS cay_danh_muc (
    id INT PRIMARY KEY,
    ten VARCHAR(100) NOT NULL,
    parent_id INT NULL,
    FOREIGN KEY (parent_id) REFERENCES cay_danh_muc(id)
);

INSERT IGNORE INTO cay_danh_muc (id, ten, parent_id) VALUES
    (1, 'Công nghệ', NULL),
    (2, 'Di động', 1),
    (3, 'Máy tính', 1),
    (4, 'Smartphone', 2),
    (5, 'Tablet', 2),
    (6, 'iPhone', 4),
    (7, 'Android', 4),
    (8, 'Laptop', 3),
    (9, 'MacBook', 8);

-- Bảng công thức đa tầng (BOM - dùng cho câu 4, nền tảng cho dự án ERP/F&B!):
CREATE TABLE IF NOT EXISTS bom_cong_thuc (
    thanh_pham VARCHAR(50),
    nguyen_lieu VARCHAR(50),
    so_luong DECIMAL(10, 2),
    PRIMARY KEY (thanh_pham, nguyen_lieu)
);

INSERT IGNORE INTO bom_cong_thuc VALUES
    ('BanhMiDacBiet', 'VoBanhMi', 1),
    ('BanhMiDacBiet', 'SotPate', 50),      -- 50g sốt pate
    ('BanhMiDacBiet', 'ThitXaXiu', 80),    -- 80g thịt xá xíu
    ('SotPate', 'GanHeo', 0.6),            -- 1g sốt pate cần 0.6g gan heo
    ('SotPate', 'Bo', 0.2),                -- 1g sốt pate cần 0.2g bơ
    ('ThitXaXiu', 'ThitBaChi', 1.2),       -- 1g xá xíu cần 1.2g ba chỉ tươi
    ('ThitXaXiu', 'MatOng', 0.1);          -- 1g xá xíu cần 0.1g mật ong

-- ============================================================================
-- BÀI TẬP:

-- Câu 1: Duyệt toàn bộ cây danh mục
-- Dùng WITH RECURSIVE in ra: id, ten, cap_do (gốc = 0), và duong_dan
-- Ví dụ: 'Công nghệ > Di động > Smartphone > iPhone'
-- (Gợi ý: CONCAT(c.duong_dan, ' > ', d.ten), nhớ CAST(... AS CHAR(500)) ở anchor!)
-- Viết SQL bên dưới:


-- Câu 2: Tìm tất cả danh mục con cháu của node id = 2 ('Di động')
-- Viết SQL bên dưới:


-- Câu 3: Sinh chuỗi ngày liên tục (Cực hay dùng cho Dashboard chart!)
-- Dùng WITH RECURSIVE sinh tất cả các ngày từ '2026-05-01' đến '2026-05-07',
-- sau đó LEFT JOIN với bảng don_hang để đếm số đơn hàng MỖI NGÀY
-- (ngày không có đơn vẫn phải hiện ra với so_don = 0!).
-- Viết SQL bên dưới:


-- Câu 4 (Nâng cao — Logic BOM thực tế):
-- Dùng WITH RECURSIVE bung toàn bộ nguyên liệu GỐC (những nguyên liệu không còn là
-- thanh_pham của bất kỳ dòng nào nữa) cần thiết để làm 10 ổ 'BanhMiDacBiet',
-- kèm tổng khối lượng cần dùng cho từng nguyên liệu gốc!
-- Viết SQL bên dưới:

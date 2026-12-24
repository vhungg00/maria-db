#!/usr/bin/env bash
# ==============================================================================
# Dòng 1 ở trên gọi là "Shebang" (#!): báo cho hệ điều hành (macOS/Linux) biết
# cần dùng chương trình `bash` để chạy file này khi bạn gõ `./run-sql.sh`.
# (Trước khi chạy lần đầu, file cần có quyền thực thi: `chmod +x run-sql.sh`)
# ==============================================================================

# "Strict mode" trong Bash — thói quen tốt khi viết shell script chuẩn production:
#   -e : Dừng script NGAY LẬP TỨC nếu có bất kỳ lệnh nào bị lỗi (exit code != 0)
#   -u : Báo lỗi nếu dùng nhầm 1 biến chưa được khai báo (tránh biến rỗng gây hại)
#   -o pipefail : Nếu dùng pipe (cmd1 | cmd2), chỉ cần cmd1 lỗi là cả chuỗi báo lỗi
set -euo pipefail

# Kiểm tra số lượng tham số truyền vào:
#   $#  : tổng số tham số sau tên script (vd: `./run-sql.sh a.sql` => $# = 1)
#   -lt : less than (nhỏ hơn). Nếu nhỏ hơn 1 nghĩa là bạn quên truyền tên file .sql
if [ $# -lt 1 ]; then
  echo "Cách dùng: ./run-sql.sh <đường_dẫn_file.sql>"
  echo "Ví dụ:     ./run-sql.sh practice/bai_01.sql"
  exit 1 # Thoát với mã lỗi 1 (trong Unix: 0 = thành công, khác 0 = có lỗi)
fi

# $1 là tham số thứ nhất bạn gõ sau `./run-sql.sh` (vd: "practice/bai_01.sql")
# Luôn bọc biến trong dấu ngoặc kép "$1" để không lỗi nếu tên file có khoảng trắng
SQL_FILE="$1"

# Kiểm tra file có thực sự tồn tại không:
#   -f : kiểm tra đường dẫn là 1 file thông thường (regular file)
#   !  : phủ định ("nếu KHÔNG tồn tại file $SQL_FILE thì...")
if [ ! -f "$SQL_FILE" ]; then
  echo "Không tìm thấy file: $SQL_FILE"
  exit 1
fi

# `source .env` (viết tắt là `. .env`): đọc và nạp toàn bộ các biến trong file `.env`
# (MARIADB_USER, MARIADB_PASSWORD, MARIADB_DATABASE...) vào phiên chạy hiện tại của script
source .env

# Chạy lệnh `mariadb` bên trong container `learn_mariadb` đang chạy trên Docker:
#   docker exec  : thực thi 1 lệnh bên trong container đang chạy
#   -i           : (interactive) giữ mở luồng nhập chuẩn (stdin) để nhận nội dung từ `< "$SQL_FILE"`
#                  *Lưu ý:* KHÔNG dùng `-t` ở đây vì ta đang đọc từ file, không phải gõ tay!
#   \            : dấu xuống dòng (nối nhiều dòng thành 1 lệnh duy nhất cho dễ đọc)
#   --table      : ép MariaDB in kết quả có khung bảng đẹp (mặc định đọc từ file nó chỉ in tab)
#   -u / -p      : user và password (lưu ý -p viết liền với mật khẩu, không có dấu cách)
#   < "$SQL_FILE": Input Redirection — đẩy toàn bộ nội dung file .sql vào stdin của lệnh mariadb
docker exec -i learn_mariadb \
  mariadb --table \
  -u"${MARIADB_USER}" \
  -p"${MARIADB_PASSWORD}" \
  "${MARIADB_DATABASE}" < "$SQL_FILE"

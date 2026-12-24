# Môi trường học MariaDB + Docker

## 1. Truy cập nhanh giao diện code SQL

- **Trình duyệt (phpMyAdmin):** http://localhost:8080
- **App desktop (DBeaver / TablePlus):**
  - **Host:** `127.0.0.1`
  - **Port:** `3306`
  - **Database:** `hoc_mariadb`
  - **User / Password:** `hocvien` / `hocvienpass`
  - **Root password:** `rootpass`

---

## 2. 4 khái niệm cốt lõi của Docker

- **Image:** Bản cài đặt đóng gói sẵn (ví dụ `mariadb:11.4`), chỉ đọc — giống như file `.dmg` / bộ cài.
- **Container:** Phiên bản đang chạy thực tế từ 1 Image (ví dụ `learn_mariadb`). Xóa container không làm mất Image.
- **Volume:** Ổ đĩa riêng do Docker quản lý để giữ dữ liệu không bị mất khi xóa container (ví dụ `mariadb_data`).
- **Network:** Mạng ảo giúp các container nhìn thấy và gọi nhau bằng tên service (`mariadb`, `phpmyadmin`).

---

## 3. Các lệnh Docker Compose (dùng hàng ngày trong thư mục này)

> Chạy các lệnh dưới đây bên trong thư mục có file `docker-compose.yml`.

| Lệnh | Giải thích |
| --- | --- |
| `docker compose up -d` | Tải image (nếu chưa có), tạo network/volume và chạy tất cả container. Cờ `-d` (*detached*) nghĩa là chạy ngầm để trả lại terminal cho bạn. |
| `docker compose ps` | Xem danh sách và trạng thái (`running`, `healthy`) các container thuộc dự án này. |
| `docker compose logs -f` | Xem log trực tiếp của tất cả container (`-f` = *follow*, tự cập nhật liên tục; nhấn `Ctrl + C` để thoát). |
| `docker compose logs -f mariadb` | Chỉ xem log của riêng service `mariadb` (rất hữu ích khi debug lỗi khởi động hoặc lỗi SQL init). |
| `docker compose stop` | Tạm dừng các container nhưng **không xóa** container (bật lại nhanh bằng `docker compose start`). |
| `docker compose start` | Chạy lại các container đang bị dừng bởi `stop`. |
| `docker compose restart mariadb` | Khởi động lại riêng service `mariadb`. |
| `docker compose down` | Dừng và **xóa** các container + network, nhưng **GIỮ NGUYÊN dữ liệu** trong volume. |
| `docker compose down -v` | Giống `down` nhưng xóa thêm cả **volume dữ liệu** (`-v`). Dùng khi muốn **reset sạch DB** về dữ liệu mẫu ban đầu rồi chạy lại `docker compose up -d`. |

---

## 4. Các lệnh Docker cơ bản quản lý Container

| Lệnh | Giải thích |
| --- | --- |
| `docker ps` | Liệt kê tất cả container **đang chạy** trên toàn máy (kể cả dự án khác). |
| `docker ps -a` | Liệt kê **tất cả** container, bao gồm cả những container đã tắt/dừng (`-a` = *all*). |
| `docker stats` | Xem mức tiêu thụ CPU, RAM, mạng theo thời gian thực của từng container (`Ctrl + C` để thoát). |
| `docker logs learn_mariadb` | Xem toàn bộ nhật ký chạy của container `learn_mariadb`. Thêm `--tail 50` để chỉ xem 50 dòng cuối. |
| `docker exec -it learn_mariadb bash` | Mở terminal (`bash`) chui thẳng vào bên trong container `learn_mariadb` đang chạy (`-i` = giữ luồng nhập, `-t` = cấp giao diện terminal). Gõ `exit` để ra ngoài. |
| `docker stop learn_mariadb` | Tắt 1 container cụ thể theo tên hoặc ID. |
| `docker start learn_mariadb` | Bật lại 1 container đang dừng. |
| `docker rm learn_mariadb` | Xóa 1 container đã dừng (thêm `-f` để ép xóa container đang chạy). |
| `docker inspect learn_mariadb` | Xem toàn bộ thông tin chi tiết (IP, volume gắn vào đâu, biến môi trường...) dưới dạng JSON. |

---

## 5. Quản lý Image, Volume, Network & Dọn dẹp

| Lệnh | Giải thích |
| --- | --- |
| `docker images` | Xem danh sách các Image đã tải về máy và dung lượng từng Image. |
| `docker pull mariadb:11.4` | Chỉ tải Image về máy mà chưa chạy container. |
| `docker rmi <tên_hoặc_id_image>` | Xóa 1 Image không dùng nữa để giải phóng ổ cứng. |
| `docker volume ls` | Liệt kê tất cả Volume đang lưu dữ liệu trên máy. |
| `docker volume rm <tên_volume>` | Xóa 1 Volume cụ thể (chỉ xóa được khi không có container nào đang gắn nó). |
| `docker network ls` | Liệt kê các mạng ảo Docker đang có. |
| `docker system df` | Xem Docker đang chiếm bao nhiêu dung lượng ổ đĩa (Images, Containers, Volumes). |
| `docker system prune` | Dọn dẹp rác (container đã tắt, network không dùng, image mồ côi). **Không** xóa volume dữ liệu trừ khi thêm `--volumes`. |

---

## 6. Lệnh hay dùng riêng với MariaDB trong Docker

### Vào thẳng giao diện dòng lệnh SQL của MariaDB
```bash
docker exec -it learn_mariadb mariadb -uhocvien -phocvienpass hoc_mariadb
```
*(Gõ `SHOW TABLES;` để thử, gõ `EXIT;` để thoát.)*

### Sao lưu (Export/Backup) database ra file `.sql` trên máy Mac
```bash
docker exec learn_mariadb mariadb-dump -uhocvien -phocvienpass hoc_mariadb > backup.sql
```

### Khôi phục (Import) file `.sql` từ máy Mac vào MariaDB trong container
```bash
docker exec -i learn_mariadb mariadb -uhocvien -phocvienpass hoc_mariadb < backup.sql
```

---

## 7. Cài đặt môi trường (tham khảo khi cài máy mới)

```bash
# Cài OrbStack (Docker Engine nhẹ cho macOS)
brew install --cask orbstack

# (Tùy chọn) Cài thêm giao diện desktop DBeaver
brew install --cask dbeaver-community
```

# Bài làm DevOps – ShopLite

Họ tên: Hoàng Anh
Mã sinh viên: B24DTCN300
Lớp: CNTT2
Repository: https://github.com/Anhdozxc/K24_HN_CNTT2_DevOps_DanhGiaNangLuc_02

## Pha 1

- [x] 4.1.1 Git  - [x] 4.1.2 Nginx  - [x] 4.1.3 PostgreSQL
- [x] 4.2.1 Dockerfile  - [x] 4.2.2 docker-compose (phần cơ bản)  - [ ] 4.2.3 CI (không làm)

Ghi chú về việc dùng AI trong Pha 1: bài này được làm ở nhà dưới dạng đề ôn tập, có sử dụng AI hỗ trợ (Claude để phân tích đề và hướng dẫn, Antigravity để chạy kiểm thử, commit và push). Chi tiết ở bảng Nhật ký dùng AI bên dưới.

## Pha 2

### Báo cáo sự cố hệ thống junior/

| # | Hiện tượng (lỗi gì, xem ở đâu) | Nguyên nhân | Cách sửa | Kiểm chứng bằng lệnh nào |
|---|---|---|---|---|
| 1 | Compose cảnh báo `The "POSTGRES_PASSWORD" variable is not set. Defaulting to a blank string.`; container `shoplite-km-db-1` thoát (`Exited (1)`) với log: `Error: Database is uninitialized and superuser password is not specified.` (xem ở `docker compose -f junior/docker-compose.yml ps -a` và `logs`) | Compose dùng `${POSTGRES_PASSWORD}` nhưng `junior/.env.example` chỉ có `DB_PASSWORD` | Đổi thành `${DB_PASSWORD}` | `docker compose -f junior/docker-compose.yml up -d; docker compose -f junior/docker-compose.yml ps` |
| 2 | Container `shoplite-km-app-1` dừng ở bước `HikariPool-1 - Starting...` do cấu hình `DB_HOST: postgres` không khớp tên dịch vụ `db` và `db` đã thoát (xem ở `docker compose -f junior/docker-compose.yml logs`) | `DB_HOST: postgres`, trong khi tên dịch vụ là `db` | `DB_HOST: db` | `docker compose -f junior/docker-compose.yml logs app` |
| 3 | `proxy_pass` trong `junior/nginx/default.conf` trỏ tới `http://shop-app:8080`, không có dịch vụ tên này (sau khi sửa lỗi mount Nginx sẽ không phân giải được upstream; xem ở `junior/nginx/default.conf`) | `proxy_pass` trỏ `shop-app`, không có dịch vụ tên này | `proxy_pass http://app:8080` | `curl.exe -i http://localhost:8080/api/products` |
| 4 | Container `shoplite-km-proxy-1` thoát ngay (`Exited (1)`) với log: `[emerg] 1#1: "server" directive is not allowed here in /etc/nginx/nginx.conf:1` (xem ở `docker compose -f junior/docker-compose.yml ps -a` và `logs`) | `default.conf` mount vào `/etc/nginx/nginx.conf`, file chỉ có khối `server` nên cấu hình không hợp lệ | Mount vào `/etc/nginx/conf.d/default.conf` | `docker compose -f junior/docker-compose.yml logs proxy` |
| 5 | Không có healthcheck và `depends_on` không chờ `db` sẵn sàng, khiến `app` khởi động trước khi `db` nhận kết nối | Không có healthcheck, `depends_on` không chờ `db` | Thêm healthcheck `db` (`pg_isready -h 127.0.0.1`) và `app` (`wget` actuator), `depends_on` điều kiện `service_healthy` | `docker compose -f junior/docker-compose.yml ps` (`healthy`); `docker inspect -f "{{.RestartCount}}"` cho kết quả `0` cho cả `app` và `db` sau `down -v` rồi `up` |

### Pipeline phát hành (release.yml): lỗi đã sửa

| # | Hiện tượng | Nguyên nhân | Cách sửa |
|---|---|---|---|
| 1 | Push tag không kích hoạt workflow | Trigger cấu hình theo `branches: ['release-*']` | Đổi thành `tags: ['release-*']` |
| 2 | Bước Test dùng sai phiên bản Java | `setup-java` dùng Java `'11'`, ứng dụng cấu hình toolchain `17` | `java-version: '17'` |
| 3 | Lỗi không tìm thấy `./gradlew` ở thư mục gốc | `gradlew` nằm trong thư mục `app/` | `working-directory: app` |
| 4 | Push image lên GHCR thiếu quyền ghi package | Thiếu khối `permissions` cấp `packages: write` | Thêm `permissions` (`contents: read`, `packages: write`) |
| 5 | Docker build không tìm thấy `Dockerfile` | `context: .` ở thư mục gốc, `Dockerfile` nằm trong `app/` | `context: ./app` |
| 6 | Tên image chứa chữ hoa không hợp lệ với GHCR | `github.repository_owner` (`Anhdozxc`) có chữ hoa | Dùng `${GITHUB_REPOSITORY_OWNER,,}` để đổi sang chữ thường |

Lệnh kiểm chứng: đã chạy cục bộ `./gradlew.bat test --no-daemon` với JDK 17 (`BUILD SUCCESSFUL`), commit và push `release.yml`, tạo và push tag `release-1`. Máy không cài `gh` CLI; kiểm tra qua GitHub API (`/actions/runs`) chưa ghi nhận lượt chạy nào (`total_count: 0`) và `docker pull ghcr.io/anhdozxc/shoplite-km:release-1` báo `denied` nên chưa kiểm chứng được lượt chạy Actions xanh và kéo image từ GHCR (chủ repo cần kiểm tra trực tiếp tab Actions và thiết lập package Public trên GitHub).

### Nhật ký dùng AI

| # | Bạn hỏi AI điều gì | AI gợi ý gì | Bạn giữ / sửa / bỏ, vì sao |
|---|---|---|---|
| 1 | Phân tích đề và hướng dẫn làm Git, script Docker, Dockerfile, compose của Pha 1 | Lệnh Git (merge, revert, rm --cached, tag), nội dung 2 script, Dockerfile nhiều giai đoạn, compose | Giữ phần lớn. Sửa lệnh kiểm tra user (dùng `--entrypoint whoami` vì Dockerfile có `ENTRYPOINT`) và thêm `.gitattributes` để file `.sh` dùng LF |
| 2 | Codespace báo `docker: command not found` và thiếu nhánh `feature/khuyen-mai` trên origin | Rebuild container hoặc dùng Docker Desktop; push nhánh còn thiếu lên origin | Giữ: dùng Docker Desktop trên laptop và push nhánh bổ sung |
| 3 | Nhờ Antigravity thực hiện phần Git, Pha 1 còn lại và kiểm thử | Antigravity phát hiện commit `Merge` cũ chỉ có 1 parent, đề xuất 2 cách | Giữ cách 1 (`git merge --no-ff` tạo merge commit thật, không viết lại lịch sử). Bỏ cách 2 (reset và force push) vì đề cấm viết lại lịch sử `main` |
| 4 | Chẩn đoán lỗi hệ thống `junior` | 5 lỗi ở bảng sự cố; healthcheck `db` nên kiểm tra qua TCP | Giữ tất cả sau khi tự chạy lại bản lỗi và bản sửa để đối chiếu log; healthcheck dùng `127.0.0.1` để tránh `app` khởi động sớm lúc khởi tạo volume trống |
| 5 | Chẩn đoán lỗi pipeline `release.yml` | 6 lỗi ở bảng pipeline | Giữ tất cả sửa đổi trong `release.yml`; đã kiểm chứng `./gradlew.bat test` với JDK 17 đạt cục bộ và push tag `release-1`, còn phần theo dõi GitHub Actions và `docker pull` từ GHCR chưa hoàn tất vì máy không có `gh` và API Actions chưa có lượt chạy |

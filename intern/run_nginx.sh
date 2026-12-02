#!/bin/sh
# Về thư mục gốc repo để đường dẫn mount luôn đúng
cd "$(dirname "$0")/.." || exit 1

# Xoá container cũ nếu có (lỗi thì bỏ qua) để chạy lại lần hai không lỗi
docker rm -f trang-gioi-thieu 2>/dev/null || true

# -d: chạy nền | -p 8082:80: cổng máy:cổng container | :ro: chỉ đọc
docker run -d \
  --name trang-gioi-thieu \
  --restart unless-stopped \
  -p 8082:80 \
  -v "$(pwd)/intern/site:/usr/share/nginx/html:ro" \
  nginx:1.27-alpine

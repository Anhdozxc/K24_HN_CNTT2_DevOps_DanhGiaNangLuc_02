#!/bin/sh
# Xoá container cũ nếu có (volume pgdata-km vẫn giữ dữ liệu)
docker rm -f pg-khuyen-mai 2>/dev/null || true

# pgdata-km là volume có tên | 5434 (máy) -> 5432 (container)
docker run -d \
  --name pg-khuyen-mai \
  --restart unless-stopped \
  -e POSTGRES_DB=khuyenmai \
  -e POSTGRES_USER=km \
  -e POSTGRES_PASSWORD=km2026 \
  -p 5434:5432 \
  -v pgdata-km:/var/lib/postgresql/data \
  postgres:16-alpine

# Giải thích cơ chế Healthcheck, depends_on và Volume

## 1. Vấn đề ban đầu

- `depends_on: [postgres, redis]` (dạng danh sách) chỉ đảm bảo **container postgres/redis được start trước**,
  không đợi chương trình bên trong **sẵn sàng nhận kết nối**. PostgreSQL cần vài giây để khởi tạo,
  nên Backend kết nối quá sớm → crash.
- Postgres không mount volume → dữ liệu nằm trong lớp ghi của container. `docker compose down` xóa
  container → **mất toàn bộ dữ liệu**.

## 2. Healthcheck

Healthcheck là một lệnh Docker **chạy định kỳ bên trong container** để kiểm tra service có hoạt động thật không.
Kết quả: exit code `0` → **healthy**, khác `0` → chưa healthy.

| Service | Lệnh kiểm tra | Ý nghĩa |
|---|---|---|
| postgres | `pg_isready -U admin -d storex_db` | Công cụ có sẵn của PostgreSQL, trả về `0` khi server **đã chấp nhận kết nối** tới database `storex_db` |
| redis | `redis-cli ping \| grep -q PONG` | Redis trả lời `PONG` khi sẵn sàng; `grep -q` trả về `0` nếu thấy `PONG` |

Các tham số:

| Tham số | Giá trị | Ý nghĩa |
|---|---|---|
| `interval` | `5s` | Cứ 5 giây chạy lệnh kiểm tra một lần |
| `timeout` | `3s` | Lệnh chạy quá 3 giây coi như thất bại |
| `retries` | `10` | Thất bại 10 lần liên tiếp → trạng thái `unhealthy` |
| `start_period` | `10s` / `5s` | Thời gian "khởi động": lỗi trong giai đoạn này không bị tính vào `retries` |

Trạng thái container đi qua: `starting` → `healthy` (hoặc `unhealthy`). Xem bằng `docker compose ps`.

## 3. depends_on với condition: service_healthy

```yaml
depends_on:
  postgres:
    condition: service_healthy
  redis:
    condition: service_healthy
```

Docker Compose **chỉ start Backend khi cả postgres và redis đã ở trạng thái `healthy`**.
Kết quả thực tế khi chạy `docker compose up -d`:

```
Container storex-v2-redis-1     Healthy   5.7s
Container storex-v2-postgres-1  Healthy   6.2s
Container storex-v2-backend-1   Started   6.3s   ← chỉ start sau khi 2 service trên healthy
```

## 4. Volume cho PostgreSQL

```yaml
volumes:
  - postgres_data:/var/lib/postgresql/data
...
volumes:
  postgres_data:
```

- `postgres_data` là **named volume** do Docker quản lý, tồn tại **độc lập với container**.
- `/var/lib/postgresql/data` là thư mục PostgreSQL lưu file dữ liệu.
- `docker compose down` chỉ xóa container và network, **không xóa volume** → `up` lại thì container mới
  gắn lại volume cũ, dữ liệu còn nguyên.
- Chỉ khi chạy `docker compose down -v` thì volume (và dữ liệu) mới bị xóa.

## 5. Kiểm chứng

Chạy `.\test-persistence.ps1`: thêm sản phẩm → `down` → `up` → sản phẩm vẫn còn
(xem `evidence/02-data-persists-after-down-up.png`).

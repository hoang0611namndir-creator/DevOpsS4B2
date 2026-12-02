# StoreX v2 – Backend + PostgreSQL + Redis (Docker Compose)

- `docker-compose.yml`: healthcheck cho `postgres` và `redis`, `depends_on` với `condition: service_healthy`,
  named volume `postgres_data` cho `/var/lib/postgresql/data`.
- [`HEALTHCHECK.md`](HEALTHCHECK.md): giải thích cơ chế healthcheck, depends_on và volume.
- `backend/`: Spring Boot (Java 21) có cache danh sách sản phẩm bằng Redis, build ra image `storex-backend:v2`.

## Chạy

```bash
docker compose up -d --build
docker compose ps                     # postgres, redis: (healthy); backend: Up
curl http://localhost:8080/api/products
```

## Kiểm tra dữ liệu bền vững

```powershell
.\test-persistence.ps1     # thêm sản phẩm -> down -> up -> dữ liệu vẫn còn
```

## Thay đổi so với file ban đầu

| Thay đổi | Lý do |
|---|---|
| `healthcheck` cho postgres (`pg_isready`) và redis (`redis-cli ping`) | Biết khi nào service thật sự sẵn sàng |
| `depends_on` → `condition: service_healthy` | Backend chỉ start sau khi DB và Redis healthy |
| `volumes: postgres_data:/var/lib/postgresql/data` | Dữ liệu không mất khi `down` / `up` |
| Thêm `environment` cho backend (`SPRING_DATASOURCE_*`, `SPRING_DATA_REDIS_HOST`) | File gốc không khai báo cách backend kết nối tới `postgres` và `redis` |
| `build: ./backend`, bỏ `version` | Build được image `storex-backend:v2` từ repo; `version` đã lỗi thời trong Compose v2 |

## Bằng chứng

![Startup order](evidence/01-startup-order-healthy.png)

![Persistence](evidence/02-data-persists-after-down-up.png)

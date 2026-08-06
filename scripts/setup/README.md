# Database Schema

Schema files nằm tại `src/co_so_du_lieu/` (cùng cấu trúc với bản nộp `T826_DA_HTTT05_MaNguon.zip`):

| File | Mô tả |
|------|--------|
| `postgres_schema.sql` | Schema PostgreSQL (`public` + `ai`) — `pg_dump --schema-only` |
| `neo4j_schema.cypher` | Constraints & indexes Neo4j cho COI graph |
| `README.txt` | Hướng dẫn khôi phục schema |

## Tái tạo schema (khi có migration mới)

```bash
cd backend && make migrate-up
cd ../ai-service && poetry run alembic upgrade head
chmod +x scripts/setup/dump_schema.sh
./scripts/setup/dump_schema.sh
```

## Đóng gói bản nộp

```bash
./scripts/package_ma_nguon.sh
```

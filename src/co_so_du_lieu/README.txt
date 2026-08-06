THƯ MỤC CƠ SỞ DỮ LIỆU - ConferenceSpace
========================================

File postgres_schema.sql : Schema PostgreSQL (public + ai), export bằng pg_dump --schema-only.
File neo4j_schema.cypher : Constraint và index Neo4j cho đồ thị đồng tác giả (COI).

Khôi phục:
  createdb conferencespace
  psql conferencespace -f postgres_schema.sql

  docker compose -f src/backend/docker-compose.yml up -d neo4j
  docker exec -i conferencespace-neo4j cypher-shell -u neo4j -p conferencespace -d neo4j < neo4j_schema.cypher

Mặc định: postgres/postgres, neo4j/conferencespace, database conferencespace.

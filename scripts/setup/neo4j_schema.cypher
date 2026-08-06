// =============================================================================
// ConferenceSpace — Neo4j Schema Dump
// Dumped from: conferencespace-neo4j (Neo4j 5.15 Community)
// Date: 2026-08-06
//
// Chạy trên database Neo4j trống:
//   cypher-shell -u neo4j -p conferencespace -d neo4j -f neo4j_schema_dump.cypher
//
// Graph model:
//   (:Author {email, name?})-[:COAUTHORED {established_date, paper_link?}]->(:Author)
// =============================================================================

CREATE CONSTRAINT author_email IF NOT EXISTS
FOR (a:Author) REQUIRE a.email IS UNIQUE;

CREATE INDEX author_name IF NOT EXISTS
FOR (a:Author) ON (a.name);

CREATE INDEX coauthor_date IF NOT EXISTS
FOR ()-[r:COAUTHORED]-() ON (r.established_date);

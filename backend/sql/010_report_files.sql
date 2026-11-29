-- 010: report files are kept in the database instead of on disk.
--
-- Why: free hosting (Render) gives the server a disk that is wiped on every
-- restart and deploy, so files in backend/uploads/ would disappear. The
-- database (Neon) keeps them.
--
-- The bytes live in their own table, not in `reports`, so that the many
-- queries that read `reports r.*` (every record page) never load whole
-- files; the file is read only when someone opens it.
--
-- Old reports keep working: their file_path still points to backend/uploads/
-- and they have no row here. New reports have a row here and no file_path.
-- Like reports, a file is never deleted (FR-27 archives the report).

CREATE TABLE report_files (
    report_id  BIGINT PRIMARY KEY REFERENCES reports(id),
    data       BYTEA NOT NULL
);

ALTER TABLE reports ALTER COLUMN file_path DROP NOT NULL;

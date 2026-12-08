CREATE TABLE IF NOT EXISTS slots (
  id TEXT PRIMARY KEY, token TEXT UNIQUE NOT NULL, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS publications (
  id TEXT PRIMARY KEY, slot_id TEXT UNIQUE, title TEXT NOT NULL, student_name TEXT NOT NULL,
  course TEXT, discipline TEXT, teacher TEXT, description TEXT NOT NULL, references_text TEXT,
  status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','published','rejected')),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, approved_at TEXT,
  FOREIGN KEY(slot_id) REFERENCES slots(id)
);
CREATE TABLE IF NOT EXISTS images (
  id TEXT PRIMARY KEY, publication_id TEXT NOT NULL, object_key TEXT NOT NULL,
  content_type TEXT NOT NULL, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(publication_id) REFERENCES publications(id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_publications_status_date ON publications(status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_images_publication ON images(publication_id);

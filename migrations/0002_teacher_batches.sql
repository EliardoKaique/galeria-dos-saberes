-- Migração 0002: chaves compartilhadas de professores e vagas em lote.
-- Execute esta migração uma única vez no D1 existente.
CREATE TABLE IF NOT EXISTS app_settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS slot_batches (
  id TEXT PRIMARY KEY,
  label TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
ALTER TABLE slots ADD COLUMN batch_id TEXT;
ALTER TABLE slots ADD COLUMN slot_number INTEGER;
CREATE INDEX IF NOT EXISTS idx_slots_batch ON slots(batch_id, slot_number);

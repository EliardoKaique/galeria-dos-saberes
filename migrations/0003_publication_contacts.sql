-- Migração 0003: contatos para identificação do responsável pelo trabalho.
-- Execute esta migração uma única vez, depois da 0002.
ALTER TABLE publications ADD COLUMN contact_email TEXT;
ALTER TABLE publications ADD COLUMN contact_phone TEXT;

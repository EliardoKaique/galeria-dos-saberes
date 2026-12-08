-- Galeria dos Saberes | IFCE Campus Boa Viagem
-- Execute no SQL Editor do projeto Supabase.
create extension if not exists pgcrypto;

create table if not exists public.publications (
  id uuid primary key default gen_random_uuid(),
  student_name text not null check (char_length(student_name) between 3 and 160),
  title text not null check (char_length(title) between 3 and 160),
  "references" text not null check (char_length("references") between 2 and 10000),
  course text not null check (char_length(course) between 2 and 160),
  description text not null check (char_length(description) between 5 and 2000),
  image_urls text[] not null default '{}',
  status text not null default 'published' check (status in ('published')),
  created_at timestamptz not null default now()
);

alter table public.publications enable row level security;

-- Visitantes podem ler apenas publicações publicadas.
drop policy if exists "Publicações publicadas são visíveis" on public.publications;
create policy "Publicações publicadas são visíveis"
on public.publications for select to anon, authenticated
using (status = 'published');

-- Visitantes podem enviar novas publicações. Não há políticas de UPDATE ou DELETE.
drop policy if exists "Visitantes podem publicar" on public.publications;
create policy "Visitantes podem publicar"
on public.publications for insert to anon, authenticated
with check (
  status = 'published'
  and char_length(student_name) between 3 and 160
  and char_length(title) between 3 and 160
  and char_length(course) between 2 and 160
  and char_length(description) between 5 and 2000
  and cardinality(image_urls) <= 5
);

-- Bucket público para exibição das imagens. Upload anônimo limitado a 5 MB e tipos de imagem.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('publication-images', 'publication-images', true, 5242880,
        array['image/jpeg','image/png','image/webp','image/gif'])
on conflict (id) do update set public=true, file_size_limit=5242880,
  allowed_mime_types=array['image/jpeg','image/png','image/webp','image/gif'];

drop policy if exists "Leitura pública das imagens" on storage.objects;
create policy "Leitura pública das imagens"
on storage.objects for select to anon, authenticated
using (bucket_id = 'publication-images');

drop policy if exists "Envio público de imagens" on storage.objects;
create policy "Envio público de imagens"
on storage.objects for insert to anon, authenticated
with check (bucket_id = 'publication-images' and
  (storage.foldername(name))[1] is not null);

-- Importante: não crie políticas de UPDATE/DELETE para anon.

-- Ejecutar en Supabase > SQL Editor
-- Crea la tabla de productos y las reglas para que cada usuario
-- solo vea y modifique sus propios productos.

create table if not exists public.productos (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  nombre      text not null,
  categoria   text not null,
  precio      numeric(12, 2) not null check (precio >= 0),
  stock       integer not null default 0 check (stock >= 0),
  descripcion text default '',
  created_at  timestamptz not null default now()
);

alter table public.productos enable row level security;

create policy "Ver mis productos" on public.productos
  for select using (auth.uid() = user_id);

create policy "Crear mis productos" on public.productos
  for insert with check (auth.uid() = user_id);

create policy "Editar mis productos" on public.productos
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "Borrar mis productos" on public.productos
  for delete using (auth.uid() = user_id);

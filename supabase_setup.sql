-- NETGOOD MULTI SERVICE | Estrutura inicial e RLS
-- 1) Cria o utilizador administrador em Supabase Authentication > Users.
-- 2) Copia o UUID desse utilizador e substitui TODAS as ocorrências de ADMIN_UUID_AQUI.
-- 3) Executa este ficheiro no SQL Editor do projecto Supabase.
-- 4) Não coloques a chave service_role no site, Worker ou neste ficheiro.

create extension if not exists pgcrypto;

create table if not exists public.store_products (
 id uuid primary key default gen_random_uuid(),
 nome text not null,
 categoria text not null,
 descricao text,
 preco numeric(12,2),
 foto_url text,
 em_stock boolean not null default true,
 created_at timestamptz not null default now()
);
create table if not exists public.delivery_products (
 id uuid primary key default gen_random_uuid(),
 nome text not null,
 categoria text not null,
 descricao text,
 preco numeric(12,2),
 foto_url text,
 disponivel boolean not null default true,
 created_at timestamptz not null default now()
);
create table if not exists public.mega_packages (
 id uuid primary key default gen_random_uuid(),
 nome text not null,
 categoria text not null,
 descricao text,
 preco numeric(12,2) not null default 0,
 destaque boolean not null default false,
 ordem integer not null default 0,
 created_at timestamptz not null default now()
);

alter table public.store_products enable row level security;
alter table public.delivery_products enable row level security;
alter table public.mega_packages enable row level security;

drop policy if exists "public_read_store_available" on public.store_products;
create policy "public_read_store_available" on public.store_products
 for select to anon, authenticated using (em_stock = true);
drop policy if exists "admin_manage_store" on public.store_products;
create policy "admin_manage_store" on public.store_products
 for all to authenticated using (auth.uid() = 'ADMIN_UUID_AQUI'::uuid)
 with check (auth.uid() = 'ADMIN_UUID_AQUI'::uuid);

drop policy if exists "public_read_delivery_available" on public.delivery_products;
create policy "public_read_delivery_available" on public.delivery_products
 for select to anon, authenticated using (disponivel = true);
drop policy if exists "admin_manage_delivery" on public.delivery_products;
create policy "admin_manage_delivery" on public.delivery_products
 for all to authenticated using (auth.uid() = 'ADMIN_UUID_AQUI'::uuid)
 with check (auth.uid() = 'ADMIN_UUID_AQUI'::uuid);

drop policy if exists "public_read_mega_packages" on public.mega_packages;
create policy "public_read_mega_packages" on public.mega_packages
 for select to anon, authenticated using (true);
drop policy if exists "admin_manage_mega_packages" on public.mega_packages;
create policy "admin_manage_mega_packages" on public.mega_packages
 for all to authenticated using (auth.uid() = 'ADMIN_UUID_AQUI'::uuid)
 with check (auth.uid() = 'ADMIN_UUID_AQUI'::uuid);

insert into storage.buckets (id,name,public)
values ('fotos','fotos',true)
on conflict (id) do update set public=true;

drop policy if exists "public_read_netgood_photos" on storage.objects;
create policy "public_read_netgood_photos" on storage.objects
 for select to anon, authenticated using (bucket_id='fotos');
drop policy if exists "admin_upload_netgood_photos" on storage.objects;
create policy "admin_upload_netgood_photos" on storage.objects
 for insert to authenticated with check (bucket_id='fotos' and auth.uid()='ADMIN_UUID_AQUI'::uuid);
drop policy if exists "admin_update_netgood_photos" on storage.objects;
create policy "admin_update_netgood_photos" on storage.objects
 for update to authenticated using (bucket_id='fotos' and auth.uid()='ADMIN_UUID_AQUI'::uuid)
 with check (bucket_id='fotos' and auth.uid()='ADMIN_UUID_AQUI'::uuid);
drop policy if exists "admin_delete_netgood_photos" on storage.objects;
create policy "admin_delete_netgood_photos" on storage.objects
 for delete to authenticated using (bucket_id='fotos' and auth.uid()='ADMIN_UUID_AQUI'::uuid);

-- Depois de criar o utilizador administrador:
-- Authentication > Settings: desactivar Allow new users / signups públicos.
-- Activar MFA para a conta administrativa, se disponível.

-- AFTE ELECTRONICS CENTER — Supabase PostgreSQL schema
create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default 'AFTE Admin',
  role text not null default 'super_admin' check (role in ('super_admin','product_manager','inventory_manager','customer_support_manager','review_manager')),
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.admin_users where id=auth.uid() and active=true); $$;
create or replace function public.has_role(allowed text[])
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.admin_users where id=auth.uid() and active=true and (role='super_admin' or role=any(allowed))); $$;

create table if not exists public.categories(id uuid primary key default gen_random_uuid(),name text not null unique,active boolean not null default true,created_at timestamptz not null default now());
create table if not exists public.brands(id uuid primary key default gen_random_uuid(),name text not null unique,logo_url text,created_at timestamptz not null default now());
create table if not exists public.products(
 id uuid primary key default gen_random_uuid(),name text not null,brand_name text,category_name text,model text,description text,price numeric(12,2) not null default 0 check(price>=0),stock_quantity integer not null default 0 check(stock_quantity>=0),image_url text,warranty text,is_featured boolean not null default false,is_published boolean not null default false,created_at timestamptz not null default now(),updated_at timestamptz not null default now()
);
create table if not exists public.discounts(
 id uuid primary key default gen_random_uuid(),product_id uuid not null references public.products(id) on delete cascade,discount_type text not null check(discount_type in ('percentage','fixed')),discount_value numeric(12,2) not null check(discount_value>0),enabled boolean not null default false,starts_at timestamptz,ends_at timestamptz,created_at timestamptz not null default now(),check(ends_at is null or starts_at is null or ends_at>starts_at),check(discount_type<>'percentage' or discount_value<=100)
);
create table if not exists public.reviews(id uuid primary key default gen_random_uuid(),customer_name text not null,rating integer not null check(rating between 1 and 5),review_text text not null,status text not null default 'pending' check(status in ('pending','approved','rejected')),created_at timestamptz not null default now());
create table if not exists public.support_messages(id uuid primary key default gen_random_uuid(),customer_name text not null,phone text not null,product_name text,message text not null,reply text,status text not null default 'pending' check(status in ('pending','replied','resolved')),created_at timestamptz not null default now(),updated_at timestamptz not null default now());
create table if not exists public.homepage_banners(id uuid primary key default gen_random_uuid(),title text not null,subtitle text,image_url text,active boolean not null default true,created_at timestamptz not null default now());
create table if not exists public.activity_logs(id uuid primary key default gen_random_uuid(),admin_id uuid references auth.users(id),action text not null,details jsonb,created_at timestamptz not null default now());

alter table public.admin_users enable row level security;
alter table public.categories enable row level security;
alter table public.brands enable row level security;
alter table public.products enable row level security;
alter table public.discounts enable row level security;
alter table public.reviews enable row level security;
alter table public.support_messages enable row level security;
alter table public.homepage_banners enable row level security;
alter table public.activity_logs enable row level security;

-- Admin membership is readable only by the signed-in user or another admin.
drop policy if exists "admin can read admin users" on public.admin_users;
create policy "admin can read admin users" on public.admin_users for select to authenticated using (id=auth.uid() or public.is_admin());
drop policy if exists "super admin manages admins" on public.admin_users;
create policy "super admin manages admins" on public.admin_users for all to authenticated using (public.has_role(array['super_admin'])) with check (public.has_role(array['super_admin']));

-- Public catalogue read; only authorized managers can write.
create policy "public reads active categories" on public.categories for select to anon,authenticated using (active=true or public.is_admin());
create policy "managers manage categories" on public.categories for all to authenticated using (public.has_role(array['super_admin','product_manager'])) with check (public.has_role(array['super_admin','product_manager']));
create policy "public reads brands" on public.brands for select to anon,authenticated using (true);
create policy "managers manage brands" on public.brands for all to authenticated using (public.has_role(array['super_admin','product_manager'])) with check (public.has_role(array['super_admin','product_manager']));
create policy "public reads published products" on public.products for select to anon,authenticated using (is_published=true or public.is_admin());
create policy "managers manage products" on public.products for all to authenticated using (public.has_role(array['super_admin','product_manager','inventory_manager'])) with check (public.has_role(array['super_admin','product_manager','inventory_manager']));
create policy "public reads enabled discounts" on public.discounts for select to anon,authenticated using ((enabled=true and (starts_at is null or starts_at<=now()) and (ends_at is null or ends_at>=now())) or public.is_admin());
create policy "managers manage discounts" on public.discounts for all to authenticated using (public.has_role(array['super_admin','product_manager'])) with check (public.has_role(array['super_admin','product_manager']));

-- Customers can submit reviews; public can see approved reviews only.
create policy "public reads approved reviews" on public.reviews for select to anon,authenticated using (status='approved' or public.is_admin());
create policy "public submits pending reviews" on public.reviews for insert to anon,authenticated with check (status='pending');
create policy "review managers update reviews" on public.reviews for update to authenticated using (public.has_role(array['super_admin','review_manager'])) with check (public.has_role(array['super_admin','review_manager']));
create policy "review managers delete reviews" on public.reviews for delete to authenticated using (public.has_role(array['super_admin','review_manager']));

-- Customers may insert support tickets. They cannot select all tickets. A phone-filtered RPC below returns only matching records.
create policy "public submits support messages" on public.support_messages for insert to anon,authenticated with check (status='pending' and reply is null);
create policy "support managers read tickets" on public.support_messages for select to authenticated using (public.has_role(array['super_admin','customer_support_manager']));
create policy "support managers update tickets" on public.support_messages for update to authenticated using (public.has_role(array['super_admin','customer_support_manager'])) with check (public.has_role(array['super_admin','customer_support_manager']));
create or replace function public.lookup_support_messages(phone_input text)
returns table(created_at timestamptz,message text,reply text,status text)
language sql stable security definer set search_path=public
as $$ select s.created_at,s.message,s.reply,s.status from public.support_messages s where s.phone=trim(phone_input) order by s.created_at desc limit 30; $$;
grant execute on function public.lookup_support_messages(text) to anon,authenticated;

create policy "public reads active banners" on public.homepage_banners for select to anon,authenticated using (active=true or public.is_admin());
create policy "admins manage banners" on public.homepage_banners for all to authenticated using (public.has_role(array['super_admin','product_manager'])) with check (public.has_role(array['super_admin','product_manager']));
create policy "admins read logs" on public.activity_logs for select to authenticated using (public.is_admin());
create policy "admins write logs" on public.activity_logs for insert to authenticated with check (public.is_admin());

-- Storage bucket for product images. Run after creating the bucket, or create it here.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('product-images','product-images',true,5242880,array['image/jpeg','image/png','image/webp'])
on conflict(id) do nothing;
create policy "Public reads product images" on storage.objects for select to anon,authenticated using(bucket_id='product-images');
create policy "Admins upload product images" on storage.objects for insert to authenticated with check(bucket_id='product-images' and public.is_admin());
create policy "Admins update product images" on storage.objects for update to authenticated using(bucket_id='product-images' and public.is_admin()) with check(bucket_id='product-images' and public.is_admin());
create policy "Admins delete product images" on storage.objects for delete to authenticated using(bucket_id='product-images' and public.is_admin());

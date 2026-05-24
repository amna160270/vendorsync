-- =============================================================================
-- VendorSync — run this entire script in Supabase SQL Editor
-- Project: https://aatcbzkzxtsiqsfhwoae.supabase.co
-- =============================================================================

-- Extensions
create extension if not exists "pgcrypto";

-- -----------------------------------------------------------------------------
-- Tables
-- -----------------------------------------------------------------------------

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null,
  role text not null default 'customer'
    check (role in ('admin', 'vendor', 'customer')),
  full_name text not null default '',
  created_at timestamptz not null default now()
);

create table if not exists public.vendors (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  shop_name text not null,
  category text not null default 'General',
  status text not null default 'pending'
    check (status in ('active', 'pending', 'suspended')),
  commission_rate numeric(5, 2) not null default 12.00,
  wallet_balance numeric(12, 2) not null default 0,
  created_at timestamptz not null default now(),
  unique (user_id)
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  vendor_id uuid not null references public.vendors (id) on delete cascade,
  name text not null,
  description text not null default '',
  category text not null default 'General',
  price numeric(12, 2) not null check (price >= 0),
  stock integer not null default 0 check (stock >= 0),
  image_url text not null default '',
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles (id) on delete restrict,
  vendor_id uuid not null references public.vendors (id) on delete restrict,
  total numeric(12, 2) not null check (total >= 0),
  status text not null default 'pending'
    check (status in ('pending', 'processing', 'shipped', 'delivered', 'cancelled')),
  payment_method text not null default 'cod',
  shipping_name text not null default '',
  shipping_phone text not null default '',
  shipping_address text not null default '',
  shipping_city text not null default '',
  delivery_fee numeric(12, 2) not null default 0,
  courier text,
  tracking_id text,
  created_at timestamptz not null default now()
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders (id) on delete cascade,
  product_id uuid references public.products (id) on delete set null,
  quantity integer not null check (quantity > 0),
  price numeric(12, 2) not null check (price >= 0)
);

create table if not exists public.cart_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  product_id uuid not null references public.products (id) on delete cascade,
  quantity integer not null default 1 check (quantity > 0),
  unique (user_id, product_id)
);

create table if not exists public.pos_sales (
  id uuid primary key default gen_random_uuid(),
  vendor_id uuid not null references public.vendors (id) on delete cascade,
  total numeric(12, 2) not null check (total >= 0),
  payment_method text not null default 'cash',
  created_at timestamptz not null default now()
);

create table if not exists public.pos_sale_items (
  id uuid primary key default gen_random_uuid(),
  pos_sale_id uuid not null references public.pos_sales (id) on delete cascade,
  product_id uuid references public.products (id) on delete set null,
  quantity integer not null check (quantity > 0),
  price numeric(12, 2) not null check (price >= 0)
);

-- -----------------------------------------------------------------------------
-- Indexes
-- -----------------------------------------------------------------------------

create index if not exists idx_vendors_user_id on public.vendors (user_id);
create index if not exists idx_products_vendor_id on public.products (vendor_id);
create index if not exists idx_orders_customer_id on public.orders (customer_id);
create index if not exists idx_orders_vendor_id on public.orders (vendor_id);
create index if not exists idx_order_items_order_id on public.order_items (order_id);
create index if not exists idx_cart_items_user_id on public.cart_items (user_id);
create index if not exists idx_pos_sales_vendor_id on public.pos_sales (vendor_id);

-- -----------------------------------------------------------------------------
-- Auto-create profile when a user signs up (role from signUp metadata)
-- -----------------------------------------------------------------------------

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, role, full_name)
  values (
    new.id,
    coalesce(new.email, ''),
    coalesce(new.raw_user_meta_data ->> 'role', 'customer'),
    coalesce(
      new.raw_user_meta_data ->> 'full_name',
      split_part(coalesce(new.email, 'user'), '@', 1)
    )
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Decrement product stock when order line items are created (fail if insufficient)
create or replace function public.decrement_product_stock_on_order_item()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  current_stock integer;
  product_name text;
  new_stock integer;
begin
  if NEW.product_id is null then
    return NEW;
  end if;

  select stock, name
  into current_stock, product_name
  from public.products
  where id = NEW.product_id
  for update;

  if current_stock is null then
    raise exception 'Product not found for order item';
  end if;

  if NEW.quantity > current_stock then
    raise exception 'Insufficient stock for "%". Available: %, requested: %',
      product_name, current_stock, NEW.quantity;
  end if;

  new_stock := current_stock - NEW.quantity;

  update public.products
  set stock = new_stock,
      is_active = (new_stock > 0)
  where id = NEW.product_id;

  return NEW;
end;
$$;

create or replace function public.decrement_product_stock_on_pos_item()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  current_stock integer;
  product_name text;
  new_stock integer;
begin
  if NEW.product_id is null then
    return NEW;
  end if;

  select stock, name
  into current_stock, product_name
  from public.products
  where id = NEW.product_id
  for update;

  if current_stock is null then
    raise exception 'Product not found for POS sale item';
  end if;

  if NEW.quantity > current_stock then
    raise exception 'Insufficient stock for "%". Available: %, requested: %',
      product_name, current_stock, NEW.quantity;
  end if;

  new_stock := current_stock - NEW.quantity;

  update public.products
  set stock = new_stock,
      is_active = (new_stock > 0)
  where id = NEW.product_id;

  return NEW;
end;
$$;

drop trigger if exists order_items_decrement_stock on public.order_items;
create trigger order_items_decrement_stock
  after insert on public.order_items
  for each row execute function public.decrement_product_stock_on_order_item();

drop trigger if exists pos_sale_items_decrement_stock on public.pos_sale_items;
create trigger pos_sale_items_decrement_stock
  after insert on public.pos_sale_items
  for each row execute function public.decrement_product_stock_on_pos_item();

-- -----------------------------------------------------------------------------
-- Row Level Security
-- -----------------------------------------------------------------------------

alter table public.profiles enable row level security;
alter table public.vendors enable row level security;
alter table public.products enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.cart_items enable row level security;
alter table public.pos_sales enable row level security;
alter table public.pos_sale_items enable row level security;

-- Helper: current user's role
create or replace function public.current_user_role()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select role from public.profiles where id = auth.uid();
$$;

-- Profiles
create policy "profiles_select_own_or_admin"
  on public.profiles for select
  using (
    auth.uid() = id
    or public.current_user_role() = 'admin'
  );

create policy "profiles_update_own"
  on public.profiles for update
  using (auth.uid() = id);

-- Vendors (public read active; owners & admins manage)
create policy "vendors_select_authenticated"
  on public.vendors for select
  to authenticated
  using (true);

create policy "vendors_update_own_or_admin"
  on public.vendors for update
  to authenticated
  using (
    user_id = auth.uid()
    or public.current_user_role() = 'admin'
  );

create policy "vendors_insert_own"
  on public.vendors for insert
  to authenticated
  with check (user_id = auth.uid());

-- Products (active products readable; vendor owns writes)
create policy "products_select_active_or_own"
  on public.products for select
  using (
    is_active = true
    or exists (
      select 1 from public.vendors v
      where v.id = vendor_id and v.user_id = auth.uid()
    )
    or public.current_user_role() = 'admin'
  );

create policy "products_insert_vendor"
  on public.products for insert
  to authenticated
  with check (
    exists (
      select 1 from public.vendors v
      where v.id = vendor_id and v.user_id = auth.uid()
    )
    or public.current_user_role() = 'admin'
  );

create policy "products_update_vendor"
  on public.products for update
  to authenticated
  using (
    exists (
      select 1 from public.vendors v
      where v.id = vendor_id and v.user_id = auth.uid()
    )
    or public.current_user_role() = 'admin'
  );

create policy "products_delete_vendor"
  on public.products for delete
  to authenticated
  using (
    exists (
      select 1 from public.vendors v
      where v.id = vendor_id and v.user_id = auth.uid()
    )
    or public.current_user_role() = 'admin'
  );

-- Orders
create policy "orders_select_involved"
  on public.orders for select
  to authenticated
  using (
    customer_id = auth.uid()
    or exists (
      select 1 from public.vendors v
      where v.id = vendor_id and v.user_id = auth.uid()
    )
    or public.current_user_role() = 'admin'
  );

create policy "orders_insert_customer"
  on public.orders for insert
  to authenticated
  with check (customer_id = auth.uid());

create policy "orders_update_vendor_or_admin"
  on public.orders for update
  to authenticated
  using (
    exists (
      select 1 from public.vendors v
      where v.id = vendor_id and v.user_id = auth.uid()
    )
    or public.current_user_role() = 'admin'
  );

-- Order items (via order access)
create policy "order_items_select_via_order"
  on public.order_items for select
  to authenticated
  using (
    exists (
      select 1 from public.orders o
      where o.id = order_id
        and (
          o.customer_id = auth.uid()
          or exists (
            select 1 from public.vendors v
            where v.id = o.vendor_id and v.user_id = auth.uid()
          )
          or public.current_user_role() = 'admin'
        )
    )
  );

create policy "order_items_insert_customer"
  on public.order_items for insert
  to authenticated
  with check (
    exists (
      select 1 from public.orders o
      where o.id = order_id and o.customer_id = auth.uid()
    )
  );

-- Cart
create policy "cart_items_own"
  on public.cart_items for all
  to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- POS
create policy "pos_sales_vendor"
  on public.pos_sales for all
  to authenticated
  using (
    exists (
      select 1 from public.vendors v
      where v.id = vendor_id and v.user_id = auth.uid()
    )
    or public.current_user_role() = 'admin'
  )
  with check (
    exists (
      select 1 from public.vendors v
      where v.id = vendor_id and v.user_id = auth.uid()
    )
    or public.current_user_role() = 'admin'
  );

create policy "pos_sale_items_via_sale"
  on public.pos_sale_items for all
  to authenticated
  using (
    exists (
      select 1 from public.pos_sales s
      join public.vendors v on v.id = s.vendor_id
      where s.id = pos_sale_id and v.user_id = auth.uid()
    )
    or public.current_user_role() = 'admin'
  )
  with check (
    exists (
      select 1 from public.pos_sales s
      join public.vendors v on v.id = s.vendor_id
      where s.id = pos_sale_id and v.user_id = auth.uid()
    )
    or public.current_user_role() = 'admin'
  );

-- -----------------------------------------------------------------------------
-- Storage: product-images bucket (public read, vendor folder upload)
-- -----------------------------------------------------------------------------

insert into storage.buckets (id, name, public)
values ('product-images', 'product-images', true)
on conflict (id) do update set public = true;

create policy "product_images_public_read"
  on storage.objects for select
  using (bucket_id = 'product-images');

create policy "product_images_vendor_insert"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'product-images'
    and exists (
      select 1 from public.vendors v
      where v.user_id = auth.uid()
        and (storage.foldername(name))[1] = v.id::text
    )
  );

create policy "product_images_vendor_update"
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'product-images'
    and exists (
      select 1 from public.vendors v
      where v.user_id = auth.uid()
        and (storage.foldername(name))[1] = v.id::text
    )
  );

create policy "product_images_vendor_delete"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'product-images'
    and exists (
      select 1 from public.vendors v
      where v.user_id = auth.uid()
        and (storage.foldername(name))[1] = v.id::text
    )
  );

-- -----------------------------------------------------------------------------
-- Demo users (create in Authentication → Users first, then run inserts)
-- -----------------------------------------------------------------------------
-- Step A — In Supabase Dashboard → Authentication → Users → Add user:
--   admin@vendorsync.pk   / your-password   (confirm email)
--   vendor@vendorsync.pk  / your-password
--   customer@vendorsync.pk / your-password
--
-- Step B — Copy each user's UUID from the Users table, then run (replace UUIDs):
--
-- update public.profiles set role = 'admin', full_name = 'Ahmed Raza'
--   where email = 'admin@vendorsync.pk';
--
-- update public.profiles set role = 'vendor', full_name = 'Hassan Tariq'
--   where email = 'vendor@vendorsync.pk';
-- insert into public.vendors (user_id, shop_name, category, status, commission_rate, wallet_balance)
--   select id, 'Tech Hub Lahore', 'Electronics', 'active', 10, 78400
--   from public.profiles where email = 'vendor@vendorsync.pk';
--
-- update public.profiles set role = 'customer', full_name = 'Ayesha Khan'
--   where email = 'customer@vendorsync.pk';

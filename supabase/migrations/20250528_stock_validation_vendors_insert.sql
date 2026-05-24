-- Stock validation + vendor self-registration insert policy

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

drop policy if exists "vendors_insert_own" on public.vendors;
create policy "vendors_insert_own"
  on public.vendors for insert
  to authenticated
  with check (user_id = auth.uid());

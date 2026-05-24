-- Checkout shipping fields + auto stock decrement on order_items insert

alter table public.orders
  add column if not exists shipping_name text not null default '',
  add column if not exists shipping_phone text not null default '',
  add column if not exists shipping_address text not null default '',
  add column if not exists shipping_city text not null default '',
  add column if not exists delivery_fee numeric(12, 2) not null default 0,
  add column if not exists courier text,
  add column if not exists tracking_id text;

create or replace function public.decrement_product_stock_on_order_item()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if NEW.product_id is not null then
    update public.products
    set stock = greatest(0, stock - NEW.quantity)
    where id = NEW.product_id;
  end if;
  return NEW;
end;
$$;

drop trigger if exists order_items_decrement_stock on public.order_items;
create trigger order_items_decrement_stock
  after insert on public.order_items
  for each row execute function public.decrement_product_stock_on_order_item();

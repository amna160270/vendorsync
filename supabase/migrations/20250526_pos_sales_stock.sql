-- POS sale items decrement stock; hide from online catalog when stock hits 0

create or replace function public.decrement_product_stock_on_order_item()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  new_stock integer;
begin
  if NEW.product_id is not null then
    update public.products
    set stock = greatest(0, stock - NEW.quantity)
    where id = NEW.product_id
    returning stock into new_stock;

    update public.products
    set is_active = (new_stock > 0)
    where id = NEW.product_id;
  end if;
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
  new_stock integer;
begin
  if NEW.product_id is not null then
    update public.products
    set stock = greatest(0, stock - NEW.quantity)
    where id = NEW.product_id
    returning stock into new_stock;

    update public.products
    set is_active = (new_stock > 0)
    where id = NEW.product_id;
  end if;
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

-- Add product fields for VendorSync app (run in Supabase SQL Editor if table already exists)
alter table public.products
  add column if not exists description text not null default '',
  add column if not exists image_url text not null default '';

drop policy if exists "products_delete_vendor" on public.products;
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

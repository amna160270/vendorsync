-- Public bucket for product photos (run in Supabase SQL Editor)

insert into storage.buckets (id, name, public)
values ('product-images', 'product-images', true)
on conflict (id) do update set public = true;

-- Anyone can view product images
drop policy if exists "product_images_public_read" on storage.objects;
create policy "product_images_public_read"
  on storage.objects for select
  using (bucket_id = 'product-images');

-- Vendors upload into their vendor_id folder
drop policy if exists "product_images_vendor_insert" on storage.objects;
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

drop policy if exists "product_images_vendor_update" on storage.objects;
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

drop policy if exists "product_images_vendor_delete" on storage.objects;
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

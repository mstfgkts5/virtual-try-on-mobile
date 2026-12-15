-- SeeItOn gardırop kurulumu (Supabase Dashboard → SQL Editor → New query → yapıştır → Run)
-- Birden fazla kez çalıştırmak güvenlidir.
--
-- Ne yapar:
--   1. wardrobe tablosuna kategori sütunu ekler (üst / alt / tam kıyafet)
--   2. Satır düzeyi güvenlik: her kullanıcı yalnızca kendi kombinlerini görür, ekler, siler
--   3. wardrobe_images görsel deposunu oluşturur (herkese açık okuma, görsel adresleriyle açılabilsin)
--   4. Depo kuralları: kullanıcı yalnızca kendi klasörüne (<kullanıcı-id>/...) yükleyip silebilir

-- 1) Kategori sütunu -----------------------------------------------------------
alter table public.wardrobe
  add column if not exists category text not null default 'upper';

alter table public.wardrobe drop constraint if exists wardrobe_category_check;
alter table public.wardrobe
  add constraint wardrobe_category_check check (category in ('upper', 'lower', 'overall'));

alter table public.wardrobe alter column created_at set default now();

-- Kullanıcı silinince kombinleri de silinsin. Panelde oluşturulan tablodaki bağ "on delete" olmadan
-- kurulmuştu ve Authentication → Users'tan hesap silme "Database error deleting user" veriyordu
-- (eski test hesabı silinirken bulundu). Bağ yalnızca user_id uuid ise kurulur.
do $$
begin
  if (select data_type from information_schema.columns
      where table_schema = 'public' and table_name = 'wardrobe' and column_name = 'user_id') = 'uuid' then
    alter table public.wardrobe drop constraint if exists wardrobe_user_id_fkey;
    alter table public.wardrobe
      add constraint wardrobe_user_id_fkey foreign key (user_id) references auth.users (id) on delete cascade;
  end if;
end $$;

-- 2) Satır düzeyi güvenlik (RLS) ------------------------------------------------
-- user_id uuid ya da text olabilir; ikisinde de çalışsın diye metin olarak karşılaştırılır
alter table public.wardrobe enable row level security;

-- Tabloda önceden kalmış başka kurallar (ör. paneldeki "Enable read access for all users")
-- izin verici kurallar VEYA ile birleştiği için "yalnızca kendi kombinlerin" garantisini bozar.
-- Bu yüzden aşağıdaki üç kural dışındaki tüm wardrobe kuralları kaldırılır.
-- (Bu tabloyu yalnızca SeeItOn kullanıyor; kaldırılanlar NOTICE olarak listelenir.)
do $$
declare p record;
begin
  for p in
    select policyname from pg_policies
    where schemaname = 'public' and tablename = 'wardrobe'
      and policyname not in ('wardrobe_select_own', 'wardrobe_insert_own', 'wardrobe_delete_own')
  loop
    raise notice 'Kaldırılan eski kural: %', p.policyname;
    execute format('drop policy %I on public.wardrobe', p.policyname);
  end loop;
end $$;

drop policy if exists "wardrobe_select_own" on public.wardrobe;
create policy "wardrobe_select_own" on public.wardrobe
  for select to authenticated using (user_id::text = auth.uid()::text);

drop policy if exists "wardrobe_insert_own" on public.wardrobe;
create policy "wardrobe_insert_own" on public.wardrobe
  for insert to authenticated with check (user_id::text = auth.uid()::text);

drop policy if exists "wardrobe_delete_own" on public.wardrobe;
create policy "wardrobe_delete_own" on public.wardrobe
  for delete to authenticated using (user_id::text = auth.uid()::text);

-- 3) Görsel deposu ---------------------------------------------------------------
insert into storage.buckets (id, name, public)
values ('wardrobe_images', 'wardrobe_images', false)
on conflict (id) do update set public = false;  -- özel depo: görseller imzalı URL ile açılır (KVKK)

-- 4) Depo kuralları: yol "<kullanıcı-id>/<zaman>.png" ---------------------------
drop policy if exists "wardrobe_images_insert_own" on storage.objects;
create policy "wardrobe_images_insert_own" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'wardrobe_images' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "wardrobe_images_delete_own" on storage.objects;
create policy "wardrobe_images_delete_own" on storage.objects
  for delete to authenticated
  using (bucket_id = 'wardrobe_images' and (storage.foldername(name))[1] = auth.uid()::text);

-- Depo özel: görseller imzalı URL ile açılır; imza, listeleme ve silme (remove() hem SELECT hem DELETE
-- ister) bu SELECT kuralına dayanır. Kural kullanıcının kendi klasörüyle sınırlı; aksi halde
-- anon anahtarla herkesin klasörleri listelenebilirdi.
drop policy if exists "wardrobe_images_read" on storage.objects;
drop policy if exists "wardrobe_images_select_own" on storage.objects;
create policy "wardrobe_images_select_own" on storage.objects
  for select to authenticated
  using (bucket_id = 'wardrobe_images' and (storage.foldername(name))[1] = auth.uid()::text);

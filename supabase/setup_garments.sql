-- SeeItOn · Kıyafetlerim kurulumu — setup_wardrobe.sql ve privacy_setup.sql'den SONRA bir kez çalıştırılır.
-- Supabase → SQL Editor → New query → bu dosyanın içeriği → Run. Birden fazla kez çalıştırmak güvenlidir.
--
-- Kullanıcının kendi kıyafet fotoğrafları (kullanıcı testi önerisi). Görseller ayrı bir depoya değil,
-- mevcut özel wardrobe_images deposuna <kullanıcı-id>/garments/<zaman>.png yoluyla yüklenir; oradaki
-- depo kuralları (ilk klasör = kullanıcı kimliği) bu yolu da kapsar, yeni depo kuralı gerekmez.

create table if not exists public.garments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  category text not null default 'upper' check (category in ('upper', 'lower', 'overall')),
  storage_path text not null,
  created_at timestamptz not null default now()
);

create index if not exists garments_user_created_idx on public.garments (user_id, created_at desc);

-- Satır düzeyi güvenlik: her kullanıcı yalnızca kendi kıyafetlerini görür, ekler, siler
alter table public.garments enable row level security;

drop policy if exists "garments_select_own" on public.garments;
create policy "garments_select_own" on public.garments
  for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists "garments_insert_own" on public.garments;
create policy "garments_insert_own" on public.garments
  for insert to authenticated
  with check (user_id = (select auth.uid()) and storage_path like (select auth.uid())::text || '/garments/%');

drop policy if exists "garments_delete_own" on public.garments;
create policy "garments_delete_own" on public.garments
  for delete to authenticated using (user_id = (select auth.uid()));

-- Hesap silme: delete_user() kıyafet kayıtlarını da siler (auth.users silinince "on delete cascade"
-- zaten siler; burada açıkça yazılır). Görselleri uygulama bu çağrıdan önce depodan kaldırır.
create or replace function public.delete_user()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  uid uuid := auth.uid();
begin
  if uid is null then
    raise exception 'not signed in';
  end if;
  delete from public.wardrobe where user_id::text = uid::text;
  delete from public.garments where user_id = uid;
  delete from auth.users where id = uid;
end;
$$;

revoke all on function public.delete_user() from public, anon;
grant execute on function public.delete_user() to authenticated;

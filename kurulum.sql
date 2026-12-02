-- =====================================================================
-- PowerX — Supabase veritabanı kurulumu
-- Supabase › SQL Editor › New query › bu metnin TAMAMINI yapıştırın › Run
-- Tekrar çalıştırmak güvenlidir; mevcut verileri silmez.
-- =====================================================================

-- 1) Tablolar --------------------------------------------------------------
create table if not exists public.docs (
  col        text        not null,
  id         text        not null,
  data       jsonb       not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (col, id)
);

create table if not exists public.profiles (
  id         uuid primary key references auth.users(id) on delete cascade,
  email      text,
  name       text,
  role       text not null default 'staff' check (role in ('admin','staff')),
  active     boolean not null default true,
  named      boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.invites (
  email      text primary key,
  name       text,
  role       text not null default 'staff' check (role in ('admin','staff')),
  created_by uuid,
  created_at timestamptz not null default now()
);

-- 2) Yardımcı fonksiyonlar (yetki kontrolü) --------------------------------
create or replace function public.px_is_active() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and active);
$$;

create or replace function public.px_is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and active and role = 'admin');
$$;

-- 3) Yeni hesap açılınca: ilk hesap yönetici olur, sonrakiler davetle girer --
create or replace function public.px_on_signup() returns trigger
language plpgsql security definer set search_path = public as $$
declare inv public.invites%rowtype;
begin
  if not exists (select 1 from public.profiles) then
    insert into public.profiles (id, email, name, role) values (new.id, lower(new.email), upper(split_part(new.email,'@',1)), 'admin');
  else
    select * into inv from public.invites where email = lower(new.email);
    if found then
      insert into public.profiles (id, email, name, role, named) values (new.id, lower(new.email), inv.name, inv.role, true);
      delete from public.invites where email = inv.email;
    end if;
  end if;
  return new;
end $$;

drop trigger if exists px_on_signup on auth.users;
create trigger px_on_signup after insert on auth.users for each row execute function public.px_on_signup();

-- Hesap açıldıktan sonra davet edilen kişi için
create or replace function public.px_claim_invite() returns text
language plpgsql security definer set search_path = public as $$
declare inv public.invites%rowtype; em text := lower(coalesce(auth.jwt()->>'email',''));
begin
  if auth.uid() is null then return 'no-auth'; end if;
  if exists (select 1 from public.profiles where id = auth.uid()) then return 'ok'; end if;
  select * into inv from public.invites where email = em;
  if not found then return 'no-invite'; end if;
  insert into public.profiles (id, email, name, role, named) values (auth.uid(), em, inv.name, inv.role, true);
  delete from public.invites where email = em;
  return 'ok';
end $$;

-- Kullanıcı kendi adını değiştirebilir (yetkisini değiştiremez)
create or replace function public.px_set_my_name(n text) returns void
language sql security definer set search_path = public as $$
  update public.profiles set name = upper(trim(n)), named = true where id = auth.uid();
$$;

-- 4) Satır güvenliği (RLS) ----------------------------------------------------
alter table public.docs     enable row level security;
alter table public.profiles enable row level security;
alter table public.invites  enable row level security;

drop policy if exists px_docs_read   on public.docs;
drop policy if exists px_docs_insert on public.docs;
drop policy if exists px_docs_update on public.docs;
drop policy if exists px_docs_delete on public.docs;

-- Herkes (aktif kullanıcı) okur
create policy px_docs_read on public.docs for select to authenticated using (public.px_is_active());

-- Yazma kuralı: hangi koleksiyona kim yazar
create or replace function public.px_can_write(c text, i text, d jsonb, old_d jsonb) returns boolean
language sql stable security definer set search_path = public as $$
  select case
    when public.px_is_admin() then true
    when not public.px_is_active() then false
    when c in ('customers','jobs','appts','quotes','stock','notes','vehicles','problems','leaves','moves') then true
    when c = 'meta' then i <> 'settings'
    -- Kasa: personelin kaydı onaya düşer; onaylı kayda dokunamaz
    when c = 'txns' then (d is null or (d->>'status' = 'bekliyor' and d->>'by' = auth.uid()::text))
                     and (old_d is null or (old_d->>'status' = 'bekliyor' and old_d->>'by' = auth.uid()::text))
    else false  -- suppliers, staff, purchases, overtime: yalnız yönetici
  end;
$$;

create policy px_docs_insert on public.docs for insert to authenticated with check (public.px_can_write(col, id, data, null));
create policy px_docs_update on public.docs for update to authenticated
  using (public.px_can_write(col, id, null, data)) with check (public.px_can_write(col, id, data, null));
create policy px_docs_delete on public.docs for delete to authenticated using (public.px_can_write(col, id, null, data));

drop policy if exists px_prof_read  on public.profiles;
drop policy if exists px_prof_admin on public.profiles;
create policy px_prof_read  on public.profiles for select to authenticated using (public.px_is_active() or id = auth.uid());
create policy px_prof_admin on public.profiles for update to authenticated using (public.px_is_admin()) with check (public.px_is_admin());

drop policy if exists px_inv_admin on public.invites;
create policy px_inv_admin on public.invites for all to authenticated using (public.px_is_admin()) with check (public.px_is_admin());

-- 5) İzinler ve canlı güncelleme --------------------------------------------
revoke all on public.docs, public.profiles, public.invites from anon;
grant select, insert, update, delete on public.docs to authenticated;
grant select, update on public.profiles to authenticated;
grant select, insert, update, delete on public.invites to authenticated;
grant execute on function public.px_claim_invite(), public.px_set_my_name(text) to authenticated;

alter table public.docs replica identity full;
alter table public.profiles replica identity full;
do $$ begin
  begin alter publication supabase_realtime add table public.docs;     exception when others then null; end;
  begin alter publication supabase_realtime add table public.profiles; exception when others then null; end;
end $$;

select 'PowerX kurulumu tamam ✔' as sonuc;

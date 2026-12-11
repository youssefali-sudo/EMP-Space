-- EMP Space: Premium Max, Vault, Apples wallet and marketplace
-- Migration blueprint only. Review policies and business rules before applying to Supabase.
-- Never run this file against production without a backup and a reviewed rollout plan.

create extension if not exists pgcrypto;

create table if not exists public.emp_collectible_catalog (
  id text primary key,
  name text not null,
  symbol text not null,
  rarity text not null check (rarity in ('شائع','نادر','ملحمي','أسطوري')),
  series text not null,
  description text not null,
  edition_code text not null unique,
  utility text not null default '',
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

insert into public.emp_collectible_catalog
  (id,name,symbol,rarity,series,description,edition_code,utility)
values
  ('nova-core','Nova Core','🌌','أسطوري','Genesis','النواة الرئيسية لهوية EMP الرقمية.','GEN-001','قطعة تأسيسية ضمن المجموعة الرسمية.'),
  ('pixel-guardian','Pixel Guardian','🤖','ملحمي','Guardians','رفيق رقمي يمثل الحماية والابتكار.','GRD-001','شارة المجموعة Guardians.'),
  ('orbit-crown','Orbit Crown','🪐','أسطوري','Cosmos','رمز الانتماء إلى عالم EMP.','COS-001','عنصر هوية من مجموعة Cosmos.'),
  ('neon-pulse','Neon Pulse','💠','نادر','Energy','قطعة مستوحاة من الطاقة والحركة.','ENG-001','عنصر تجميلي من مجموعة Energy.'),
  ('shadow-fox','Shadow Fox','🦊','ملحمي','Wild','شخصية من مجموعة الكائنات الرقمية.','WLD-001','شخصية رقمية من مجموعة Wild.'),
  ('prism-wing','Prism Wing','🪽','نادر','Elements','جناح متعدد الألوان لهوية ملفك.','ELM-001','عنصر تجميلي من مجموعة Elements.'),
  ('emp-origin','EMP Origin','⚡','أسطوري','Genesis','شارة الإصدار المؤسس لمنظومة EMP.','GEN-002','شارة الإصدار المؤسس.'),
  ('starlight','Starlight','✨','شائع','Cosmos','قطعة مضيئة من مجموعة Cosmos.','COS-002','عنصر تجميلي من مجموعة Cosmos.')
on conflict (id) do update set
  name=excluded.name, symbol=excluded.symbol, rarity=excluded.rarity,
  series=excluded.series, description=excluded.description,
  edition_code=excluded.edition_code, utility=excluded.utility;

create table if not exists public.emp_memberships (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  tier text not null check (tier in ('free','premium_max')),
  status text not null check (status in ('pending','active','expired','cancelled','refunded')),
  starts_at timestamptz,
  ends_at timestamptz,
  provider_reference text,
  created_at timestamptz not null default now(),
  check (ends_at is null or starts_at is null or ends_at > starts_at)
);
create index if not exists emp_memberships_user_status_idx
  on public.emp_memberships(user_id,status,ends_at desc);

create table if not exists public.emp_collectible_entitlements (
  user_id uuid not null references auth.users(id) on delete cascade,
  collectible_id text not null references public.emp_collectible_catalog(id),
  membership_id uuid not null references public.emp_memberships(id),
  granted_at timestamptz not null default now(),
  primary key(user_id,collectible_id)
);

create table if not exists public.emp_collectible_ownership (
  id uuid primary key default gen_random_uuid(),
  collectible_id text not null references public.emp_collectible_catalog(id),
  current_owner_id uuid not null references auth.users(id),
  minted_to_user_id uuid not null references auth.users(id),
  acquired_via text not null check (acquired_via in ('premium_max','market','admin_grant')),
  acquired_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  unique(current_owner_id,collectible_id)
);
create index if not exists emp_collectible_owner_idx
  on public.emp_collectible_ownership(current_owner_id,created_at desc);

create table if not exists public.emp_wallets (
  user_id uuid primary key references auth.users(id) on delete cascade,
  balance_apples bigint not null default 0 check (balance_apples >= 0),
  updated_at timestamptz not null default now()
);

create table if not exists public.emp_market_listings (
  id uuid primary key default gen_random_uuid(),
  ownership_id uuid not null references public.emp_collectible_ownership(id),
  seller_id uuid not null references auth.users(id),
  price_apples bigint not null check (price_apples > 0),
  status text not null default 'active' check (status in ('active','sold','cancelled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create unique index if not exists emp_one_active_listing_per_collectible
  on public.emp_market_listings(ownership_id) where status='active';
create index if not exists emp_market_active_recent_idx
  on public.emp_market_listings(created_at desc) where status='active';

create table if not exists public.emp_market_transactions (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null unique references public.emp_market_listings(id),
  collectible_id text not null references public.emp_collectible_catalog(id),
  ownership_id uuid not null references public.emp_collectible_ownership(id),
  buyer_id uuid not null references auth.users(id),
  seller_id uuid not null references auth.users(id),
  price_apples bigint not null check (price_apples > 0),
  created_at timestamptz not null default now(),
  check (buyer_id <> seller_id)
);

create table if not exists public.emp_collectible_transfers (
  id uuid primary key default gen_random_uuid(),
  ownership_id uuid not null references public.emp_collectible_ownership(id),
  collectible_id text not null references public.emp_collectible_catalog(id),
  from_user_id uuid not null references auth.users(id),
  to_user_id uuid not null references auth.users(id),
  market_transaction_id uuid references public.emp_market_transactions(id),
  transferred_at timestamptz not null default now(),
  check (from_user_id <> to_user_id)
);

create table if not exists public.emp_wallet_ledger (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id),
  delta_apples bigint not null check (delta_apples <> 0),
  balance_after bigint not null check (balance_after >= 0),
  entry_type text not null check (entry_type in ('market_purchase','market_sale','admin_adjustment','apple_issuance','refund')),
  market_transaction_id uuid references public.emp_market_transactions(id),
  note text not null default '',
  created_at timestamptz not null default now()
);
create index if not exists emp_wallet_ledger_user_date_idx
  on public.emp_wallet_ledger(user_id,created_at desc);

-- RLS: clients may read public catalog and active listings, and only their own private rows.
alter table public.emp_collectible_catalog enable row level security;
alter table public.emp_memberships enable row level security;
alter table public.emp_collectible_entitlements enable row level security;
alter table public.emp_collectible_ownership enable row level security;
alter table public.emp_wallets enable row level security;
alter table public.emp_market_listings enable row level security;
alter table public.emp_market_transactions enable row level security;
alter table public.emp_collectible_transfers enable row level security;
alter table public.emp_wallet_ledger enable row level security;

drop policy if exists "catalog is readable" on public.emp_collectible_catalog;
create policy "catalog is readable" on public.emp_collectible_catalog
  for select to authenticated using (is_active);

drop policy if exists "read own memberships" on public.emp_memberships;
create policy "read own memberships" on public.emp_memberships
  for select to authenticated using (user_id=auth.uid());

drop policy if exists "read own collectible entitlements" on public.emp_collectible_entitlements;
create policy "read own collectible entitlements" on public.emp_collectible_entitlements
  for select to authenticated using (user_id=auth.uid());

drop policy if exists "read own collectibles" on public.emp_collectible_ownership;
create policy "read own collectibles" on public.emp_collectible_ownership
  for select to authenticated using (current_owner_id=auth.uid());

drop policy if exists "read own wallet" on public.emp_wallets;
create policy "read own wallet" on public.emp_wallets
  for select to authenticated using (user_id=auth.uid());

drop policy if exists "read active market listings" on public.emp_market_listings;
create policy "read active market listings" on public.emp_market_listings
  for select to authenticated using (status='active' or seller_id=auth.uid());

drop policy if exists "read own market transactions" on public.emp_market_transactions;
create policy "read own market transactions" on public.emp_market_transactions
  for select to authenticated using (buyer_id=auth.uid() or seller_id=auth.uid());

drop policy if exists "read own collectible transfers" on public.emp_collectible_transfers;
create policy "read own collectible transfers" on public.emp_collectible_transfers
  for select to authenticated using (from_user_id=auth.uid() or to_user_id=auth.uid());

drop policy if exists "read own wallet ledger" on public.emp_wallet_ledger;
create policy "read own wallet ledger" on public.emp_wallet_ledger
  for select to authenticated using (user_id=auth.uid());

-- All writes are performed by these trusted database functions, never by client-side balance edits.
create or replace function public.emp_claim_premium_collection()
returns integer
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_user uuid := auth.uid();
  v_membership uuid;
  v_count integer := 0;
begin
  if v_user is null then raise exception 'authentication_required'; end if;
  select m.id into v_membership
  from public.emp_memberships m
  where m.user_id=v_user and m.tier='premium_max' and m.status='active'
    and (m.ends_at is null or m.ends_at > now())
    and (m.starts_at is null or m.starts_at <= now())
  order by m.created_at desc
  limit 1;
  if v_membership is null then raise exception 'active_premium_max_required'; end if;

  -- One entitlement per account and catalog item: selling a collectible never lets
  -- the original holder mint a second copy by calling this function again.
  with newly_granted as (
    insert into public.emp_collectible_entitlements(user_id,collectible_id,membership_id)
    select v_user,c.id,v_membership
    from public.emp_collectible_catalog c
    where c.is_active
    on conflict(user_id,collectible_id) do nothing
    returning collectible_id
  )
  insert into public.emp_collectible_ownership(collectible_id,current_owner_id,minted_to_user_id,acquired_via)
  select collectible_id,v_user,v_user,'premium_max'
  from newly_granted
  on conflict do nothing;
  get diagnostics v_count = row_count;

  insert into public.emp_wallets(user_id,balance_apples)
  values(v_user,0) on conflict(user_id) do nothing;
  return v_count;
end;
$$;

create or replace function public.emp_create_market_listing(
  p_ownership_id uuid,
  p_price_apples bigint
)
returns uuid
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_user uuid := auth.uid();
  v_listing uuid;
begin
  if v_user is null then raise exception 'authentication_required'; end if;
  if p_price_apples is null or p_price_apples <= 0 then raise exception 'invalid_price'; end if;
  if not exists (
    select 1 from public.emp_memberships m
    where m.user_id=v_user and m.tier='premium_max' and m.status='active'
      and (m.ends_at is null or m.ends_at > now())
      and (m.starts_at is null or m.starts_at <= now())
  ) then raise exception 'active_premium_max_required'; end if;

  perform 1 from public.emp_collectible_ownership
  where id=p_ownership_id and current_owner_id=v_user for update;
  if not found then raise exception 'collectible_not_owned'; end if;

  insert into public.emp_market_listings(ownership_id,seller_id,price_apples)
  values(p_ownership_id,v_user,p_price_apples)
  returning id into v_listing;
  return v_listing;
end;
$$;

create or replace function public.emp_cancel_market_listing(p_listing_id uuid)
returns boolean
language plpgsql
security definer
set search_path = public, auth
as $$
declare v_user uuid := auth.uid();
begin
  if v_user is null then raise exception 'authentication_required'; end if;
  update public.emp_market_listings
  set status='cancelled',updated_at=now()
  where id=p_listing_id and seller_id=v_user and status='active';
  return found;
end;
$$;

create or replace function public.emp_buy_market_listing(p_listing_id uuid)
returns uuid
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_buyer uuid := auth.uid();
  v_listing public.emp_market_listings%rowtype;
  v_ownership public.emp_collectible_ownership%rowtype;
  v_tx uuid;
  v_buyer_balance bigint;
  v_seller_balance bigint;
  v_wallet record;
begin
  if v_buyer is null then raise exception 'authentication_required'; end if;

  select * into v_listing from public.emp_market_listings
  where id=p_listing_id for update;
  if not found or v_listing.status <> 'active' then raise exception 'listing_unavailable'; end if;
  if v_listing.seller_id=v_buyer then raise exception 'cannot_buy_own_listing'; end if;

  -- Lock both wallet rows in a deterministic order to reduce deadlock risk.
  insert into public.emp_wallets(user_id,balance_apples)
  values(v_buyer,0) on conflict(user_id) do nothing;
  insert into public.emp_wallets(user_id,balance_apples)
  values(v_listing.seller_id,0) on conflict(user_id) do nothing;
  for v_wallet in
    select user_id from public.emp_wallets
    where user_id in (v_buyer,v_listing.seller_id)
    order by user_id for update
  loop null; end loop;

  select balance_apples into v_buyer_balance from public.emp_wallets where user_id=v_buyer;
  select balance_apples into v_seller_balance from public.emp_wallets where user_id=v_listing.seller_id;
  if v_buyer_balance < v_listing.price_apples then raise exception 'insufficient_apples'; end if;

  select * into v_ownership from public.emp_collectible_ownership
  where id=v_listing.ownership_id and current_owner_id=v_listing.seller_id for update;
  if not found then raise exception 'seller_no_longer_owns_collectible'; end if;

  insert into public.emp_market_transactions
    (listing_id,collectible_id,ownership_id,buyer_id,seller_id,price_apples)
  values
    (v_listing.id,v_ownership.collectible_id,v_ownership.id,v_buyer,v_listing.seller_id,v_listing.price_apples)
  returning id into v_tx;

  update public.emp_wallets set balance_apples=balance_apples-v_listing.price_apples,updated_at=now()
    where user_id=v_buyer returning balance_apples into v_buyer_balance;
  update public.emp_wallets set balance_apples=balance_apples+v_listing.price_apples,updated_at=now()
    where user_id=v_listing.seller_id returning balance_apples into v_seller_balance;

  insert into public.emp_wallet_ledger(user_id,delta_apples,balance_after,entry_type,market_transaction_id,note)
  values
    (v_buyer,-v_listing.price_apples,v_buyer_balance,'market_purchase',v_tx,'شراء مقتنى من سوق EMP'),
    (v_listing.seller_id,v_listing.price_apples,v_seller_balance,'market_sale',v_tx,'بيع مقتنى في سوق EMP');

  update public.emp_collectible_ownership
    set current_owner_id=v_buyer
    where id=v_ownership.id;

  insert into public.emp_collectible_transfers
    (ownership_id,collectible_id,from_user_id,to_user_id,market_transaction_id)
  values
    (v_ownership.id,v_ownership.collectible_id,v_listing.seller_id,v_buyer,v_tx);

  update public.emp_market_listings
    set status='sold',updated_at=now()
    where id=v_listing.id and status='active';
  if not found then raise exception 'listing_race_lost'; end if;

  return v_tx;
end;
$$;

revoke all on function public.emp_claim_premium_collection() from public, anon;
revoke all on function public.emp_create_market_listing(uuid,bigint) from public, anon;
revoke all on function public.emp_cancel_market_listing(uuid) from public, anon;
revoke all on function public.emp_buy_market_listing(uuid) from public, anon;
grant execute on function public.emp_claim_premium_collection() to authenticated;
grant execute on function public.emp_create_market_listing(uuid,bigint) to authenticated;
grant execute on function public.emp_cancel_market_listing(uuid) to authenticated;
grant execute on function public.emp_buy_market_listing(uuid) to authenticated;

-- No client INSERT/UPDATE/DELETE policies are intentionally provided for wallets,
-- ledger, memberships, ownership, listings, transactions or transfers.
-- Apples issuance/top-up is deliberately excluded until its policy is defined and reviewed.

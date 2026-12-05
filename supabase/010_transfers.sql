begin;
alter table public.finance_accounts add column if not exists color text not null default '#6751d5' check(color ~ '^#[0-9A-Fa-f]{6}$');
create table if not exists public.finance_transfers(id uuid primary key default gen_random_uuid(), user_id uuid not null default auth.uid() references auth.users(id) on delete cascade, source_id uuid not null, destination_id uuid not null, amount_cents bigint not null check(amount_cents between 1 and 999999999999), day date not null, description text not null default 'Transferência' check(length(trim(description)) between 1 and 160), canceled boolean not null default false, reversal_day date, check(source_id<>destination_id), check(reversal_day is null or (not canceled and reversal_day>=day)), foreign key(user_id,source_id) references public.finance_accounts(user_id,id), foreign key(user_id,destination_id) references public.finance_accounts(user_id,id));
alter table public.finance_transfers enable row level security;
revoke all on public.finance_transfers from anon;
grant select,insert,update on public.finance_transfers to authenticated;
create policy own_transfers on public.finance_transfers for all to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
commit;

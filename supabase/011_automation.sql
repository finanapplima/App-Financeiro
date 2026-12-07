begin;
alter table public.finance_plans add column if not exists subscription boolean not null default false;
create table if not exists public.finance_preferences(user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,reserve_cents bigint not null default 0 check(reserve_cents between 0 and 999999999999));
alter table public.finance_preferences enable row level security;
revoke all on public.finance_preferences from anon,authenticated;
grant select,insert,update on public.finance_preferences to authenticated;
create policy own_preferences on public.finance_preferences for all to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
commit;

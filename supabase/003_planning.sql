begin;
create table public.finance_plans(id uuid primary key default gen_random_uuid(),user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,account_id uuid not null,category_id uuid not null,kind text not null check(kind in ('income','expense')),description text not null check(length(trim(description)) between 1 and 160),amount_cents bigint not null check(amount_cents between 1 and 999999999999),day date not null,months int not null check(months between 1 and 60),unique(user_id,id),foreign key(user_id,account_id) references public.finance_accounts(user_id,id),foreign key(user_id,category_id,kind) references public.finance_categories(user_id,id,kind));
create table public.finance_plan_done(id uuid primary key default gen_random_uuid(),user_id uuid not null references auth.users(id) on delete cascade,plan_id uuid not null,occurrence int not null,entry_id uuid references public.finance_entries(id) on delete set null,unique(user_id,plan_id,occurrence),foreign key(user_id,plan_id) references public.finance_plans(user_id,id));
alter table public.finance_plans enable row level security;
alter table public.finance_plan_done enable row level security;
revoke all on public.finance_plans,public.finance_plan_done from anon,authenticated;
grant select,insert on public.finance_plans to authenticated;
grant select on public.finance_plan_done to authenticated;
create policy own_rows on public.finance_plans for select to authenticated using(user_id=(select auth.uid()));
create policy own_insert on public.finance_plans for insert to authenticated with check(user_id=(select auth.uid()));
create policy own_rows on public.finance_plan_done for select to authenticated using(user_id=(select auth.uid()));
create function public.finance_confirm_plan(p_plan uuid,p_occurrence int) returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid(); p public.finance_plans%rowtype; e uuid; begin
select * into p from public.finance_plans where id=p_plan and user_id=u for update;
if not found or p_occurrence is null or p_occurrence<0 or p_occurrence>=p.months then raise exception 'Compromisso inválido'; end if;
if exists(select 1 from public.finance_plan_done where user_id=u and plan_id=p_plan and occurrence=p_occurrence and entry_id is not null) then raise exception 'Compromisso já realizado'; end if;
insert into public.finance_entries(user_id,account_id,category_id,kind,description,amount_cents,day) values(u,p.account_id,p.category_id,p.kind,p.description,p.amount_cents,(now() at time zone 'America/Sao_Paulo')::date) returning id into e;
insert into public.finance_plan_done(user_id,plan_id,occurrence,entry_id) values(u,p_plan,p_occurrence,e) on conflict(user_id,plan_id,occurrence) do update set entry_id=excluded.entry_id;
end $$;
revoke all on function public.finance_confirm_plan(uuid,int) from public,anon;
grant execute on function public.finance_confirm_plan(uuid,int) to authenticated;
commit;

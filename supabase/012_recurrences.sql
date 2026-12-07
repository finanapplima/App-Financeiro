begin;
alter table public.finance_plans add column if not exists frequency text not null default 'monthly' check(frequency in ('weekly','fortnightly','monthly','quarterly','semiannual','annual'));
alter table public.finance_plans add column if not exists paused_from int check(paused_from>=0 and paused_from<months);
create or replace function public.finance_series_state(p_plan uuid,p_action text) returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid(); p public.finance_plans%rowtype; i int; start_i int; d date; today date:=(now() at time zone 'America/Sao_Paulo')::date;
begin
select * into p from public.finance_plans where id=p_plan and user_id=u for update;
if not found or p_action is null or p_action not in ('pause','resume','cancel') then raise exception 'Série inválida'; end if;
if p_action='resume' then update public.finance_plans set paused_from=null where id=p_plan and user_id=u; return; end if;
if p_action='pause' and p.paused_from is not null then return; end if;
for i in 0..p.months-1 loop
 d:=case p.frequency when 'weekly' then p.day+i*7 when 'fortnightly' then p.day+i*14 else (p.day+make_interval(months=>i*(case p.frequency when 'quarterly' then 3 when 'semiannual' then 6 when 'annual' then 12 else 1 end)))::date end;
 if d>=today or (p.paused_from is not null and i>=p.paused_from) then
 if start_i is null then start_i:=i; end if;
 if p_action='cancel' then insert into public.finance_plan_done(user_id,plan_id,occurrence,canceled) values(u,p_plan,i,true) on conflict(user_id,plan_id,occurrence) do update set canceled=true where finance_plan_done.entry_id is null; end if;
 end if;
end loop;
if start_i is null then raise exception 'Sem compromissos futuros'; end if;
update public.finance_plans set paused_from=case when p_action='pause' then start_i else null end where id=p_plan and user_id=u;
end $$;
revoke all on function public.finance_series_state(uuid,text) from public,anon;
grant execute on function public.finance_series_state(uuid,text) to authenticated;
create or replace function public.finance_confirm_plan(p_plan uuid,p_occurrence int) returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid(); p public.finance_plans%rowtype; e uuid; begin
select * into p from public.finance_plans where id=p_plan and user_id=u for update;
if not found or p_occurrence is null or p_occurrence<0 or p_occurrence>=p.months then raise exception 'Compromisso inválido'; end if;
if p.paused_from is not null and p_occurrence>=p.paused_from then raise exception 'Compromisso pausado'; end if;
if exists(select 1 from public.finance_plan_done where user_id=u and plan_id=p_plan and occurrence=p_occurrence and (entry_id is not null or canceled)) then raise exception 'Compromisso já realizado ou cancelado'; end if;
insert into public.finance_entries(user_id,account_id,category_id,kind,description,amount_cents,day) values(u,p.account_id,p.category_id,p.kind,p.description,p.amount_cents,(now() at time zone 'America/Sao_Paulo')::date) returning id into e;
insert into public.finance_plan_done(user_id,plan_id,occurrence,entry_id) values(u,p_plan,p_occurrence,e) on conflict(user_id,plan_id,occurrence) do update set entry_id=excluded.entry_id;
end $$;
revoke all on function public.finance_confirm_plan(uuid,int) from public,anon;
grant execute on function public.finance_confirm_plan(uuid,int) to authenticated;
commit;

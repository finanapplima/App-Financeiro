begin;
alter table public.finance_plan_done add column if not exists canceled boolean not null default false;
create or replace function public.finance_cancel_plan(p_plan uuid,p_occurrence int,p_future boolean) returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid(); p public.finance_plans%rowtype; i int;
begin
select * into p from public.finance_plans where id=p_plan and user_id=u for update;
if not found or p_occurrence is null or p_occurrence<0 or p_occurrence>=p.months or p_future is null then raise exception 'Compromisso inválido'; end if;
if exists(select 1 from public.finance_plan_done where user_id=u and plan_id=p_plan and occurrence=p_occurrence and entry_id is not null) then raise exception 'Compromisso realizado'; end if;
for i in p_occurrence..(case when p_future then p.months-1 else p_occurrence end) loop
insert into public.finance_plan_done(user_id,plan_id,occurrence,canceled) values(u,p_plan,i,true)
on conflict(user_id,plan_id,occurrence) do update set canceled=true where finance_plan_done.entry_id is null;
end loop;
end $$;
revoke all on function public.finance_cancel_plan(uuid,int,boolean) from public,anon;
grant execute on function public.finance_cancel_plan(uuid,int,boolean) to authenticated;
create or replace function public.finance_confirm_plan(p_plan uuid,p_occurrence int) returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid(); p public.finance_plans%rowtype; e uuid; begin
select * into p from public.finance_plans where id=p_plan and user_id=u for update;
if not found or p_occurrence is null or p_occurrence<0 or p_occurrence>=p.months then raise exception 'Compromisso inválido'; end if;
if exists(select 1 from public.finance_plan_done where user_id=u and plan_id=p_plan and occurrence=p_occurrence and (entry_id is not null or canceled)) then raise exception 'Compromisso já realizado ou cancelado'; end if;
insert into public.finance_entries(user_id,account_id,category_id,kind,description,amount_cents,day) values(u,p.account_id,p.category_id,p.kind,p.description,p.amount_cents,(now() at time zone 'America/Sao_Paulo')::date) returning id into e;
insert into public.finance_plan_done(user_id,plan_id,occurrence,entry_id) values(u,p_plan,p_occurrence,e) on conflict(user_id,plan_id,occurrence) do update set entry_id=excluded.entry_id;
end $$;
revoke all on function public.finance_confirm_plan(uuid,int) from public,anon;
grant execute on function public.finance_confirm_plan(uuid,int) to authenticated;
commit;

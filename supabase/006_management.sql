begin;
create or replace function public.finance_reopen_plan(p_plan uuid,p_occurrence int) returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid(); e uuid;
begin
perform 1 from public.finance_plans where id=p_plan and user_id=u for update; if not found then raise exception 'Compromisso inválido'; end if;
select entry_id into e from public.finance_plan_done where user_id=u and plan_id=p_plan and occurrence=p_occurrence for update;
if not found or e is null then raise exception 'Compromisso não realizado'; end if;
delete from public.finance_plan_done where user_id=u and plan_id=p_plan and occurrence=p_occurrence;
delete from public.finance_entries where user_id=u and id=e;
end $$;
create or replace function public.finance_edit_plan(p_plan uuid,p_description text,p_amount bigint,p_day date) returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid();
begin
perform 1 from public.finance_plans where id=p_plan and user_id=u for update; if not found then raise exception 'Compromisso inválido'; end if;
if exists(select 1 from public.finance_plan_done where user_id=u and plan_id=p_plan) then raise exception 'Série com histórico não pode ser alterada'; end if;
update public.finance_plans set description=p_description,amount_cents=p_amount,day=p_day where id=p_plan and user_id=u;
end $$;
create or replace function public.finance_reopen_invoice(p_card uuid,p_month date) returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid();
begin
perform 1 from public.finance_cards where id=p_card and user_id=u for update; if not found then raise exception 'Cartão inválido'; end if;
delete from public.finance_card_payments where user_id=u and card_id=p_card and invoice_month=p_month;
if not found then raise exception 'Fatura não paga'; end if;
end $$;
create or replace function public.finance_remove_part(p_part uuid) returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid(); c uuid; m date;
begin
select card_id into c from public.finance_card_installments where id=p_part and user_id=u; if not found then raise exception 'Parcela inválida'; end if;
perform 1 from public.finance_cards where id=c and user_id=u for update;
select invoice_month into m from public.finance_card_installments where id=p_part and user_id=u; if not found then raise exception 'Parcela inválida'; end if;
if exists(select 1 from public.finance_card_payments where user_id=u and card_id=c and invoice_month=m) then raise exception 'Fatura paga'; end if;
delete from public.finance_card_installments where id=p_part and user_id=u;
end $$;
revoke all on function public.finance_reopen_plan(uuid,int),public.finance_edit_plan(uuid,text,bigint,date),public.finance_reopen_invoice(uuid,date),public.finance_remove_part(uuid) from public,anon;
grant execute on function public.finance_reopen_plan(uuid,int),public.finance_edit_plan(uuid,text,bigint,date),public.finance_reopen_invoice(uuid,date),public.finance_remove_part(uuid) to authenticated;
commit;

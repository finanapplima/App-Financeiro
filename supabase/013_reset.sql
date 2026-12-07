begin;
create or replace function public.finance_reset_my_data(p_confirmation text) returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid();
begin
if u is null or p_confirmation is distinct from 'REINICIAR' then raise exception 'Confirmação inválida'; end if;
delete from public.finance_plan_done where user_id=u;
delete from public.finance_card_payments where user_id=u;
delete from public.finance_card_installments where user_id=u;
delete from public.finance_transfers where user_id=u;
delete from public.finance_entries where user_id=u;
delete from public.finance_plans where user_id=u;
delete from public.finance_budgets where user_id=u;
delete from public.finance_goals where user_id=u;
delete from public.finance_cards where user_id=u;
delete from public.finance_categories where user_id=u;
delete from public.finance_accounts where user_id=u;
delete from public.finance_preferences where user_id=u;
end $$;
revoke all on function public.finance_reset_my_data(text) from public,anon;
grant execute on function public.finance_reset_my_data(text) to authenticated;
commit;

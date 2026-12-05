begin;
create or replace function public.finance_edit_card(p_card uuid,p_name text,p_limit bigint,p_close int,p_due int) returns void language plpgsql security definer set search_path='' as $$
declare c public.finance_cards%rowtype; u uuid:=auth.uid(); used bigint;
begin
select * into c from public.finance_cards where id=p_card and user_id=u for update;
if not found then raise exception 'Cartão inválido'; end if;
if (p_close<>c.closing_day or p_due<>c.due_day) and exists(select 1 from public.finance_card_installments where card_id=p_card and user_id=u) then raise exception 'Datas não podem mudar em cartão com histórico'; end if;
select coalesce(sum(x.amount_cents),0) into used from public.finance_card_installments x where x.card_id=p_card and x.user_id=u and not exists(select 1 from public.finance_card_payments p where p.user_id=u and p.card_id=p_card and p.invoice_month=x.invoice_month);
if p_limit<used then raise exception 'Limite inferior ao valor utilizado'; end if;
update public.finance_cards set name=trim(p_name),limit_cents=p_limit,closing_day=p_close,due_day=p_due where id=p_card and user_id=u;
end $$;
revoke all on function public.finance_edit_card(uuid,text,bigint,int,int) from public,anon;
grant execute on function public.finance_edit_card(uuid,text,bigint,int,int) to authenticated;
commit;

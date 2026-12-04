begin;
create table public.finance_cards(id uuid primary key default gen_random_uuid(),user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,name text not null check(length(trim(name)) between 1 and 80),limit_cents bigint not null check(limit_cents between 1 and 999999999999),closing_day int not null check(closing_day between 1 and 28),due_day int not null check(due_day between 1 and 28),unique(user_id,id));
create table public.finance_card_installments(id uuid primary key default gen_random_uuid(),user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,card_id uuid not null,description text not null check(length(trim(description)) between 1 and 160),purchase_day date not null,invoice_month date not null check(extract(day from invoice_month)=1),amount_cents bigint not null check(amount_cents between 1 and 999999999999),part int not null,total_parts int not null check(total_parts between 1 and 48),check(part between 1 and total_parts),foreign key(user_id,card_id) references public.finance_cards(user_id,id));
create table public.finance_card_payments(id uuid primary key default gen_random_uuid(),user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,card_id uuid not null,account_id uuid not null,invoice_month date not null,amount_cents bigint not null check(amount_cents>0),day date not null,unique(user_id,card_id,invoice_month),foreign key(user_id,card_id) references public.finance_cards(user_id,id),foreign key(user_id,account_id) references public.finance_accounts(user_id,id));
do $$ declare t text; begin foreach t in array array['finance_cards','finance_card_installments','finance_card_payments'] loop execute format('alter table public.%I enable row level security',t); execute format('revoke all on public.%I from anon, authenticated',t); execute format('grant select on public.%I to authenticated',t); execute format('create policy own_rows on public.%I for select to authenticated using (user_id=(select auth.uid()))',t); end loop; end $$;
grant insert on public.finance_cards to authenticated;
create policy own_insert on public.finance_cards for insert to authenticated with check(user_id=(select auth.uid()));
create function public.finance_buy(p_card uuid,p_description text,p_amount bigint,p_parts int,p_day date) returns void language plpgsql security definer set search_path='' as $$
declare c public.finance_cards%rowtype; m date; used bigint; i int; u uuid:=auth.uid(); begin
select * into c from public.finance_cards where id=p_card and user_id=u for update; if not found then raise exception 'Cartão inválido'; end if;
if p_amount is null or p_parts is null or p_day is null or p_amount<1 or p_amount>999999999999 or p_parts not between 1 and 48 or p_amount<p_parts or p_day>(now() at time zone 'America/Sao_Paulo')::date then raise exception 'Compra inválida'; end if;
select coalesce(sum(x.amount_cents),0) into used from public.finance_card_installments x where x.card_id=p_card and x.user_id=u and not exists(select 1 from public.finance_card_payments p where p.user_id=u and p.card_id=p_card and p.invoice_month=x.invoice_month);
if used+p_amount>c.limit_cents then raise exception 'Limite insuficiente'; end if;
m:=date_trunc('month',p_day)::date; if extract(day from p_day)>c.closing_day then m:=(m+interval '1 month')::date; end if; if c.due_day<=c.closing_day then m:=(m+interval '1 month')::date; end if;
for i in 1..p_parts loop
if exists(select 1 from public.finance_card_payments where user_id=u and card_id=p_card and invoice_month=m) then raise exception 'Fatura já paga'; end if;
insert into public.finance_card_installments(user_id,card_id,description,purchase_day,invoice_month,amount_cents,part,total_parts) values(u,p_card,p_description,p_day,m,p_amount/p_parts+case when i<=p_amount%p_parts then 1 else 0 end,i,p_parts); m:=(m+interval '1 month')::date;
end loop; end $$;
create function public.finance_pay(p_card uuid,p_month date,p_account uuid) returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid(); a bigint; begin
perform 1 from public.finance_cards where id=p_card and user_id=u for update; if not found then raise exception 'Cartão inválido'; end if;
if not exists(select 1 from public.finance_accounts where id=p_account and user_id=u) then raise exception 'Conta inválida'; end if;
select coalesce(sum(amount_cents),0) into a from public.finance_card_installments where user_id=u and card_id=p_card and invoice_month=p_month; if a<=0 then raise exception 'Fatura vazia'; end if;
insert into public.finance_card_payments(user_id,card_id,account_id,invoice_month,amount_cents,day) values(u,p_card,p_account,p_month,a,(now() at time zone 'America/Sao_Paulo')::date); end $$;
revoke all on function public.finance_buy(uuid,text,bigint,int,date) from public,anon;
revoke all on function public.finance_pay(uuid,date,uuid) from public,anon;
grant execute on function public.finance_buy(uuid,text,bigint,int,date),public.finance_pay(uuid,date,uuid) to authenticated;
commit;

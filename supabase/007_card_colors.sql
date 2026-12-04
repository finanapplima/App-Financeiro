begin;
alter table public.finance_cards add column if not exists color text check (color in ('purple','blue','black','green','red','gold','pink','graphite'));
grant update (color) on public.finance_cards to authenticated;
create policy own_color_update on public.finance_cards for update to authenticated using (user_id=(select auth.uid())) with check (user_id=(select auth.uid()));
commit;

begin;
alter table public.finance_categories add column if not exists color text not null default '#6751d5' check (color ~ '^#[0-9A-Fa-f]{6}$');
alter table public.finance_categories add column if not exists icon text not null default '◇' check (char_length(icon) between 1 and 12);
commit;

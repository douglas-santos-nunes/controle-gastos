-- Controle de Gastos: tabelas no Supabase (projeto carga-total)
-- Cada usuário só enxerga a própria linha (RLS). Os dados do painel ficam num JSON só.

create table if not exists public.gastos_painel (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  dados jsonb not null,
  atualizado_em timestamptz not null default now()
);

-- uma cópia por dia (a última alteração do dia), para recuperar se algo der errado
create table if not exists public.gastos_historico (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  dia date not null default current_date,
  dados jsonb not null,
  criado_em timestamptz not null default now(),
  unique (user_id, dia)
);

alter table public.gastos_painel enable row level security;
alter table public.gastos_historico enable row level security;

drop policy if exists "gastos_painel: dono" on public.gastos_painel;
create policy "gastos_painel: dono" on public.gastos_painel
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "gastos_historico: dono le" on public.gastos_historico;
create policy "gastos_historico: dono le" on public.gastos_historico
  for select to authenticated
  using ((select auth.uid()) = user_id);

revoke all on public.gastos_painel, public.gastos_historico from anon;

create or replace function public.gastos_snapshot() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  new.atualizado_em := now();
  insert into public.gastos_historico (user_id, dia, dados)
  values (new.user_id, current_date, new.dados)
  on conflict (user_id, dia) do update set dados = excluded.dados, criado_em = now();
  return new;
end $$;

revoke all on function public.gastos_snapshot() from public, anon, authenticated;

drop trigger if exists gastos_painel_snapshot on public.gastos_painel;
create trigger gastos_painel_snapshot
  before insert or update on public.gastos_painel
  for each row execute function public.gastos_snapshot();

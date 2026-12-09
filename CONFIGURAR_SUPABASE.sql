-- Ejecuta este SQL en el SQL Editor del NUEVO proyecto Supabase de Mi Agenda.
-- No lo ejecutes sobre el proyecto Bedón Acuacultura.
create table if not exists public.agenda_shared (
 user_id uuid primary key references auth.users(id) on delete cascade,
 payload jsonb not null default '{}'::jsonb,
 revision bigint not null default 0,
 updated_at timestamptz not null default now(),
 constraint nonnegative_revision check (revision >= 0),
 constraint no_contacts_in_payload check (not (payload ? 'contacts'))
);
alter table public.agenda_shared enable row level security;
revoke all on table public.agenda_shared from anon;
grant select, insert, update on public.agenda_shared to authenticated;
create policy "Leer solo mi agenda" on public.agenda_shared for select to authenticated using ((select auth.uid()) = user_id);
create policy "Crear solo mi agenda" on public.agenda_shared for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "Editar solo mi agenda" on public.agenda_shared for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

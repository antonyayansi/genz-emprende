-- =============================================================
-- RUTA FORMAL — Extensiones de esquema
-- Ejecuta DESPUÉS de schema.sql en Supabase SQL Editor
-- =============================================================

-- Perfil extendido (perfilamiento + inscripción)
alter table public.profiles add column if not exists route text
  check (route is null or route in ('autoempleo', 'empleo'));
alter table public.profiles add column if not exists district text;
alter table public.profiles add column if not exists age int;
alter table public.profiles add column if not exists occupation text;
alter table public.profiles add column if not exists income_range text;
alter table public.profiles add column if not exists education_level text;
alter table public.profiles add column if not exists phone text;
alter table public.profiles add column if not exists dni text;
alter table public.profiles add column if not exists onboarding_completed boolean not null default false;
alter table public.profiles add column if not exists chatbot_answers jsonb default '{}'::jsonb;

-- Metadatos de módulos mensuales
alter table public.courses add column if not exists month_number int;
alter table public.courses add column if not exists milestone text;
alter table public.courses add column if not exists deliverable_desc text;

-- Biblioteca de recursos
create table if not exists public.resources (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  category text not null check (category in (
    'plantillas', 'formalizacion', 'estado', 'marketing', 'comunidad'
  )),
  url text not null,
  icon text not null default '📄',
  position int not null default 0,
  is_external boolean not null default true,
  created_at timestamptz not null default now()
);

-- Entregables por módulo
create table if not exists public.deliverables (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.courses (id) on delete cascade,
  title text not null,
  description text,
  checklist jsonb not null default '[]'::jsonb,
  position int not null default 0
);

-- Envíos de entregables por participante
create table if not exists public.deliverable_submissions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  deliverable_id uuid not null references public.deliverables (id) on delete cascade,
  notes text,
  file_url text,
  status text not null default 'pendiente'
    check (status in ('pendiente', 'en_revision', 'aprobado', 'rechazado')),
  feedback text,
  submitted_at timestamptz not null default now(),
  reviewed_at timestamptz,
  unique (user_id, deliverable_id)
);

create index if not exists idx_resources_category on public.resources (category, position);
create index if not exists idx_deliverables_course on public.deliverables (course_id);
create index if not exists idx_submissions_user on public.deliverable_submissions (user_id);

-- RLS
alter table public.resources enable row level security;
alter table public.deliverables enable row level security;
alter table public.deliverable_submissions enable row level security;

drop policy if exists "recursos: lectura pública" on public.resources;
create policy "recursos: lectura pública" on public.resources
  for select using (true);

drop policy if exists "entregables: lectura pública" on public.deliverables;
create policy "entregables: lectura pública" on public.deliverables
  for select using (true);

drop policy if exists "envíos: leer propios" on public.deliverable_submissions;
create policy "envíos: leer propios" on public.deliverable_submissions
  for select using (auth.uid() = user_id);

drop policy if exists "envíos: crear propios" on public.deliverable_submissions;
create policy "envíos: crear propios" on public.deliverable_submissions
  for insert with check (auth.uid() = user_id);

drop policy if exists "envíos: actualizar propios" on public.deliverable_submissions;
create policy "envíos: actualizar propios" on public.deliverable_submissions
  for update using (auth.uid() = user_id);

-- Admin: leer todos los perfiles
drop policy if exists "admin: leer perfiles" on public.profiles;
create policy "admin: leer perfiles" on public.profiles
  for select using (
    exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
  );

-- Admin: leer todas las inscripciones
drop policy if exists "admin: leer inscripciones" on public.enrollments;
create policy "admin: leer inscripciones" on public.enrollments
  for select using (
    exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
  );

-- Admin: leer todos los envíos
drop policy if exists "admin: leer envíos" on public.deliverable_submissions;
create policy "admin: leer envíos" on public.deliverable_submissions
  for select using (
    exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
  );

drop policy if exists "admin: actualizar envíos" on public.deliverable_submissions;
create policy "admin: actualizar envíos" on public.deliverable_submissions
  for update using (
    exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
  );

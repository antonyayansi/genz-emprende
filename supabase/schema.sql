-- =============================================================
-- Generación Z emprende — Esquema de base de datos
-- Ejecuta este archivo en: Supabase Dashboard → SQL Editor
-- (o `supabase db push` si usas la CLI)
-- =============================================================

-- ---------- Limpieza opcional (descomenta para reinstalar) ----------
-- drop table if exists public.lesson_progress cascade;
-- drop table if exists public.enrollments cascade;
-- drop table if exists public.lessons cascade;
-- drop table if exists public.modules cascade;
-- drop table if exists public.courses cascade;
-- drop table if exists public.profiles cascade;

-- ---------------------------- PROFILES ----------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text,
  avatar_url text,
  role text not null default 'student' check (role in ('student', 'admin')),
  created_at timestamptz not null default now()
);

-- ---------------------------- COURSES -----------------------------
create table if not exists public.courses (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  title text not null,
  summary text not null,
  description text,
  level text not null default 'Inicial' check (level in ('Inicial', 'Intermedio', 'Avanzado')),
  category text not null default 'Formalización',
  duration_minutes int not null default 0,
  cover_emoji text not null default '📦',
  accent text not null default 'ember',
  position int not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

-- ---------------------------- MODULES -----------------------------
create table if not exists public.modules (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.courses (id) on delete cascade,
  title text not null,
  position int not null default 0
);

-- ---------------------------- LESSONS -----------------------------
create table if not exists public.lessons (
  id uuid primary key default gen_random_uuid(),
  module_id uuid not null references public.modules (id) on delete cascade,
  title text not null,
  summary text,
  content text,
  video_url text,
  duration_minutes int not null default 0,
  position int not null default 0
);

-- -------------------------- ENROLLMENTS ---------------------------
create table if not exists public.enrollments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  course_id uuid not null references public.courses (id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (user_id, course_id)
);

-- ------------------------ LESSON PROGRESS -------------------------
create table if not exists public.lesson_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  lesson_id uuid not null references public.lessons (id) on delete cascade,
  completed boolean not null default true,
  completed_at timestamptz default now(),
  unique (user_id, lesson_id)
);

-- ----------------------- ÍNDICES ÚTILES ---------------------------
create index if not exists idx_modules_course on public.modules (course_id, position);
create index if not exists idx_lessons_module on public.lessons (module_id, position);
create index if not exists idx_enrollments_user on public.enrollments (user_id);
create index if not exists idx_progress_user on public.lesson_progress (user_id);

-- =============================================================
-- Crear perfil automáticamente al registrarse (Google, etc.)
-- =============================================================
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, avatar_url)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name'),
    new.raw_user_meta_data ->> 'avatar_url'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- =============================================================
-- ROW LEVEL SECURITY
-- =============================================================
alter table public.profiles enable row level security;
alter table public.courses enable row level security;
alter table public.modules enable row level security;
alter table public.lessons enable row level security;
alter table public.enrollments enable row level security;
alter table public.lesson_progress enable row level security;

-- Profiles: cada quien ve y edita el suyo
drop policy if exists "perfil propio: leer" on public.profiles;
create policy "perfil propio: leer" on public.profiles
  for select using (auth.uid() = id);

drop policy if exists "perfil propio: actualizar" on public.profiles;
create policy "perfil propio: actualizar" on public.profiles
  for update using (auth.uid() = id);

drop policy if exists "perfil propio: insertar" on public.profiles;
create policy "perfil propio: insertar" on public.profiles
  for insert with check (auth.uid() = id);

-- Catálogo (cursos / módulos / lecciones): lectura pública del contenido publicado
drop policy if exists "cursos: lectura pública" on public.courses;
create policy "cursos: lectura pública" on public.courses
  for select using (is_published = true);

drop policy if exists "módulos: lectura pública" on public.modules;
create policy "módulos: lectura pública" on public.modules
  for select using (true);

drop policy if exists "lecciones: lectura pública" on public.lessons;
create policy "lecciones: lectura pública" on public.lessons
  for select using (true);

-- Inscripciones: solo del propio usuario
drop policy if exists "inscripciones: leer propias" on public.enrollments;
create policy "inscripciones: leer propias" on public.enrollments
  for select using (auth.uid() = user_id);

drop policy if exists "inscripciones: crear propias" on public.enrollments;
create policy "inscripciones: crear propias" on public.enrollments
  for insert with check (auth.uid() = user_id);

drop policy if exists "inscripciones: borrar propias" on public.enrollments;
create policy "inscripciones: borrar propias" on public.enrollments
  for delete using (auth.uid() = user_id);

-- Progreso: solo del propio usuario
drop policy if exists "progreso: leer propio" on public.lesson_progress;
create policy "progreso: leer propio" on public.lesson_progress
  for select using (auth.uid() = user_id);

drop policy if exists "progreso: crear propio" on public.lesson_progress;
create policy "progreso: crear propio" on public.lesson_progress
  for insert with check (auth.uid() = user_id);

drop policy if exists "progreso: actualizar propio" on public.lesson_progress;
create policy "progreso: actualizar propio" on public.lesson_progress
  for update using (auth.uid() = user_id);

drop policy if exists "progreso: borrar propio" on public.lesson_progress;
create policy "progreso: borrar propio" on public.lesson_progress
  for delete using (auth.uid() = user_id);

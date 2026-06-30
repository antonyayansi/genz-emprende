# RUTA FORMAL · Crece, Formalízate, Emprende v2

Plataforma LMS para el programa de capacitación y formalización de jóvenes
independientes de **25 a 29 años en Lima Metropolitana**.

> Vue 3 + Vite + TypeScript · Pinia · Tailwind · shadcn-vue · Supabase · DeepSeek (opcional)

---

## Qué incluye

| Página | Ruta | Descripción |
|--------|------|-------------|
| Landing | `/` | Hero, beneficios, dos rutas, 6 meses, testimonios |
| Inscripción | `/inscripcion` | Chatbot (4 preguntas) + formulario de perfilamiento |
| Dashboard | `/dashboard` | 6 módulos, progreso, entregables, hitos |
| Módulos | `/cursos` | Catálogo de los 6 meses del programa |
| Biblioteca | `/recursos` | Plantillas, SUNAT, Verifica tu Chamba, CIFA, etc. |
| Admin | `/admin` | Panel del gestor público (solo rol `admin`) |

---

## 1. Instalación

```bash
npm install
cp .env.example .env
```

## 2. Variables de entorno (`.env`)

```env
# Obligatorio — Supabase Dashboard → Project Settings → API
VITE_SUPABASE_URL=https://TU-PROYECTO.supabase.co
VITE_SUPABASE_ANON_KEY=tu-clave-anon-publica

# Opcional — Chatbot con DeepSeek (https://platform.deepseek.com)
VITE_DEEPSEEK_API_KEY=
VITE_DEEPSEEK_API_URL=https://api.deepseek.com/v1/chat/completions
VITE_DEEPSEEK_MODEL=deepseek-chat
```

Sin `VITE_DEEPSEEK_API_KEY` el chatbot funciona en **modo guiado** (preguntas predefinidas).

> Google OAuth se configura en **Supabase Dashboard**, no en `.env`.

## 3. Base de datos (Supabase SQL Editor)

Ejecuta en este orden:

1. `supabase/schema.sql`
2. `supabase/migration-ruta-formal.sql`
3. `supabase/seed-ruta-formal.sql`

## 4. Crear un administrador

Tras registrarte con Google, ejecuta en SQL Editor (reemplaza el email):

```sql
update public.profiles
set role = 'admin'
where id = (
  select id from auth.users where email = 'tu-email@gmail.com'
);
```

## 5. Google OAuth (manual)

1. [Google Cloud Console](https://console.cloud.google.com/) → OAuth Client ID (Web)
2. Supabase → Authentication → Providers → Google
3. Supabase → URL Configuration:
   - Site URL: `http://localhost:5173`
   - Redirect: `http://localhost:5173/auth/callback`

## 6. Ejecutar

```bash
npm run dev       # http://localhost:5173
npm run build     # producción
```

---

## Flujo del participante

1. Landing → **Quiero formalizarme**
2. Chatbot (4 preguntas) → Formulario de perfilamiento
3. Login con Google → Confirmación automática
4. Dashboard con 6 módulos mensuales
5. Entregables por mes → Revisión desde panel admin

## Paleta de diseño

- Azul principal `#1A3A5C` · Verde `#2E7D32` · Naranja CTA `#E67E22`
- Tipografía: Montserrat (títulos) + Inter (cuerpo)

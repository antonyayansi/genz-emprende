# Generación Z emprende

Plataforma de cursos para la **formalización del trabajo** pensada para jóvenes emprendedores.
Aprende a registrar tu negocio, facturar, pagar impuestos sin miedo, cotizar seguridad
social y ordenar tus finanzas — todo a tu ritmo.

> Construido con **Vue 3 + Vite + TypeScript**, **Vue Router**, **Pinia**, **shadcn-vue** (sobre
> reka-ui), **Tailwind CSS**, **vue-sonner** y **Supabase** (auth con Google + base de datos).

---

## Identidad de diseño

No es un tema genérico de IA. La interfaz usa una identidad propia y minimalista:

- **Paleta "papel cálido + ámbar/ember"**: fondo crema, tinta casi negra y un único acento naranja.
- **Tipografía con carácter**: `Space Grotesk` para títulos, `Inter` para texto.
- Detalles: subrayado tipo trazo (`.ink-underline`), retícula de puntos (`.dot-grid`),
  micro-animaciones y un modo oscuro listo (variables CSS en `src/assets/index.css`).

---

## 1. Requisitos

- Node.js 20+ (probado con 22)
- Una cuenta de [Supabase](https://supabase.com)

## 2. Instalación

```bash
npm install
```

## 3. Variables de entorno

Ya hay un archivo `.env` con las credenciales del proyecto. Si vas a usar **tu propio**
proyecto de Supabase, copia el ejemplo y reemplaza los valores:

```bash
cp .env.example .env
```

```env
VITE_SUPABASE_URL=https://TU-PROYECTO.supabase.co
VITE_SUPABASE_ANON_KEY=tu-clave-anon-publica
```

> Solo se usa la clave **anon** (pública) en el frontend. **Nunca** pongas la `service_role`
> en variables `VITE_*`: esa clave es secreta y solo debe usarse en el servidor.

## 4. Configurar la base de datos (Supabase)

En el **Dashboard de Supabase → SQL Editor**, ejecuta en este orden:

1. `supabase/schema.sql` → crea tablas, RLS, políticas y el trigger que crea el perfil
   automáticamente cuando alguien entra con Google.
2. `supabase/seed.sql` → carga el catálogo de 6 cursos con módulos y lecciones reales.

Ambos archivos son **idempotentes** (puedes correrlos de nuevo sin duplicar datos).

## 5. Activar el login con Google ⚠️ (paso manual obligatorio)

El código ya implementa el flujo OAuth; solo falta habilitar el proveedor:

### a) Crear credenciales en Google Cloud

1. Entra a [Google Cloud Console](https://console.cloud.google.com/) → crea/usa un proyecto.
2. **APIs & Services → OAuth consent screen**: configúralo (tipo *External*) y publícalo.
3. **APIs & Services → Credentials → Create Credentials → OAuth client ID**.
   - Tipo: *Web application*.
   - **Authorized JavaScript origins**:
     - `http://localhost:5173`
     - tu dominio de producción (ej. `https://tu-app.com`)
   - **Authorized redirect URIs** (¡importante!): la URL de callback de Supabase:
     - `https://aepayhmrqziwingshfpx.supabase.co/auth/v1/callback`
       *(reemplaza por la URL de tu proyecto si usas otro)*
4. Copia el **Client ID** y el **Client Secret**.

### b) Habilitar Google en Supabase

1. Dashboard de Supabase → **Authentication → Providers → Google**.
2. Activa el proveedor y pega el **Client ID** y **Client Secret**. Guarda.

### c) Configurar las URLs de redirección de la app

1. Dashboard → **Authentication → URL Configuration**.
2. **Site URL**: `http://localhost:5173` (y tu dominio en producción).
3. **Redirect URLs**: agrega
   - `http://localhost:5173/auth/callback`
   - `https://TU-DOMINIO/auth/callback`

La app redirige a `/auth/callback` tras el login (ver `src/stores/auth.ts` y
`src/views/AuthCallbackView.vue`).

## 6. Ejecutar

```bash
npm run dev       # entorno de desarrollo → http://localhost:5173
npm run build     # build de producción (typecheck + bundle)
npm run preview   # previsualizar el build
npm run typecheck # solo verificación de tipos
```

---

## Estructura del proyecto

```
src/
├─ assets/index.css        # design system (variables, capas Tailwind)
├─ components/
│  ├─ brand/               # Logo, ícono de Google
│  ├─ layout/              # Navbar, Footer
│  ├─ ui/                  # primitivos estilo shadcn-vue (Button, Card, ...)
│  └─ CourseCard.vue
├─ lib/
│  ├─ supabase.ts          # cliente de Supabase
│  └─ utils.ts             # cn(), helpers de formato
├─ router/index.ts         # rutas + guard de autenticación
├─ stores/
│  ├─ auth.ts              # sesión, perfil, login/logout con Google
│  └─ courses.ts           # catálogo, inscripciones y progreso
├─ types/database.ts       # tipos del dominio
└─ views/                  # Home, Cursos, Detalle, Lección, Dashboard, Login, ...
supabase/
├─ schema.sql              # tablas + RLS + trigger de perfiles
└─ seed.sql                # contenido de ejemplo
```

## Modelo de datos

| Tabla              | Para qué sirve                                            |
| ------------------ | -------------------------------------------------------- |
| `profiles`         | Perfil del usuario (se crea solo al registrarse)         |
| `courses`          | Cursos publicados                                        |
| `modules`          | Módulos de cada curso                                    |
| `lessons`          | Lecciones (contenido en texto/markdown ligero)          |
| `enrollments`      | Inscripción de un usuario a un curso                     |
| `lesson_progress`  | Lecciones marcadas como completadas                      |

Todas las tablas tienen **Row Level Security**: el catálogo es de lectura pública, pero
las inscripciones y el progreso solo los ve y modifica su dueño.

## Funcionalidades

- Landing con identidad propia, catálogo con búsqueda y filtros por nivel.
- Detalle de curso con temario, inscripción gratuita y barra de progreso.
- Reproductor/lector de lecciones con navegación lateral y marcado de avance.
- Panel del estudiante con métricas y "mis cursos".
- Autenticación con Google, sesión persistente y guard de rutas.
- Notificaciones con vue-sonner.

---

## ¿Qué falta configurar? (resumen)

- [ ] Ejecutar `supabase/schema.sql` y `supabase/seed.sql` en el SQL Editor.
- [ ] Habilitar el proveedor **Google** en Authentication → Providers.
- [ ] Configurar **Site URL** y **Redirect URLs** (incluyendo `/auth/callback`).

Con esos tres pasos, `npm run dev` queda 100% funcional.

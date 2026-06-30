-- =============================================================
-- RUTA FORMAL — Catálogo del programa (6 módulos mensuales)
-- Ejecuta DESPUÉS de schema.sql y migration-ruta-formal.sql
-- =============================================================

-- ----------------------------- MÓDULOS MENSUALES -----------------------------
insert into public.courses (
  slug, title, summary, description, level, category,
  duration_minutes, cover_emoji, accent, position,
  month_number, milestone, deliverable_desc
)
values
  ('mes-1-bootcamp-ventas',
   'Mes 1 · Bootcamp de venta rápida y flujo de caja',
   'Tus primeras ventas y campaña en redes sociales.',
   'Aprende a vender rápido, organizar tu flujo de caja y lanzar tu presencia en redes. Hito: 2 redes con 200 seguidores y 20 clientes contactados.',
   'Inicial', 'RUTA FORMAL', 120, '🚀', 'ember', 1, 1,
   'Primeras ventas y campaña en redes',
   '2 redes sociales creadas con 200 seguidores, 20 clientes contactados'),

  ('mes-2-costos-precios',
   'Mes 2 · Costos, precios y rentabilidad básica',
   'Define tu precio y entiende si ganas o pierdes.',
   'Plantilla de costos, precio definido y flujo de caja detallado. Hito: 8 publicaciones y 400 seguidores.',
   'Inicial', 'RUTA FORMAL', 100, '📊', 'sand', 2, 2,
   'Plantilla de costos y precio definido',
   'Flujo de caja detallado, 8 publicaciones, 400 seguidores'),

  ('mes-3-marketing-ia',
   'Mes 3 · Ventas digitales y marketing con IA',
   'Campaña digital activa usando herramientas con IA.',
   'Estrategia de marketing digital de 5 días. Hito: 16 publicaciones y 600 seguidores.',
   'Intermedio', 'RUTA FORMAL', 110, '🤖', 'ink', 3, 3,
   'Campaña digital activa de 5 días',
   'Estrategia de marketing, 16 publicaciones, 600 seguidores'),

  ('mes-4-imagen-catalogo',
   'Mes 4 · Imagen, catálogo y atención al cliente',
   'Tu catálogo básico y protocolo de atención.',
   'Plan de negocio completo, catálogo y protocolo de atención. Hito: 32 publicaciones y 800 seguidores.',
   'Intermedio', 'RUTA FORMAL', 95, '🎨', 'ember', 4, 4,
   'Catálogo básico y protocolo de atención',
   'Plan de negocio completo, 32 publicaciones, 800 seguidores'),

  ('mes-5-formalizacion',
   'Mes 5 · Gestión y formalización progresiva',
   'Obtén tu RUC y define tu régimen tributario.',
   'RUC activo, régimen tributario definido y ruta de formalización personalizada. Hito: 50 publicaciones y 1000 seguidores.',
   'Avanzado', 'RUTA FORMAL', 130, '📋', 'sand', 5, 5,
   'RUC activo y ruta de formalización',
   'RUC activo, régimen tributario definido, 50 publicaciones, 1000 seguidores'),

  ('mes-6-cierre',
   'Mes 6 · Articulación comercial y cierre',
   'Pitch final y participación en vitrina/feria.',
   'Prepara tu pitch, vitrina digital y cierra el programa. Hito: 80 publicaciones y 1500 seguidores.',
   'Avanzado', 'RUTA FORMAL', 90, '🏆', 'ink', 6, 6,
   'Pitch final y vitrina/feria',
   'Pitch final, vitrina digital, 80 publicaciones, 1500 seguidores')
on conflict (slug) do update set
  title = excluded.title,
  summary = excluded.summary,
  description = excluded.description,
  month_number = excluded.month_number,
  milestone = excluded.milestone,
  deliverable_desc = excluded.deliverable_desc;

-- Módulos internos (secciones) por mes
insert into public.modules (course_id, title, position)
select c.id, v.title, v.pos
from public.courses c
cross join lateral (values
  ('Clases en video', 1),
  ('Material de apoyo', 2),
  ('Práctica guiada', 3)
) as v(title, pos)
where c.category = 'RUTA FORMAL'
  and not exists (select 1 from public.modules m where m.course_id = c.id);

-- Lecciones de ejemplo por cada módulo mensual
insert into public.lessons (module_id, title, summary, content, duration_minutes, position)
select m.id, v.title, v.summary, v.content, v.dur, v.pos
from public.courses c
join public.modules m on m.course_id = c.id and m.position = 1
cross join lateral (values
  ('Bienvenida al mes', 'Qué vas a lograr este mes', 'En esta lección verás el objetivo del mes y cómo medir tu avance. ¡Vamos paso a paso!', 8, 1),
  ('Conceptos clave', 'Lo esencial en lenguaje simple', 'Aprende los conceptos básicos sin tecnicismos. Puedes pausar y volver cuando quieras.', 12, 2),
  ('Caso práctico', 'Un ejemplo real de un joven como tú', 'Miramos un caso de Lima Metropolitana para que veas cómo aplicarlo a tu negocio.', 15, 3),
  ('Tu plan de acción', 'Qué hacer esta semana', 'Lista concreta de tareas para avanzar antes de la siguiente clase.', 10, 4),
  ('Preguntas frecuentes', 'Dudas comunes resueltas', 'Respuestas cortas a las preguntas que más nos hacen los participantes.', 8, 5)
) as v(title, summary, content, dur, pos)
where c.category = 'RUTA FORMAL'
  and not exists (
    select 1 from public.lessons l where l.module_id = m.id
  );

-- Entregables por módulo
insert into public.deliverables (course_id, title, description, checklist, position)
select c.id, 'Entregable del mes ' || c.month_number, c.deliverable_desc,
  jsonb_build_array(
    'Revisé todo el material del módulo',
    'Completé las actividades prácticas',
    'Subí evidencia de mi avance (capturas, enlaces o documento)',
    'Marqué mi entregable como listo para revisión'
  ),
  1
from public.courses c
where c.category = 'RUTA FORMAL'
  and not exists (
    select 1 from public.deliverables d where d.course_id = c.id
  );

-- Biblioteca de recursos (idempotente: solo inserta si la tabla está vacía)
insert into public.resources (title, description, category, url, icon, position, is_external)
select v.title, v.description, v.category, v.url, v.icon, v.pos, v.is_external
from (values
  ('Guión de ventas', 'Plantilla para contactar clientes por WhatsApp o redes', 'plantillas', '#', '📝', 1, false),
  ('Plantilla de costos', 'Calcula tus costos y define tu precio', 'plantillas', '#', '🧮', 2, false),
  ('Simulador costos/beneficios', 'Proyecta si tu negocio es rentable', 'plantillas', '#', '📈', 3, false),
  ('Guía de formalización SUNAT', 'Pasos para obtener tu RUC', 'formalizacion', 'https://www.sunat.gob.pe', '🏛️', 1, true),
  ('Régimen tributario simplificado', 'Elige el régimen que te conviene', 'formalizacion', 'https://www.sunat.gob.pe', '📑', 2, true),
  ('Verifica tu Chamba', 'Consulta si una empresa está formalizada', 'estado', 'https://verificaturechamba.sunafil.gob.pe', '✅', 1, true),
  ('Certificado Único Laboral', 'Trámite para trabajadores independientes', 'estado', 'https://www.gob.pe/1304', '📜', 2, true),
  ('CIFA - Centro de Formalización', 'Apoyo gratuito para formalizar tu negocio', 'estado', 'https://www.gob.pe/cifa', '🏢', 3, true),
  ('Canva para redes', 'Diseña publicaciones sin ser diseñador', 'marketing', 'https://www.canva.com', '🎨', 1, true),
  ('Meta Business Suite', 'Programa publicaciones en Facebook e Instagram', 'marketing', 'https://business.facebook.com', '📱', 2, true),
  ('Comunidad RUTA FORMAL', 'Grupo de participantes del programa', 'comunidad', '#', '💬', 1, false),
  ('Foro de dudas', 'Pregunta y ayuda a otros participantes', 'comunidad', '#', '🗣️', 2, false)
) as v(title, description, category, url, icon, pos, is_external)
where not exists (select 1 from public.resources limit 1);

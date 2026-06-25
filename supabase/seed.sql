-- =============================================================
-- Generación Z emprende — Datos de ejemplo (catálogo de cursos)
-- Ejecuta DESPUÉS de schema.sql, en el SQL Editor de Supabase.
-- Es idempotente: puedes correrlo varias veces sin duplicar.
-- =============================================================

-- ----------------------------- CURSOS -----------------------------
insert into public.courses (slug, title, summary, description, level, category, duration_minutes, cover_emoji, accent, position)
values
  ('formaliza-tu-emprendimiento',
   'Formaliza tu emprendimiento desde cero',
   'El mapa completo para pasar de la idea informal a un negocio registrado y en regla.',
   'Aprende, sin tecnicismos, qué significa formalizar, por qué te conviene y cuál es el paso a paso real para registrar tu actividad económica.',
   'Inicial', 'Primeros pasos', 95, '🧭', 'ember', 1),

  ('impuestos-sin-miedo',
   'Impuestos sin miedo: lo básico',
   'Entiende qué impuestos te aplican como joven emprendedor y cómo no enredarte.',
   'Una guía clara sobre regímenes, declaraciones y fechas clave para que cumplas sin estrés ni multas.',
   'Intermedio', 'Tributario', 80, '🧮', 'sand', 2),

  ('facturacion-electronica',
   'Facturación electrónica paso a paso',
   'Emite tu primera factura electrónica y cobra como un negocio formal.',
   'Desde habilitarte hasta enviar tu primera factura válida: todo el proceso explicado con ejemplos.',
   'Intermedio', 'Operación', 70, '🧾', 'ink', 3),

  ('seguridad-social-independientes',
   'Seguridad social para independientes',
   'Salud, pensión y riesgos cuando trabajas por tu cuenta.',
   'Protege tu futuro: aprende a cotizar correctamente siendo trabajador independiente o emprendedor.',
   'Inicial', 'Bienestar', 60, '🛡️', 'sand', 4),

  ('finanzas-que-entiendes',
   'Finanzas que sí entiendes',
   'Separa tu plata personal de la del negocio y toma mejores decisiones.',
   'Flujo de caja, precios, ahorro y los números mínimos que todo emprendedor debe mirar cada semana.',
   'Inicial', 'Finanzas', 75, '💸', 'ember', 5),

  ('marca-legal',
   'Tu marca legal: registro y protección',
   'Protege el nombre y la identidad de tu emprendimiento.',
   'Qué es una marca, cómo registrarla y por qué hacerlo temprano puede ahorrarte grandes dolores de cabeza.',
   'Avanzado', 'Legal', 55, '®️', 'ink', 6)
on conflict (slug) do nothing;

-- ---------------------------- MÓDULOS -----------------------------
-- Curso 1
insert into public.modules (course_id, title, position)
select c.id, v.title, v.pos
from public.courses c
cross join lateral (values
  ('Qué significa formalizar', 1),
  ('El paso a paso del registro', 2)
) as v(title, pos)
where c.slug = 'formaliza-tu-emprendimiento'
  and not exists (select 1 from public.modules m where m.course_id = c.id);

-- Curso 2
insert into public.modules (course_id, title, position)
select c.id, v.title, v.pos
from public.courses c
cross join lateral (values
  ('El mundo de los impuestos', 1),
  ('Tus obligaciones y fechas', 2)
) as v(title, pos)
where c.slug = 'impuestos-sin-miedo'
  and not exists (select 1 from public.modules m where m.course_id = c.id);

-- Curso 3
insert into public.modules (course_id, title, position)
select c.id, v.title, v.pos
from public.courses c
cross join lateral (values
  ('Antes de facturar', 1),
  ('Tu primera factura', 2)
) as v(title, pos)
where c.slug = 'facturacion-electronica'
  and not exists (select 1 from public.modules m where m.course_id = c.id);

-- Curso 4
insert into public.modules (course_id, title, position)
select c.id, v.title, v.pos
from public.courses c
cross join lateral (values
  ('Por qué cotizar', 1),
  ('Cómo afiliarte y pagar', 2)
) as v(title, pos)
where c.slug = 'seguridad-social-independientes'
  and not exists (select 1 from public.modules m where m.course_id = c.id);

-- Curso 5
insert into public.modules (course_id, title, position)
select c.id, v.title, v.pos
from public.courses c
cross join lateral (values
  ('Orden financiero básico', 1),
  ('Precios y flujo de caja', 2)
) as v(title, pos)
where c.slug = 'finanzas-que-entiendes'
  and not exists (select 1 from public.modules m where m.course_id = c.id);

-- Curso 6
insert into public.modules (course_id, title, position)
select c.id, v.title, v.pos
from public.courses c
cross join lateral (values
  ('Qué es una marca', 1),
  ('El registro de tu marca', 2)
) as v(title, pos)
where c.slug = 'marca-legal'
  and not exists (select 1 from public.modules m where m.course_id = c.id);

-- ---------------------------- LECCIONES ---------------------------
-- Helper de patrón: se insertan lecciones uniendo por slug de curso + posición de módulo.

-- ----- Curso 1 / Módulo 1 -----
insert into public.lessons (module_id, title, summary, content, duration_minutes, position)
select m.id, v.title, v.summary, v.content, v.dur, v.pos
from public.modules m
join public.courses c on c.id = m.course_id
cross join lateral (values
  ('¿Qué es la informalidad y por qué salir de ella?',
   'La diferencia entre vender y tener un negocio formal.',
   E'Formalizar no es "pagar más impuestos por gusto". Es darle a tu emprendimiento una identidad legal que te permite:\n\n- Emitir facturas y venderle a empresas y al Estado.\n- Acceder a créditos, plataformas de pago y proveedores formales.\n- Construir historial y reputación.\n- Proteger tu patrimonio personal.\n\nLa informalidad parece cómoda al principio, pero pone un techo a tu crecimiento. En esta lección defines en qué punto estás hoy.',
   12, 1),
  ('Mitos que te frenan',
   'Derribamos las excusas más comunes.',
   E'"Es muy caro", "es para empresas grandes", "me van a quitar todo en impuestos". Casi siempre son mitos.\n\nLa mayoría de países tienen regímenes simplificados pensados justamente para quien empieza, con cargas mínimas. Aquí separamos el miedo de la realidad y vemos cuánto cuesta (poco) empezar bien.',
   10, 2)
) as v(title, summary, content, dur, pos)
where c.slug = 'formaliza-tu-emprendimiento' and m.position = 1
  and not exists (select 1 from public.lessons l where l.module_id = m.id);

-- ----- Curso 1 / Módulo 2 -----
insert into public.lessons (module_id, title, summary, content, duration_minutes, position)
select m.id, v.title, v.summary, v.content, v.dur, v.pos
from public.modules m
join public.courses c on c.id = m.course_id
cross join lateral (values
  ('Define tu actividad económica',
   'Elige el código que describe lo que haces.',
   E'Todo negocio se clasifica por su actividad económica (código CIIU o equivalente). Elegir bien este código define tus obligaciones.\n\nEn esta lección aprendes a identificar el código correcto para lo que vendes u ofreces, con ejemplos de creadores de contenido, tiendas online y servicios.',
   13, 1),
  ('Registro paso a paso',
   'El trámite concreto, sin vueltas.',
   E'Llevamos el proceso a una lista accionable:\n\n1. Reúne tu documento de identidad.\n2. Inscríbete en el registro tributario (RUT / RFC según tu país).\n3. Define tu régimen.\n4. Si aplica, registra tu nombre o establecimiento en la cámara de comercio.\n\nAl terminar tendrás tu checklist personalizado.',
   18, 2),
  ('Tu checklist de formalización',
   'Resumen descargable de todo el curso.',
   E'Reunimos todo en un solo lugar: qué tienes listo, qué te falta y en qué orden hacerlo. Guarda este checklist y vuelve a él cada vez que avances un paso.',
   8, 3)
) as v(title, summary, content, dur, pos)
where c.slug = 'formaliza-tu-emprendimiento' and m.position = 2
  and not exists (select 1 from public.lessons l where l.module_id = m.id);

-- ----- Curso 2 / Módulo 1 -----
insert into public.lessons (module_id, title, summary, content, duration_minutes, position)
select m.id, v.title, v.summary, v.content, v.dur, v.pos
from public.modules m
join public.courses c on c.id = m.course_id
cross join lateral (values
  ('Tipos de impuestos que te tocan',
   'Renta, IVA y retenciones explicados simple.',
   E'No todos los impuestos aplican a todos. Aquí ves los principales —renta, IVA y retenciones— y cuáles te corresponden según tu tamaño y actividad. Usamos analogías cotidianas para que por fin tengan sentido.',
   14, 1),
  ('Regímenes: elige el correcto',
   'Simplificado vs. común y cuándo conviene cada uno.',
   E'Tu régimen define cuánto papeleo y cuánto pago tendrás. Comparamos el régimen simplificado (ideal para empezar) con el común, y aprendes a saber cuándo te toca cambiar.',
   13, 2)
) as v(title, summary, content, dur, pos)
where c.slug = 'impuestos-sin-miedo' and m.position = 1
  and not exists (select 1 from public.lessons l where l.module_id = m.id);

-- ----- Curso 2 / Módulo 2 -----
insert into public.lessons (module_id, title, summary, content, duration_minutes, position)
select m.id, v.title, v.summary, v.content, v.dur, v.pos
from public.modules m
join public.courses c on c.id = m.course_id
cross join lateral (values
  ('El calendario tributario',
   'Fechas clave para no pagar multas.',
   E'Las multas casi siempre vienen por olvidar fechas, no por no querer pagar. Te enseñamos a leer el calendario tributario y a montar recordatorios para cada vencimiento.',
   12, 1),
  ('Tu primera declaración',
   'Qué necesitas y cómo prepararla con calma.',
   E'Reúne tus ingresos, gastos y soportes. Te mostramos cómo organizar la información durante el año para que la declaración sea un trámite de minutos y no una pesadilla.',
   15, 2)
) as v(title, summary, content, dur, pos)
where c.slug = 'impuestos-sin-miedo' and m.position = 2
  and not exists (select 1 from public.lessons l where l.module_id = m.id);

-- ----- Curso 3 / Módulo 1 -----
insert into public.lessons (module_id, title, summary, content, duration_minutes, position)
select m.id, v.title, v.summary, v.content, v.dur, v.pos
from public.modules m
join public.courses c on c.id = m.course_id
cross join lateral (values
  ('¿Por qué facturar electrónicamente?',
   'Ventajas reales frente al recibo informal.',
   E'La factura electrónica es la forma estándar de cobrar formal. Te abre las puertas a clientes empresariales, ordena tu contabilidad y es prueba legal de tus ventas.',
   10, 1),
  ('Habilítate como facturador',
   'El registro previo, explicado.',
   E'Antes de emitir necesitas habilitarte ante la autoridad tributaria y elegir un proveedor o sistema. Vemos las opciones gratuitas y de pago, y cuál conviene según tu volumen.',
   14, 2)
) as v(title, summary, content, dur, pos)
where c.slug = 'facturacion-electronica' and m.position = 1
  and not exists (select 1 from public.lessons l where l.module_id = m.id);

-- ----- Curso 3 / Módulo 2 -----
insert into public.lessons (module_id, title, summary, content, duration_minutes, position)
select m.id, v.title, v.summary, v.content, v.dur, v.pos
from public.modules m
join public.courses c on c.id = m.course_id
cross join lateral (values
  ('Anatomía de una factura',
   'Cada campo y para qué sirve.',
   E'Recorremos una factura real campo por campo: datos del emisor, del cliente, conceptos, impuestos y totales. Aprendes a no equivocarte en lo esencial.',
   13, 1),
  ('Emite y envía tu primera factura',
   'Manos a la obra con un ejemplo completo.',
   E'Creamos juntos una factura de principio a fin, la validamos y la enviamos al cliente. Al terminar, sabrás repetir el proceso para cualquier venta.',
   16, 2)
) as v(title, summary, content, dur, pos)
where c.slug = 'facturacion-electronica' and m.position = 2
  and not exists (select 1 from public.lessons l where l.module_id = m.id);

-- ----- Curso 4 / Módulo 1 -----
insert into public.lessons (module_id, title, summary, content, duration_minutes, position)
select m.id, v.title, v.summary, v.content, v.dur, v.pos
from public.modules m
join public.courses c on c.id = m.course_id
cross join lateral (values
  ('Salud, pensión y riesgos',
   'Los tres pilares de tu protección.',
   E'Cuando trabajas por tu cuenta, nadie cotiza por ti: te toca a ti. Entiende qué cubre cada pilar y por qué dejarlo para "después" sale carísimo.',
   12, 1),
  ('El costo de no estar protegido',
   'Historias reales y números.',
   E'Un accidente o una enfermedad sin cobertura puede borrar tus ahorros. Vemos casos concretos para dimensionar el riesgo de trabajar sin seguridad social.',
   10, 2)
) as v(title, summary, content, dur, pos)
where c.slug = 'seguridad-social-independientes' and m.position = 1
  and not exists (select 1 from public.lessons l where l.module_id = m.id);

-- ----- Curso 4 / Módulo 2 -----
insert into public.lessons (module_id, title, summary, content, duration_minutes, position)
select m.id, v.title, v.summary, v.content, v.dur, v.pos
from public.modules m
join public.courses c on c.id = m.course_id
cross join lateral (values
  ('Cómo calcular tu aporte',
   'Sobre qué base se cotiza siendo independiente.',
   E'Tu aporte se calcula sobre un porcentaje de tus ingresos. Te mostramos la fórmula general y un ejemplo para que estimes cuánto te corresponde pagar.',
   13, 1),
  ('Afíliate y paga cada mes',
   'El trámite mensual sin enredos.',
   E'Vemos cómo afiliarte y cómo hacer el pago mensual (PILA o equivalente), además de trucos para no atrasarte nunca.',
   12, 2)
) as v(title, summary, content, dur, pos)
where c.slug = 'seguridad-social-independientes' and m.position = 2
  and not exists (select 1 from public.lessons l where l.module_id = m.id);

-- ----- Curso 5 / Módulo 1 -----
insert into public.lessons (module_id, title, summary, content, duration_minutes, position)
select m.id, v.title, v.summary, v.content, v.dur, v.pos
from public.modules m
join public.courses c on c.id = m.course_id
cross join lateral (values
  ('Separa tu plata de la del negocio',
   'El primer hábito que lo cambia todo.',
   E'Mezclar tu dinero personal con el del negocio es el error #1. Aprendes a abrir un "bolsillo" separado y a pagarte un sueldo, aunque empieces pequeño.',
   12, 1),
  ('Los 4 números que debes mirar',
   'Ingresos, gastos, margen y caja.',
   E'No necesitas ser contador. Con cuatro números bajo control tomas mejores decisiones cada semana. Te damos una plantilla mental simple.',
   13, 2)
) as v(title, summary, content, dur, pos)
where c.slug = 'finanzas-que-entiendes' and m.position = 1
  and not exists (select 1 from public.lessons l where l.module_id = m.id);

-- ----- Curso 5 / Módulo 2 -----
insert into public.lessons (module_id, title, summary, content, duration_minutes, position)
select m.id, v.title, v.summary, v.content, v.dur, v.pos
from public.modules m
join public.courses c on c.id = m.course_id
cross join lateral (values
  ('Cómo poner precio sin perder',
   'Costos, margen y valor percibido.',
   E'Poner precio "a ojo" te puede dejar trabajando gratis. Aprendes a calcular tus costos reales y a sumar un margen sano sin asustar al cliente.',
   15, 1),
  ('Flujo de caja para sobrevivir',
   'Por qué un negocio rentable puede quedarse sin efectivo.',
   E'Ganar no es lo mismo que tener efectivo disponible. Te enseñamos a proyectar tu caja para no quedar en cero justo cuando más vendes.',
   15, 2)
) as v(title, summary, content, dur, pos)
where c.slug = 'finanzas-que-entiendes' and m.position = 2
  and not exists (select 1 from public.lessons l where l.module_id = m.id);

-- ----- Curso 6 / Módulo 1 -----
insert into public.lessons (module_id, title, summary, content, duration_minutes, position)
select m.id, v.title, v.summary, v.content, v.dur, v.pos
from public.modules m
join public.courses c on c.id = m.course_id
cross join lateral (values
  ('Marca, nombre y logo: no son lo mismo',
   'Conceptos clave antes de registrar.',
   E'Tu marca es el activo que te diferencia. Aclaramos la diferencia entre nombre comercial, marca registrada y dominio, para que sepas qué proteger.',
   11, 1),
  ('Verifica que esté disponible',
   'Cómo buscar antes de enamorarte de un nombre.',
   E'Antes de invertir en un nombre, revisa que no esté tomado. Vemos cómo hacer una búsqueda de antecedentes marcarios y de dominios.',
   12, 2)
) as v(title, summary, content, dur, pos)
where c.slug = 'marca-legal' and m.position = 1
  and not exists (select 1 from public.lessons l where l.module_id = m.id);

-- ----- Curso 6 / Módulo 2 -----
insert into public.lessons (module_id, title, summary, content, duration_minutes, position)
select m.id, v.title, v.summary, v.content, v.dur, v.pos
from public.modules m
join public.courses c on c.id = m.course_id
cross join lateral (values
  ('El proceso de registro',
   'Clases, trámite y tiempos.',
   E'El registro se hace por clases (categorías de productos/servicios). Explicamos el trámite, los costos aproximados y cuánto tarda en otorgarse.',
   16, 1),
  ('Protege y haz crecer tu marca',
   'Qué hacer después del registro.',
   E'Registrar es el inicio. Aprendes a usar correctamente el símbolo ®, a vigilar posibles copias y a mantener tu marca vigente con el tiempo.',
   9, 2)
) as v(title, summary, content, dur, pos)
where c.slug = 'marca-legal' and m.position = 2
  and not exists (select 1 from public.lessons l where l.module_id = m.id);

-- Ajusta la duración total de cada curso a la suma de sus lecciones.
update public.courses c
set duration_minutes = sub.total
from (
  select cc.id, coalesce(sum(l.duration_minutes), 0) as total
  from public.courses cc
  join public.modules m on m.course_id = cc.id
  join public.lessons l on l.module_id = m.id
  group by cc.id
) as sub
where c.id = sub.id;

<script setup lang="ts">
import { onMounted } from "vue";
import { RouterLink } from "vue-router";
import {
  ArrowRight,
  Briefcase,
  CheckCircle2,
  Rocket,
  Store,
  Target,
  TrendingUp,
  Users,
} from "lucide-vue-next";
import { useCoursesStore } from "@/stores/courses";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";

const store = useCoursesStore();

const benefits = [
  { icon: Rocket, title: "Aprende vendiendo", desc: "Metodología práctica: Design Thinking, Lean Startup y Scrum." },
  { icon: Store, title: "Formalízate paso a paso", desc: "RUC, régimen tributario y herramientas del Estado integradas." },
  { icon: TrendingUp, title: "Crece con acompañamiento", desc: "6 meses de módulos con hitos claros y entregables medibles." },
  { icon: Target, title: "Capital semilla", desc: "Los 4 mejores emprendimientos reciben S/ 5,000 al finalizar." },
];

const months = [
  { n: 1, title: "Bootcamp de ventas", hito: "Primeras ventas y redes" },
  { n: 2, title: "Costos y precios", hito: "Flujo de caja definido" },
  { n: 3, title: "Marketing con IA", hito: "Campaña digital activa" },
  { n: 4, title: "Imagen y catálogo", hito: "Plan de negocio completo" },
  { n: 5, title: "Formalización", hito: "RUC activo" },
  { n: 6, title: "Cierre y feria", hito: "Pitch final y vitrina" },
];

const testimonials = [
  { name: "Carlos, 27 años", text: "En 3 meses pasé de vender por WhatsApp a tener mi RUC y facturar.", route: "Autoempleo" },
  { name: "María, 28 años", text: "El programa me ayudó a ordenar mis finanzas y crecer en redes.", route: "Autoempleo" },
  { name: "Luis, 26 años", text: "Con la ruta de empleo formal conseguí mi Certificado Único Laboral.", route: "Empleo formal" },
];

onMounted(() => {
  if (!store.courses.length) store.fetchCatalog();
});
</script>

<template>
  <div>
    <!-- HERO -->
    <section class="relative overflow-hidden border-b border-border bg-background">
      <div class="absolute inset-0 bg-gradient-to-br from-primary/5 via-transparent to-cta/5" />
      <div class="container relative py-20 md:py-28">
        <div class="max-w-3xl animate-fade-up">
          <Badge class="mb-6 bg-primary text-primary-foreground">
            Programa de 6 meses · Lima Metropolitana
          </Badge>
          <h1 class="font-display text-4xl font-bold leading-tight tracking-tight text-primary sm:text-5xl md:text-6xl">
            RUTA FORMAL
          </h1>
          <p class="mt-2 font-display text-2xl font-semibold text-cta md:text-3xl">
            Crece, Formalízate, Emprende
          </p>
          <p class="mt-6 max-w-xl text-lg leading-relaxed text-muted-foreground">
            Capacitación y formalización para jóvenes independientes de 25 a 29 años.
            Aprende vendiendo, formaliza tu negocio y participa por capital semilla.
          </p>
          <div class="mt-9 flex flex-wrap items-center gap-3">
            <Button size="lg" class="bg-cta text-cta-foreground hover:bg-cta/90" as-child>
              <RouterLink to="/inscripcion">
                Quiero formalizarme <ArrowRight />
              </RouterLink>
            </Button>
            <Button size="lg" variant="outline" as-child>
              <RouterLink to="/cursos">Ver los 6 módulos</RouterLink>
            </Button>
          </div>

          <dl class="mt-14 grid max-w-lg grid-cols-3 gap-6">
            <div>
              <dt class="font-display text-3xl font-bold text-primary">6</dt>
              <dd class="text-sm text-muted-foreground">meses de formación</dd>
            </div>
            <div>
              <dt class="font-display text-3xl font-bold text-success">2</dt>
              <dd class="text-sm text-muted-foreground">rutas disponibles</dd>
            </div>
            <div>
              <dt class="font-display text-3xl font-bold text-cta">S/5k</dt>
              <dd class="text-sm text-muted-foreground">capital semilla</dd>
            </div>
          </dl>
        </div>
      </div>
    </section>

    <!-- QUÉ ES -->
    <section class="container py-20">
      <div class="mx-auto max-w-3xl text-center">
        <h2 class="font-display text-3xl font-bold tracking-tight text-primary">
          ¿Qué es RUTA FORMAL?
        </h2>
        <p class="mt-4 text-lg leading-relaxed text-muted-foreground">
          Un programa público de capacitación para reducir la informalidad del empleo en jóvenes
          trabajadores independientes. Combina ventas reales, marketing digital, gestión de negocio
          y formalización progresiva con herramientas del Estado.
        </p>
      </div>
    </section>

    <!-- BENEFICIOS -->
    <section class="bg-secondary/50 py-20">
      <div class="container">
        <h2 class="font-display text-3xl font-bold tracking-tight text-primary">Beneficios</h2>
        <div class="mt-10 grid gap-5 sm:grid-cols-2 lg:grid-cols-4">
          <div
            v-for="b in benefits"
            :key="b.title"
            class="rounded-xl border border-border bg-card p-6 shadow-sm"
          >
            <div class="flex h-11 w-11 items-center justify-center rounded-lg bg-primary/10">
              <component :is="b.icon" class="h-5 w-5 text-primary" />
            </div>
            <h3 class="mt-4 font-display font-semibold">{{ b.title }}</h3>
            <p class="mt-2 text-sm leading-relaxed text-muted-foreground">{{ b.desc }}</p>
          </div>
        </div>
      </div>
    </section>

    <!-- DOS RUTAS -->
    <section class="container py-20">
      <h2 class="font-display text-3xl font-bold tracking-tight text-primary">Para quién es</h2>
      <p class="mt-3 max-w-xl text-muted-foreground">
        Elige la ruta que mejor se adapte a tu situación. Ambas incluyen formalización transversal.
      </p>
      <div class="mt-10 grid gap-6 md:grid-cols-2">
        <div class="rounded-2xl border-2 border-primary/20 bg-card p-8">
          <Briefcase class="h-8 w-8 text-primary" />
          <h3 class="mt-4 font-display text-xl font-bold">Ruta A · Autoempleo formal</h3>
          <p class="mt-3 text-muted-foreground">
            Para quienes tienen o quieren iniciar su propio negocio: ventas, redes, RUC y crecimiento.
          </p>
          <ul class="mt-4 space-y-2 text-sm">
            <li class="flex items-center gap-2"><CheckCircle2 class="h-4 w-4 text-success" /> Emprendimiento propio</li>
            <li class="flex items-center gap-2"><CheckCircle2 class="h-4 w-4 text-success" /> Catálogo y vitrina digital</li>
            <li class="flex items-center gap-2"><CheckCircle2 class="h-4 w-4 text-success" /> RUC y facturación</li>
          </ul>
        </div>
        <div class="rounded-2xl border-2 border-cta/30 bg-card p-8">
          <Users class="h-8 w-8 text-cta" />
          <h3 class="mt-4 font-display text-xl font-bold">Ruta B · Empleo formal</h3>
          <p class="mt-3 text-muted-foreground">
            Para quienes buscan insertarse en el mercado laboral formal con herramientas y certificación.
          </p>
          <ul class="mt-4 space-y-2 text-sm">
            <li class="flex items-center gap-2"><CheckCircle2 class="h-4 w-4 text-success" /> Certificado Único Laboral</li>
            <li class="flex items-center gap-2"><CheckCircle2 class="h-4 w-4 text-success" /> Verifica tu Chamba</li>
            <li class="flex items-center gap-2"><CheckCircle2 class="h-4 w-4 text-success" /> Habilidades para empleadores</li>
          </ul>
        </div>
      </div>
    </section>

    <!-- 6 MESES -->
    <section class="bg-primary py-20 text-primary-foreground">
      <div class="container">
        <h2 class="font-display text-3xl font-bold tracking-tight">Cómo funciona · 6 meses</h2>
        <p class="mt-3 max-w-lg text-primary-foreground/80">
          Cada mes tiene un módulo, un hito y un entregable concreto.
        </p>
        <div class="mt-10 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          <div
            v-for="m in months"
            :key="m.n"
            class="rounded-xl border border-primary-foreground/20 bg-primary-foreground/5 p-5"
          >
            <span class="font-display text-sm font-bold text-cta">Mes {{ m.n }}</span>
            <h3 class="mt-2 font-display font-semibold">{{ m.title }}</h3>
            <p class="mt-1 text-sm text-primary-foreground/70">Hito: {{ m.hito }}</p>
          </div>
        </div>
        <Button size="lg" class="mt-10 bg-cta text-cta-foreground hover:bg-cta/90" as-child>
          <RouterLink to="/inscripcion">Inscribirme ahora <ArrowRight /></RouterLink>
        </Button>
      </div>
    </section>

    <!-- TESTIMONIOS -->
    <section class="container py-20">
      <h2 class="font-display text-3xl font-bold tracking-tight text-primary">Testimonios</h2>
      <div class="mt-10 grid gap-5 md:grid-cols-3">
        <blockquote
          v-for="t in testimonials"
          :key="t.name"
          class="rounded-xl border border-border bg-card p-6"
        >
          <p class="text-sm leading-relaxed text-muted-foreground">"{{ t.text }}"</p>
          <footer class="mt-4">
            <p class="font-medium">{{ t.name }}</p>
            <p class="text-xs text-muted-foreground">{{ t.route }}</p>
          </footer>
        </blockquote>
      </div>
    </section>
  </div>
</template>

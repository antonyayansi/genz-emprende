<script setup lang="ts">
import { computed, onMounted } from "vue";
import { RouterLink } from "vue-router";
import {
  ArrowRight,
  FileText,
  ShieldCheck,
  Sparkles,
  TrendingUp,
  Wallet,
  Receipt,
} from "lucide-vue-next";
import { useCoursesStore } from "@/stores/courses";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import CourseCard from "@/components/CourseCard.vue";
import { Skeleton } from "@/components/ui/skeleton";

const store = useCoursesStore();
const featured = computed(() => store.courses.slice(0, 3));

const pillars = [
  {
    icon: FileText,
    title: "Regístrate bien",
    desc: "Pasa de la informalidad a un negocio en regla, sin trámites confusos.",
  },
  {
    icon: Receipt,
    title: "Factura y cumple",
    desc: "Impuestos y facturación electrónica explicados como te los explicaría un amigo.",
  },
  {
    icon: ShieldCheck,
    title: "Protégete",
    desc: "Seguridad social y salud cuando trabajas por tu cuenta.",
  },
  {
    icon: Wallet,
    title: "Ordena tu plata",
    desc: "Separa tus finanzas y toma decisiones con números claros.",
  },
];

const steps = [
  { n: "01", title: "Crea tu cuenta", desc: "Entra con Google en segundos. Sin formularios eternos." },
  { n: "02", title: "Elige tu ruta", desc: "Inscríbete en los cursos que necesitas hoy." },
  { n: "03", title: "Avanza a tu ritmo", desc: "Marca lecciones, mide tu progreso y formaliza de verdad." },
];

onMounted(() => {
  if (!store.courses.length) store.fetchCatalog();
});
</script>

<template>
  <div>
    <!-- HERO -->
    <section class="relative overflow-hidden border-b border-border">
      <div class="dot-grid absolute inset-0 opacity-70" aria-hidden="true" />
      <div
        class="pointer-events-none absolute -right-24 -top-24 h-72 w-72 rounded-full bg-primary/20 blur-3xl"
        aria-hidden="true"
      />
      <div class="container relative py-20 md:py-28">
        <div class="max-w-3xl animate-fade-up">
          <Badge variant="ink" class="mb-6">
            <Sparkles class="h-3 w-3" /> Formalización del trabajo para la Gen&nbsp;Z
          </Badge>
          <h1 class="font-display text-4xl font-bold leading-[1.05] tracking-tight sm:text-5xl md:text-6xl">
            Convierte tu rebusque en un
            <span class="ink-underline">negocio formal</span>
            que sí crece.
          </h1>
          <p class="mt-6 max-w-xl text-lg leading-relaxed text-muted-foreground">
            Cursos cortos y prácticos para registrarte, facturar, pagar impuestos sin miedo
            y proteger tu trabajo. Hecho para quienes empiezan de cero.
          </p>
          <div class="mt-9 flex flex-wrap items-center gap-3">
            <Button size="lg" as-child>
              <RouterLink to="/cursos">
                Ver los cursos <ArrowRight />
              </RouterLink>
            </Button>
            <Button size="lg" variant="outline" as-child>
              <RouterLink to="/login">Empezar gratis</RouterLink>
            </Button>
          </div>

          <dl class="mt-14 grid max-w-md grid-cols-3 gap-6">
            <div>
              <dt class="font-display text-3xl font-bold">6</dt>
              <dd class="text-sm text-muted-foreground">cursos prácticos</dd>
            </div>
            <div>
              <dt class="font-display text-3xl font-bold">100%</dt>
              <dd class="text-sm text-muted-foreground">a tu ritmo</dd>
            </div>
            <div>
              <dt class="font-display text-3xl font-bold">0</dt>
              <dd class="text-sm text-muted-foreground">tecnicismos raros</dd>
            </div>
          </dl>
        </div>
      </div>
    </section>

    <!-- PILARES -->
    <section class="container py-20">
      <div class="flex flex-col gap-3 md:flex-row md:items-end md:justify-between">
        <div class="max-w-xl">
          <h2 class="font-display text-3xl font-bold tracking-tight">
            Todo lo que nadie te explicó
          </h2>
          <p class="mt-3 text-muted-foreground">
            Cuatro frentes para dejar la informalidad atrás, paso a paso.
          </p>
        </div>
        <TrendingUp class="hidden h-10 w-10 text-primary md:block" />
      </div>

      <div class="mt-10 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <div
          v-for="p in pillars"
          :key="p.title"
          class="rounded-xl border border-border bg-card p-6 transition-colors hover:border-foreground/20"
        >
          <div class="flex h-11 w-11 items-center justify-center rounded-lg bg-secondary">
            <component :is="p.icon" class="h-5 w-5 text-foreground" />
          </div>
          <h3 class="mt-4 font-display text-base font-semibold">{{ p.title }}</h3>
          <p class="mt-2 text-sm leading-relaxed text-muted-foreground">{{ p.desc }}</p>
        </div>
      </div>
    </section>

    <!-- CURSOS DESTACADOS -->
    <section class="container py-4">
      <div class="flex items-end justify-between gap-4">
        <h2 class="font-display text-3xl font-bold tracking-tight">Empieza por aquí</h2>
        <RouterLink
          to="/cursos"
          class="inline-flex items-center gap-1.5 text-sm font-medium text-primary hover:underline"
        >
          Ver todos <ArrowRight class="h-4 w-4" />
        </RouterLink>
      </div>

      <div class="mt-8 grid gap-5 md:grid-cols-3">
        <template v-if="store.loadingCatalog && !featured.length">
          <Skeleton v-for="i in 3" :key="i" class="h-64 rounded-xl" />
        </template>
        <CourseCard v-for="course in featured" v-else :key="course.id" :course="course" />
      </div>
    </section>

    <!-- CÓMO FUNCIONA -->
    <section class="container py-20">
      <div class="rounded-2xl border border-border bg-foreground px-6 py-14 text-background md:px-14">
        <h2 class="font-display text-3xl font-bold tracking-tight">Cómo funciona</h2>
        <p class="mt-3 max-w-lg text-background/70">
          Tres pasos entre tú y un trabajo formal. Sin vueltas.
        </p>
        <div class="mt-10 grid gap-8 md:grid-cols-3">
          <div v-for="s in steps" :key="s.n" class="border-t border-background/20 pt-5">
            <span class="font-display text-sm font-semibold text-primary">{{ s.n }}</span>
            <h3 class="mt-2 font-display text-xl font-semibold">{{ s.title }}</h3>
            <p class="mt-2 text-sm leading-relaxed text-background/70">{{ s.desc }}</p>
          </div>
        </div>
        <Button size="lg" variant="secondary" class="mt-10" as-child>
          <RouterLink to="/login">Crear mi cuenta <ArrowRight /></RouterLink>
        </Button>
      </div>
    </section>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from "vue";
import { Search } from "lucide-vue-next";
import { useCoursesStore } from "@/stores/courses";
import CourseCard from "@/components/CourseCard.vue";
import { Skeleton } from "@/components/ui/skeleton";
import { cn } from "@/lib/utils";

const store = useCoursesStore();
const query = ref("");
const activeLevel = ref<string>("Todos");

const levels = ["Todos", "Inicial", "Intermedio", "Avanzado"];

const filtered = computed(() => {
  return store.courses.filter((c) => {
    const matchesLevel = activeLevel.value === "Todos" || c.level === activeLevel.value;
    const q = query.value.trim().toLowerCase();
    const matchesQuery =
      !q ||
      c.title.toLowerCase().includes(q) ||
      c.summary.toLowerCase().includes(q) ||
      c.category.toLowerCase().includes(q);
    return matchesLevel && matchesQuery;
  });
});

onMounted(() => {
  if (!store.courses.length) store.fetchCatalog();
});
</script>

<template>
  <div class="container py-14">
    <header class="max-w-2xl">
      <p class="text-sm font-medium uppercase tracking-[0.2em] text-primary">Catálogo</p>
      <h1 class="mt-2 font-display text-4xl font-bold tracking-tight">Cursos para formalizarte</h1>
      <p class="mt-3 text-muted-foreground">
        Elige por dónde empezar. Cada curso es directo al grano y puedes seguirlo a tu ritmo.
      </p>
    </header>

    <!-- Controles -->
    <div class="mt-9 flex flex-col gap-4 md:flex-row md:items-center md:justify-between">
      <div class="relative w-full max-w-sm">
        <Search class="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
        <input
          v-model="query"
          type="search"
          placeholder="Buscar curso…"
          class="h-11 w-full rounded-lg border border-input bg-card pl-10 pr-4 text-sm outline-none transition focus:border-foreground/30 focus:ring-2 focus:ring-ring/30"
        />
      </div>

      <div class="flex flex-wrap gap-2">
        <button
          v-for="level in levels"
          :key="level"
          :class="cn(
            'rounded-full border px-4 py-1.5 text-sm font-medium transition-colors',
            activeLevel === level
              ? 'border-foreground bg-foreground text-background'
              : 'border-border text-muted-foreground hover:text-foreground',
          )"
          @click="activeLevel = level"
        >
          {{ level }}
        </button>
      </div>
    </div>

    <!-- Grid -->
    <div class="mt-10 grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
      <template v-if="store.loadingCatalog && !store.courses.length">
        <Skeleton v-for="i in 6" :key="i" class="h-64 rounded-xl" />
      </template>
      <CourseCard v-for="course in filtered" v-else :key="course.id" :course="course" />
    </div>

    <p
      v-if="!store.loadingCatalog && !filtered.length"
      class="mt-16 text-center text-muted-foreground"
    >
      No encontramos cursos con esos filtros. Prueba con otra búsqueda.
    </p>
  </div>
</template>

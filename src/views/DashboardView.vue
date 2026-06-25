<script setup lang="ts">
import { computed, onMounted, ref } from "vue";
import { RouterLink } from "vue-router";
import { ArrowRight, Compass, GraduationCap, Target } from "lucide-vue-next";
import { useAuthStore } from "@/stores/auth";
import { useCoursesStore } from "@/stores/courses";
import CourseCard from "@/components/CourseCard.vue";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";

const auth = useAuthStore();
const store = useCoursesStore();
const loading = ref(true);

const myCourses = computed(() => store.enrolledCourses);
const completedCount = computed(() => store.completedLessonIds.size);

onMounted(async () => {
  await Promise.all([
    store.courses.length ? Promise.resolve() : store.fetchCatalog(),
    store.fetchUserData(),
  ]);
  loading.value = false;
});
</script>

<template>
  <div class="container py-14">
    <header class="flex flex-col gap-2">
      <p class="text-sm font-medium uppercase tracking-[0.2em] text-primary">Tu panel</p>
      <h1 class="font-display text-4xl font-bold tracking-tight">
        Hola, {{ auth.displayName.split(" ")[0] }}
      </h1>
      <p class="text-muted-foreground">Retoma donde lo dejaste y sigue formalizándote.</p>
    </header>

    <!-- Métricas -->
    <div class="mt-8 grid gap-4 sm:grid-cols-3">
      <div class="rounded-xl border border-border bg-card p-5">
        <GraduationCap class="h-5 w-5 text-primary" />
        <p class="mt-3 font-display text-3xl font-bold">{{ myCourses.length }}</p>
        <p class="text-sm text-muted-foreground">Cursos inscritos</p>
      </div>
      <div class="rounded-xl border border-border bg-card p-5">
        <Target class="h-5 w-5 text-primary" />
        <p class="mt-3 font-display text-3xl font-bold">{{ completedCount }}</p>
        <p class="text-sm text-muted-foreground">Lecciones completadas</p>
      </div>
      <div class="rounded-xl border border-border bg-card p-5">
        <Compass class="h-5 w-5 text-primary" />
        <p class="mt-3 font-display text-3xl font-bold">{{ store.courses.length }}</p>
        <p class="text-sm text-muted-foreground">Cursos disponibles</p>
      </div>
    </div>

    <!-- Mis cursos -->
    <section class="mt-12">
      <div class="flex items-end justify-between">
        <h2 class="font-display text-2xl font-bold tracking-tight">Mis cursos</h2>
        <RouterLink
          to="/cursos"
          class="inline-flex items-center gap-1.5 text-sm font-medium text-primary hover:underline"
        >
          Explorar más <ArrowRight class="h-4 w-4" />
        </RouterLink>
      </div>

      <div v-if="loading" class="mt-6 grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
        <Skeleton v-for="i in 3" :key="i" class="h-64 rounded-xl" />
      </div>

      <div
        v-else-if="myCourses.length"
        class="mt-6 grid gap-5 sm:grid-cols-2 lg:grid-cols-3"
      >
        <CourseCard v-for="course in myCourses" :key="course.id" :course="course" />
      </div>

      <div
        v-else
        class="mt-6 rounded-2xl border border-dashed border-border bg-secondary/30 px-6 py-16 text-center"
      >
        <Compass class="mx-auto h-10 w-10 text-muted-foreground" />
        <h3 class="mt-4 font-display text-xl font-semibold">Aún no te inscribes a nada</h3>
        <p class="mx-auto mt-2 max-w-sm text-sm text-muted-foreground">
          Elige tu primer curso y empieza a darle forma legal a tu emprendimiento.
        </p>
        <Button class="mt-6" as-child>
          <RouterLink to="/cursos">Explorar cursos <ArrowRight /></RouterLink>
        </Button>
      </div>
    </section>
  </div>
</template>

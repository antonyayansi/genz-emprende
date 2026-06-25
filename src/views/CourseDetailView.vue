<script setup lang="ts">
import { computed, onMounted, ref, watch } from "vue";
import { RouterLink, useRoute, useRouter } from "vue-router";
import {
  ArrowLeft,
  BookOpen,
  CheckCircle2,
  Circle,
  Clock,
  Lock,
  PlayCircle,
} from "lucide-vue-next";
import { toast } from "vue-sonner";
import { useCoursesStore } from "@/stores/courses";
import { useAuthStore } from "@/stores/auth";
import type { CourseDetail } from "@/types/database";
import { formatDuration } from "@/lib/utils";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { Progress } from "@/components/ui/progress";
import { Skeleton } from "@/components/ui/skeleton";

const route = useRoute();
const router = useRouter();
const store = useCoursesStore();
const auth = useAuthStore();

const course = ref<CourseDetail | null>(null);
const loading = ref(true);
const enrolling = ref(false);

const enrolled = computed(() => (course.value ? store.isEnrolled(course.value.id) : false));
const progress = computed(() =>
  course.value ? store.courseProgress(course.value) : { done: 0, total: 0, pct: 0 },
);
const totalLessons = computed(
  () => course.value?.modules.reduce((s, m) => s + m.lessons.length, 0) ?? 0,
);
const firstLessonId = computed(
  () => course.value?.modules.find((m) => m.lessons.length)?.lessons[0]?.id,
);

async function load(slug: string) {
  loading.value = true;
  course.value = await store.fetchCourseBySlug(slug);
  loading.value = false;
}

async function handleEnroll() {
  if (!course.value) return;
  if (!auth.isAuthenticated) {
    router.push({ name: "login", query: { next: route.fullPath } });
    return;
  }
  enrolling.value = true;
  try {
    await store.enroll(course.value.id);
    toast.success("¡Inscrito!", { description: "Ya puedes empezar las lecciones." });
  } catch (e) {
    toast.error("No se pudo inscribir", { description: (e as Error).message });
  } finally {
    enrolling.value = false;
  }
}

function goToLesson(lessonId: string) {
  if (!course.value) return;
  if (!enrolled.value) {
    toast.info("Inscríbete para abrir las lecciones");
    return;
  }
  router.push(`/cursos/${course.value.slug}/leccion/${lessonId}`);
}

onMounted(() => load(route.params.slug as string));
watch(
  () => route.params.slug,
  (slug) => slug && load(slug as string),
);
</script>

<template>
  <div class="container py-10">
    <RouterLink
      to="/cursos"
      class="inline-flex items-center gap-1.5 text-sm text-muted-foreground hover:text-foreground"
    >
      <ArrowLeft class="h-4 w-4" /> Volver a cursos
    </RouterLink>

    <template v-if="loading">
      <Skeleton class="mt-6 h-10 w-2/3" />
      <Skeleton class="mt-4 h-24 w-full max-w-2xl" />
      <Skeleton class="mt-8 h-64 w-full" />
    </template>

    <template v-else-if="!course">
      <div class="py-24 text-center">
        <h1 class="font-display text-2xl font-bold">Curso no encontrado</h1>
        <p class="mt-2 text-muted-foreground">Puede que el enlace haya cambiado.</p>
        <Button class="mt-6" as-child><RouterLink to="/cursos">Ver catálogo</RouterLink></Button>
      </div>
    </template>

    <template v-else>
      <div class="mt-6 grid gap-10 lg:grid-cols-[1fr_340px]">
        <!-- Contenido -->
        <div>
          <div class="flex items-center gap-2">
            <Badge variant="secondary">{{ course.level }}</Badge>
            <Badge variant="outline">{{ course.category }}</Badge>
          </div>
          <h1 class="mt-4 font-display text-3xl font-bold tracking-tight md:text-4xl">
            {{ course.title }}
          </h1>
          <p class="mt-4 max-w-2xl text-lg leading-relaxed text-muted-foreground">
            {{ course.description || course.summary }}
          </p>

          <div class="mt-6 flex flex-wrap items-center gap-5 text-sm text-muted-foreground">
            <span class="inline-flex items-center gap-1.5">
              <Clock class="h-4 w-4" /> {{ formatDuration(course.duration_minutes) }}
            </span>
            <span class="inline-flex items-center gap-1.5">
              <BookOpen class="h-4 w-4" /> {{ totalLessons }} lecciones
            </span>
            <span class="inline-flex items-center gap-1.5">
              {{ course.modules.length }} módulos
            </span>
          </div>

          <!-- Temario -->
          <div class="mt-10">
            <h2 class="font-display text-xl font-bold tracking-tight">Lo que vas a aprender</h2>
            <div class="mt-5 space-y-6">
              <div v-for="(mod, mi) in course.modules" :key="mod.id">
                <div class="flex items-baseline gap-3">
                  <span class="font-display text-sm font-semibold text-primary">
                    Módulo {{ mi + 1 }}
                  </span>
                  <h3 class="font-display text-base font-semibold">{{ mod.title }}</h3>
                </div>
                <ul class="mt-3 divide-y divide-border overflow-hidden rounded-xl border border-border">
                  <li v-for="lesson in mod.lessons" :key="lesson.id">
                    <button
                      class="flex w-full items-center gap-3 px-4 py-3.5 text-left transition-colors hover:bg-secondary/50"
                      @click="goToLesson(lesson.id)"
                    >
                      <CheckCircle2
                        v-if="store.isLessonCompleted(lesson.id)"
                        class="h-5 w-5 shrink-0 text-primary"
                      />
                      <PlayCircle
                        v-else-if="enrolled"
                        class="h-5 w-5 shrink-0 text-muted-foreground"
                      />
                      <Lock v-else class="h-5 w-5 shrink-0 text-muted-foreground/60" />
                      <span class="flex-1">
                        <span class="block text-sm font-medium">{{ lesson.title }}</span>
                        <span v-if="lesson.summary" class="mt-0.5 block text-xs text-muted-foreground">
                          {{ lesson.summary }}
                        </span>
                      </span>
                      <span class="shrink-0 text-xs text-muted-foreground">
                        {{ formatDuration(lesson.duration_minutes) }}
                      </span>
                    </button>
                  </li>
                </ul>
              </div>
            </div>
          </div>
        </div>

        <!-- Panel lateral -->
        <aside class="lg:sticky lg:top-24 lg:self-start">
          <div class="rounded-2xl border border-border bg-card p-6">
            <div
              class="flex h-16 w-16 items-center justify-center rounded-xl bg-secondary text-3xl"
            >
              {{ course.cover_emoji }}
            </div>

            <template v-if="enrolled">
              <div class="mt-6">
                <div class="flex items-center justify-between text-sm">
                  <span class="font-medium">Tu progreso</span>
                  <span class="text-muted-foreground">{{ progress.pct }}%</span>
                </div>
                <Progress :value="progress.pct" class="mt-2" />
                <p class="mt-2 text-xs text-muted-foreground">
                  {{ progress.done }} de {{ progress.total }} lecciones completadas
                </p>
              </div>
              <Button
                v-if="firstLessonId"
                class="mt-6 w-full"
                @click="goToLesson(firstLessonId)"
              >
                {{ progress.done ? "Continuar curso" : "Empezar curso" }}
              </Button>
            </template>

            <template v-else>
              <p class="mt-6 text-sm leading-relaxed text-muted-foreground">
                Inscríbete gratis y desbloquea todas las lecciones de este curso.
              </p>
              <Button class="mt-5 w-full" :disabled="enrolling" @click="handleEnroll">
                {{ enrolling ? "Inscribiendo…" : "Inscribirme gratis" }}
              </Button>
              <p v-if="!auth.isAuthenticated" class="mt-3 text-center text-xs text-muted-foreground">
                Necesitas una cuenta. Es rápido con Google.
              </p>
            </template>

            <ul class="mt-6 space-y-2.5 border-t border-border pt-5 text-sm text-muted-foreground">
              <li class="flex items-center gap-2"><Circle class="h-1.5 w-1.5 fill-current" /> Acceso de por vida</li>
              <li class="flex items-center gap-2"><Circle class="h-1.5 w-1.5 fill-current" /> Avanza a tu ritmo</li>
              <li class="flex items-center gap-2"><Circle class="h-1.5 w-1.5 fill-current" /> Contenido práctico</li>
            </ul>
          </div>
        </aside>
      </div>
    </template>
  </div>
</template>

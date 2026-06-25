<script setup lang="ts">
import { computed, onMounted, ref, watch } from "vue";
import { RouterLink, useRoute, useRouter } from "vue-router";
import {
  ArrowLeft,
  ArrowRight,
  Check,
  CheckCircle2,
  ChevronLeft,
  PlayCircle,
} from "lucide-vue-next";
import { toast } from "vue-sonner";
import { useCoursesStore } from "@/stores/courses";
import type { CourseDetail, Lesson } from "@/types/database";
import { formatDuration } from "@/lib/utils";
import Logo from "@/components/brand/Logo.vue";
import { Button } from "@/components/ui/button";
import { Progress } from "@/components/ui/progress";

const route = useRoute();
const router = useRouter();
const store = useCoursesStore();

const course = ref<CourseDetail | null>(null);
const loading = ref(true);
const saving = ref(false);

const flatLessons = computed<Lesson[]>(
  () => course.value?.modules.flatMap((m) => m.lessons) ?? [],
);
const lessonId = computed(() => route.params.lessonId as string);
const current = computed(() => flatLessons.value.find((l) => l.id === lessonId.value) ?? null);
const currentIndex = computed(() => flatLessons.value.findIndex((l) => l.id === lessonId.value));
const prev = computed(() => flatLessons.value[currentIndex.value - 1] ?? null);
const next = computed(() => flatLessons.value[currentIndex.value + 1] ?? null);
const isDone = computed(() => (current.value ? store.isLessonCompleted(current.value.id) : false));
const progress = computed(() =>
  course.value ? store.courseProgress(course.value) : { done: 0, total: 0, pct: 0 },
);

/** Renderiza el texto plano del seed (párrafos, listas con - y listas 1.) */
const blocks = computed(() => {
  const text = current.value?.content ?? "";
  return text.split(/\n{2,}/).map((raw) => {
    const lines = raw.split("\n").filter(Boolean);
    if (lines.every((l) => /^\s*[-•]\s+/.test(l))) {
      return { type: "ul" as const, items: lines.map((l) => l.replace(/^\s*[-•]\s+/, "")) };
    }
    if (lines.every((l) => /^\s*\d+\.\s+/.test(l))) {
      return { type: "ol" as const, items: lines.map((l) => l.replace(/^\s*\d+\.\s+/, "")) };
    }
    return { type: "p" as const, text: raw.replace(/\n/g, " ") };
  });
});

async function load(slug: string) {
  loading.value = true;
  course.value = await store.fetchCourseBySlug(slug);
  loading.value = false;
  if (course.value && !store.isEnrolled(course.value.id)) {
    toast.info("Inscríbete para ver las lecciones");
    router.replace(`/cursos/${slug}`);
  }
}

async function toggleDone() {
  if (!current.value) return;
  const willComplete = !isDone.value;
  saving.value = true;
  try {
    await store.setLessonCompleted(current.value.id, willComplete);
    if (willComplete) toast.success("Lección completada");
  } catch (e) {
    toast.error("No se pudo guardar", { description: (e as Error).message });
  } finally {
    saving.value = false;
  }
}

async function completeAndNext() {
  if (current.value && !isDone.value) {
    try {
      await store.setLessonCompleted(current.value.id, true);
    } catch {
      /* noop */
    }
  }
  if (next.value && course.value) {
    router.push(`/cursos/${course.value.slug}/leccion/${next.value.id}`);
  } else {
    toast.success("¡Terminaste el curso! 🎉");
    if (course.value) router.push(`/cursos/${course.value.slug}`);
  }
}

onMounted(() => load(route.params.slug as string));
watch(
  () => route.params.lessonId,
  () => window.scrollTo({ top: 0, behavior: "smooth" }),
);
</script>

<template>
  <div class="grid min-h-screen lg:grid-cols-[300px_1fr]">
    <!-- Sidebar -->
    <aside class="hidden border-r border-border bg-secondary/30 lg:flex lg:flex-col">
      <div class="border-b border-border p-5">
        <RouterLink to="/"><Logo /></RouterLink>
      </div>
      <div v-if="course" class="border-b border-border p-5">
        <RouterLink
          :to="`/cursos/${course.slug}`"
          class="inline-flex items-center gap-1.5 text-xs text-muted-foreground hover:text-foreground"
        >
          <ChevronLeft class="h-3.5 w-3.5" /> {{ course.title }}
        </RouterLink>
        <Progress :value="progress.pct" class="mt-3" />
        <p class="mt-2 text-xs text-muted-foreground">
          {{ progress.done }}/{{ progress.total }} completadas
        </p>
      </div>
      <nav class="flex-1 overflow-y-auto p-3">
        <template v-for="(mod, mi) in course?.modules ?? []" :key="mod.id">
          <p class="px-2 pb-1 pt-3 text-xs font-semibold uppercase tracking-wide text-muted-foreground">
            {{ mi + 1 }}. {{ mod.title }}
          </p>
          <RouterLink
            v-for="lesson in mod.lessons"
            :key="lesson.id"
            :to="`/cursos/${course?.slug}/leccion/${lesson.id}`"
            class="flex items-center gap-2.5 rounded-md px-2 py-2 text-sm transition-colors hover:bg-secondary"
            :class="lesson.id === lessonId ? 'bg-secondary font-medium text-foreground' : 'text-muted-foreground'"
          >
            <CheckCircle2
              v-if="store.isLessonCompleted(lesson.id)"
              class="h-4 w-4 shrink-0 text-primary"
            />
            <PlayCircle v-else class="h-4 w-4 shrink-0 opacity-60" />
            <span class="line-clamp-2">{{ lesson.title }}</span>
          </RouterLink>
        </template>
      </nav>
    </aside>

    <!-- Contenido -->
    <div class="bg-background">
      <div class="border-b border-border lg:hidden">
        <div class="container flex items-center justify-between py-3">
          <RouterLink
            v-if="course"
            :to="`/cursos/${course.slug}`"
            class="inline-flex items-center gap-1.5 text-sm text-muted-foreground"
          >
            <ArrowLeft class="h-4 w-4" /> {{ course.title }}
          </RouterLink>
        </div>
      </div>

      <article v-if="current" class="mx-auto w-full max-w-2xl px-6 py-12">
        <p class="text-sm font-medium text-primary">
          Lección {{ currentIndex + 1 }} de {{ flatLessons.length }}
        </p>
        <h1 class="mt-2 font-display text-3xl font-bold tracking-tight">{{ current.title }}</h1>
        <p class="mt-3 text-sm text-muted-foreground">
          {{ formatDuration(current.duration_minutes) }} de lectura
        </p>

        <div v-if="current.video_url" class="mt-8 aspect-video overflow-hidden rounded-xl border border-border">
          <iframe :src="current.video_url" class="h-full w-full" allowfullscreen />
        </div>

        <div class="mt-8 space-y-5 text-[15px] leading-relaxed text-foreground/90">
          <template v-for="(block, i) in blocks" :key="i">
            <p v-if="block.type === 'p'">{{ block.text }}</p>
            <ul v-else-if="block.type === 'ul'" class="space-y-2 pl-1">
              <li v-for="(item, j) in block.items" :key="j" class="flex gap-2.5">
                <span class="mt-2 h-1.5 w-1.5 shrink-0 rounded-full bg-primary" />
                <span>{{ item }}</span>
              </li>
            </ul>
            <ol v-else class="space-y-2">
              <li v-for="(item, j) in block.items" :key="j" class="flex gap-3">
                <span class="font-display text-sm font-semibold text-primary">{{ j + 1 }}</span>
                <span>{{ item }}</span>
              </li>
            </ol>
          </template>
        </div>

        <!-- Acciones -->
        <div class="mt-12 flex flex-col gap-4 border-t border-border pt-8">
          <Button
            :variant="isDone ? 'outline' : 'default'"
            class="w-full sm:w-auto"
            :disabled="saving"
            @click="toggleDone"
          >
            <Check class="h-4 w-4" />
            {{ isDone ? "Marcada como completada" : "Marcar como completada" }}
          </Button>

          <div class="flex items-center justify-between gap-3">
            <Button
              v-if="prev && course"
              variant="ghost"
              size="sm"
              as-child
            >
              <RouterLink :to="`/cursos/${course.slug}/leccion/${prev.id}`">
                <ArrowLeft class="h-4 w-4" /> Anterior
              </RouterLink>
            </Button>
            <span v-else />

            <Button size="sm" @click="completeAndNext">
              {{ next ? "Siguiente lección" : "Finalizar curso" }}
              <ArrowRight class="h-4 w-4" />
            </Button>
          </div>
        </div>
      </article>
    </div>
  </div>
</template>

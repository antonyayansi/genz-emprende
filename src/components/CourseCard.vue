<script setup lang="ts">
import { computed } from "vue";
import { RouterLink } from "vue-router";
import { ArrowUpRight, BookOpen, Clock } from "lucide-vue-next";
import type { CourseWithMeta } from "@/types/database";
import { formatDuration } from "@/lib/utils";
import { Badge } from "@/components/ui/badge";

const props = defineProps<{ course: CourseWithMeta }>();

const accentClass = computed(() => {
  switch (props.course.accent) {
    case "ink":
      return "bg-foreground text-background";
    case "sand":
      return "bg-accent text-accent-foreground";
    default:
      return "bg-primary/10 text-primary";
  }
});
</script>

<template>
  <RouterLink
    :to="`/cursos/${course.slug}`"
    class="card-hover group flex flex-col rounded-xl border border-border bg-card p-5"
  >
    <div class="flex items-start justify-between">
      <div
        class="flex h-12 w-12 items-center justify-center rounded-lg text-2xl"
        :class="accentClass"
      >
        {{ course.cover_emoji }}
      </div>
      <ArrowUpRight
        class="h-5 w-5 text-muted-foreground transition-all group-hover:-translate-y-0.5 group-hover:translate-x-0.5 group-hover:text-foreground"
      />
    </div>

    <div class="mt-4 flex items-center gap-2">
      <Badge variant="secondary">{{ course.level }}</Badge>
      <Badge variant="outline">{{ course.category }}</Badge>
    </div>

    <h3 class="mt-3 font-display text-lg font-semibold leading-snug tracking-tight">
      {{ course.title }}
    </h3>
    <p class="mt-2 flex-1 text-sm leading-relaxed text-muted-foreground">
      {{ course.summary }}
    </p>

    <div class="mt-5 flex items-center gap-4 text-xs text-muted-foreground">
      <span class="inline-flex items-center gap-1.5">
        <Clock class="h-3.5 w-3.5" /> {{ formatDuration(course.duration_minutes) }}
      </span>
      <span class="inline-flex items-center gap-1.5">
        <BookOpen class="h-3.5 w-3.5" /> {{ course.lessonCount ?? 0 }} lecciones
      </span>
    </div>
  </RouterLink>
</template>

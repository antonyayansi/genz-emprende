<script setup lang="ts">
import { computed } from "vue";
import { cn } from "@/lib/utils";

const props = withDefaults(defineProps<{ value?: number; class?: string }>(), {
  value: 0,
});

const clamped = computed(() => Math.min(100, Math.max(0, props.value)));
</script>

<template>
  <div
    :class="cn('relative h-2 w-full overflow-hidden rounded-full bg-secondary', props.class)"
    role="progressbar"
    :aria-valuenow="clamped"
    aria-valuemin="0"
    aria-valuemax="100"
  >
    <div
      class="h-full rounded-full bg-primary transition-[width] duration-500 ease-out"
      :style="{ width: `${clamped}%` }"
    />
  </div>
</template>

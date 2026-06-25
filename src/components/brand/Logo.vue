<script setup lang="ts">
withDefaults(defineProps<{ compact?: boolean }>(), { compact: false });
</script>

<template>
  <span class="inline-flex items-center gap-2.5 font-display">
    <span
      class="flex h-8 w-8 items-center justify-center rounded-lg bg-foreground text-background"
      aria-hidden="true"
    >
      <svg viewBox="0 0 32 32" class="h-4 w-4" fill="none">
        <path d="M20.5 8.5 11 17.8h4.6l-3.2 6.2 9.3-9.6h-4.5l3.3-5.9z" fill="hsl(var(--primary))" />
      </svg>
    </span>
    <span v-if="!compact" class="text-[15px] font-semibold leading-none tracking-tight">
      Generación&nbsp;Z
      <span class="block text-[11px] font-medium uppercase tracking-[0.22em] text-muted-foreground">
        emprende
      </span>
    </span>
  </span>
</template>

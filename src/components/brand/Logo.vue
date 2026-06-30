<script setup lang="ts">
withDefaults(defineProps<{ compact?: boolean }>(), { compact: false });
</script>

<template>
  <span class="inline-flex items-center gap-2.5 font-display">
    <span
      class="flex h-9 w-9 items-center justify-center rounded-lg bg-primary text-primary-foreground"
      aria-hidden="true"
    >
      <svg viewBox="0 0 32 32" class="h-5 w-5" fill="none">
        <path
          d="M6 22V10l10-4 10 4v12l-10 4-10-4zm10-1.2 7.5-3V12.8L16 15.8 8.5 12.8v4.9L16 20.8z"
          fill="currentColor"
        />
      </svg>
    </span>
    <span v-if="!compact" class="text-[15px] font-bold leading-none tracking-tight text-primary">
      RUTA&nbsp;FORMAL
      <span class="block text-[10px] font-semibold uppercase tracking-[0.2em] text-muted-foreground">
        Crece · Formalízate · Emprende
      </span>
    </span>
  </span>
</template>

<script setup lang="ts">
import { RouterLink } from "vue-router";
import { Button } from "@/components/ui/button";
</script>

<template>
  <div class="container flex min-h-[60vh] flex-col items-center justify-center text-center">
    <p class="font-display text-7xl font-bold text-primary">404</p>
    <h1 class="mt-4 font-display text-2xl font-bold tracking-tight">Esta página no existe</h1>
    <p class="mt-2 max-w-sm text-muted-foreground">
      Puede que el enlace esté roto o que la página se haya movido.
    </p>
    <div class="mt-8 flex gap-3">
      <Button as-child><RouterLink to="/">Ir al inicio</RouterLink></Button>
      <Button variant="outline" as-child><RouterLink to="/cursos">Ver cursos</RouterLink></Button>
    </div>
  </div>
</template>

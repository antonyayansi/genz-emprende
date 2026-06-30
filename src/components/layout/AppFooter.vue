<script setup lang="ts">
import { RouterLink } from "vue-router";
import Logo from "@/components/brand/Logo.vue";

const year = new Date().getFullYear();
</script>

<template>
  <footer class="mt-24 border-t border-border bg-secondary/40">
    <div class="container grid gap-10 py-14 md:grid-cols-[1.4fr_1fr_1fr]">
      <div class="max-w-xs">
        <Logo />
        <p class="mt-4 text-sm leading-relaxed text-muted-foreground">
          Programa de capacitación y formalización para jóvenes independientes
          de 25 a 29 años en Lima Metropolitana.
        </p>
      </div>

      <div>
        <h4 class="text-xs font-semibold uppercase tracking-wider text-muted-foreground">
          Plataforma
        </h4>
        <ul class="mt-4 space-y-2.5 text-sm">
          <li><RouterLink to="/cursos" class="text-muted-foreground hover:text-foreground">Módulos</RouterLink></li>
          <li><RouterLink to="/recursos" class="text-muted-foreground hover:text-foreground">Recursos</RouterLink></li>
          <li><RouterLink to="/inscripcion" class="text-muted-foreground hover:text-foreground">Inscribirme</RouterLink></li>
          <li><RouterLink to="/dashboard" class="text-muted-foreground hover:text-foreground">Mi panel</RouterLink></li>
        </ul>
      </div>

      <div>
        <h4 class="text-xs font-semibold uppercase tracking-wider text-muted-foreground">
          Aliados y contacto
        </h4>
        <ul class="mt-4 space-y-2.5 text-sm text-muted-foreground">
          <li>SUNAT · CIFA · SUNAFIL</li>
          <li>Lima Metropolitana</li>
          <li>rutaformal@gob.pe</li>
        </ul>
      </div>
    </div>
    <div class="border-t border-border">
      <div class="container flex flex-col items-center justify-between gap-2 py-6 text-xs text-muted-foreground md:flex-row">
        <p>© {{ year }} RUTA FORMAL · Crece, Formalízate, Emprende</p>
        <p>Vue 3 · Supabase · DeepSeek</p>
      </div>
    </div>
  </footer>
</template>

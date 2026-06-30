<script setup lang="ts">
import { ref } from "vue";
import { RouterLink, useRoute } from "vue-router";
import { Check } from "lucide-vue-next";
import { toast } from "vue-sonner";
import { useAuthStore } from "@/stores/auth";
import Logo from "@/components/brand/Logo.vue";
import GoogleIcon from "@/components/brand/GoogleIcon.vue";
import { Button } from "@/components/ui/button";

const auth = useAuthStore();
const route = useRoute();
const submitting = ref(false);

const benefits = [
  "Acceso a los 6 módulos del programa",
  "Guarda tu progreso y entregables",
  "Biblioteca de recursos y herramientas del Estado",
];

async function login() {
  submitting.value = true;
  try {
    const next = (route.query.next as string) || "/dashboard";
    await auth.signInWithGoogle(next);
  } catch (e) {
    toast.error("No se pudo iniciar sesión", { description: (e as Error).message });
    submitting.value = false;
  }
}
</script>

<template>
  <div class="grid min-h-[calc(100vh-4rem)] lg:grid-cols-2">
    <!-- Lado del formulario -->
    <div class="flex items-center justify-center px-6 py-16">
      <div class="w-full max-w-sm">
        <h1 class="font-display text-3xl font-bold tracking-tight text-primary">Entra a RUTA FORMAL</h1>
        <p class="mt-2 text-muted-foreground">
          Inicia sesión para acceder a tus módulos y tu progreso.
        </p>

        <Button
          size="lg"
          variant="outline"
          class="mt-8 w-full"
          :disabled="submitting || auth.loading"
          @click="login"
        >
          <GoogleIcon class="h-5 w-5" />
          {{ submitting ? "Conectando…" : "Continuar con Google" }}
        </Button>

        <p class="mt-6 text-center text-xs text-muted-foreground">
          Al continuar aceptas usar la plataforma de forma responsable.
        </p>

        <p class="mt-10 text-center text-sm text-muted-foreground">
          ¿Solo mirando?
          <RouterLink to="/inscripcion" class="font-medium text-primary hover:underline">
            Inscribirme al programa
          </RouterLink>
        </p>
      </div>
    </div>

    <!-- Lado visual -->
    <div class="relative hidden overflow-hidden bg-foreground text-background lg:flex lg:flex-col lg:justify-between">
      <div class="dot-grid absolute inset-0 opacity-10" aria-hidden="true" />
      <div class="relative p-12">
        <Logo compact />
      </div>
      <div class="relative px-12 pb-16">
        <p class="font-display text-3xl font-bold leading-tight">
          Crece, formalízate y
          <span class="text-cta">emprende.</span>
        </p>
        <ul class="mt-8 space-y-3">
          <li
            v-for="b in benefits"
            :key="b"
            class="flex items-center gap-3 text-background/80"
          >
            <span class="flex h-5 w-5 items-center justify-center rounded-full bg-primary/20">
              <Check class="h-3 w-3 text-primary" />
            </span>
            {{ b }}
          </li>
        </ul>
      </div>
    </div>
  </div>
</template>

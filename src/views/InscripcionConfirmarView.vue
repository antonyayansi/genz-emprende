<script setup lang="ts">
import { onMounted } from "vue";
import { useRouter } from "vue-router";
import { toast } from "vue-sonner";
import { useAuthStore } from "@/stores/auth";
import { useOnboardingStore } from "@/stores/onboarding";
import type { OnboardingData } from "@/types/database";
import { Skeleton } from "@/components/ui/skeleton";

const auth = useAuthStore();
const onboarding = useOnboardingStore();
const router = useRouter();

onMounted(async () => {
  if (!auth.isAuthenticated) {
    router.replace({ name: "login", query: { next: "/inscripcion/confirmar" } });
    return;
  }

  const raw = sessionStorage.getItem("ruta-formal-pending");
  if (!raw) {
    if (auth.profile?.onboarding_completed) {
      router.replace("/dashboard");
      return;
    }
    router.replace("/inscripcion");
    return;
  }

  try {
    const data = JSON.parse(raw) as OnboardingData;
    await auth.completeOnboarding(data);
    await onboarding.enrollInProgram();
    sessionStorage.removeItem("ruta-formal-pending");
    onboarding.clearSaved();
    toast.success("¡Bienvenido a RUTA FORMAL!");
    router.replace("/dashboard");
  } catch (e) {
    toast.error("Error al completar inscripción", { description: (e as Error).message });
    router.replace("/inscripcion");
  }
});
</script>

<template>
  <div class="container flex min-h-[50vh] flex-col items-center justify-center py-20">
    <Skeleton class="h-12 w-12 rounded-full" />
    <p class="mt-4 text-muted-foreground">Confirmando tu inscripción...</p>
  </div>
</template>

<script setup lang="ts">
import { onMounted } from "vue";
import { useRoute, useRouter } from "vue-router";
import { toast } from "vue-sonner";
import { supabase } from "@/lib/supabase";
import { useAuthStore } from "@/stores/auth";
import Logo from "@/components/brand/Logo.vue";

const route = useRoute();
const router = useRouter();
const auth = useAuthStore();

onMounted(async () => {
  // detectSessionInUrl ya procesa el token; esperamos a tener sesión.
  const { data, error } = await supabase.auth.getSession();
  const next = (route.query.next as string) || "/dashboard";

  if (error || !data.session) {
    toast.error("No pudimos completar el inicio de sesión");
    router.replace("/login");
    return;
  }

  await auth.initialize();
  toast.success(`¡Hola, ${auth.displayName.split(" ")[0]}!`);
  router.replace(next);
});
</script>

<template>
  <div class="flex min-h-screen flex-col items-center justify-center gap-6 px-6 text-center">
    <Logo />
    <div class="flex items-center gap-3 text-muted-foreground">
      <span class="h-5 w-5 animate-spin rounded-full border-2 border-border border-t-primary" />
      Iniciando tu sesión…
    </div>
  </div>
</template>

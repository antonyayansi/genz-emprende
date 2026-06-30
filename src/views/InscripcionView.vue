<script setup lang="ts">
import { ref } from "vue";
import { useRouter } from "vue-router";
import { toast } from "vue-sonner";
import { CheckCircle2 } from "lucide-vue-next";
import Chatbot from "@/components/Chatbot.vue";
import { useAuthStore } from "@/stores/auth";
import { useOnboardingStore } from "@/stores/onboarding";
import type { OnboardingData, UserRoute } from "@/types/database";
import { EDUCATION_LEVELS, INCOME_RANGES, LIMA_DISTRICTS } from "@/types/database";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";

const router = useRouter();
const auth = useAuthStore();
const onboarding = useOnboardingStore();

const chatbotDone = ref(false);
const submitting = ref(false);

const form = ref({
  full_name: "",
  dni: "",
  phone: "",
  age: 27,
  district: "",
  occupation: "",
  income_range: INCOME_RANGES[0],
  education_level: EDUCATION_LEVELS[0],
  route: "autoempleo" as UserRoute,
});

function onChatbotComplete(answers: Record<string, string>) {
  chatbotDone.value = true;
  onboarding.saveAnswers(answers);
  if (answers.ruta === "empleo" || answers.ruta === "autoempleo") {
    form.value.route = answers.ruta;
  }
}

async function handleSubmit() {
  if (!form.value.full_name || !form.value.dni || !form.value.phone || !form.value.district) {
    toast.error("Completa los campos obligatorios");
    return;
  }

  if (!auth.isAuthenticated) {
    sessionStorage.setItem("ruta-formal-pending", JSON.stringify({
      ...form.value,
      chatbot_answers: onboarding.chatbotAnswers,
    }));
    toast.info("Ahora entra con Google para confirmar tu inscripción");
    router.push({ name: "login", query: { next: "/inscripcion/confirmar" } });
    return;
  }

  submitting.value = true;
  try {
    const data: OnboardingData = {
      ...form.value,
      chatbot_answers: onboarding.chatbotAnswers,
    };
    await auth.completeOnboarding(data);
    await onboarding.enrollInProgram();
    onboarding.clearSaved();
    toast.success("¡Inscripción confirmada!");
    router.push("/dashboard");
  } catch (e) {
    toast.error("Error al inscribirte", { description: (e as Error).message });
  } finally {
    submitting.value = false;
  }
}
</script>

<template>
  <div class="container py-12 md:py-16">
    <div class="mx-auto max-w-2xl text-center">
      <Badge variant="secondary" class="mb-4">Inscripción al programa</Badge>
      <h1 class="font-display text-3xl font-bold tracking-tight md:text-4xl">
        Únete a RUTA FORMAL
      </h1>
      <p class="mt-3 text-muted-foreground">
        4 preguntas rápidas + un formulario breve. En menos de 5 minutos estás dentro.
      </p>
    </div>

    <div class="mx-auto mt-10 grid max-w-5xl gap-8 lg:grid-cols-2">
      <Chatbot @complete="onChatbotComplete" />

      <div
        class="rounded-2xl border border-border bg-card p-6 shadow-sm"
        :class="{ 'opacity-50 pointer-events-none': !chatbotDone }"
      >
        <h2 class="font-display text-lg font-semibold">Tus datos</h2>
        <p class="mt-1 text-sm text-muted-foreground">
          Información para tu perfil y reportes del programa.
        </p>

        <form class="mt-6 space-y-4" @submit.prevent="handleSubmit">
          <div>
            <label class="text-sm font-medium">Nombre completo *</label>
            <input
              v-model="form.full_name"
              type="text"
              required
              class="mt-1.5 w-full rounded-lg border border-input bg-background px-3 py-2.5 text-sm outline-none ring-ring focus:ring-2"
              placeholder="Ej. Juan Pérez García"
            />
          </div>

          <div class="grid gap-4 sm:grid-cols-2">
            <div>
              <label class="text-sm font-medium">DNI *</label>
              <input
                v-model="form.dni"
                type="text"
                required
                maxlength="8"
                class="mt-1.5 w-full rounded-lg border border-input bg-background px-3 py-2.5 text-sm outline-none ring-ring focus:ring-2"
                placeholder="12345678"
              />
            </div>
            <div>
              <label class="text-sm font-medium">Celular *</label>
              <input
                v-model="form.phone"
                type="tel"
                required
                class="mt-1.5 w-full rounded-lg border border-input bg-background px-3 py-2.5 text-sm outline-none ring-ring focus:ring-2"
                placeholder="9XX XXX XXX"
              />
            </div>
          </div>

          <div class="grid gap-4 sm:grid-cols-2">
            <div>
              <label class="text-sm font-medium">Edad</label>
              <input
                v-model.number="form.age"
                type="number"
                min="25"
                max="29"
                class="mt-1.5 w-full rounded-lg border border-input bg-background px-3 py-2.5 text-sm outline-none ring-ring focus:ring-2"
              />
            </div>
            <div>
              <label class="text-sm font-medium">Distrito *</label>
              <select
                v-model="form.district"
                required
                class="mt-1.5 w-full rounded-lg border border-input bg-background px-3 py-2.5 text-sm outline-none ring-ring focus:ring-2"
              >
                <option value="" disabled>Elige tu distrito</option>
                <option v-for="d in LIMA_DISTRICTS" :key="d" :value="d">{{ d }}</option>
              </select>
            </div>
          </div>

          <div>
            <label class="text-sm font-medium">¿A qué te dedicas?</label>
            <input
              v-model="form.occupation"
              type="text"
              class="mt-1.5 w-full rounded-lg border border-input bg-background px-3 py-2.5 text-sm outline-none ring-ring focus:ring-2"
              placeholder="Ej. venta de ropa por redes"
            />
          </div>

          <div class="grid gap-4 sm:grid-cols-2">
            <div>
              <label class="text-sm font-medium">Ingresos mensuales</label>
              <select
                v-model="form.income_range"
                class="mt-1.5 w-full rounded-lg border border-input bg-background px-3 py-2.5 text-sm outline-none ring-ring focus:ring-2"
              >
                <option v-for="r in INCOME_RANGES" :key="r" :value="r">{{ r }}</option>
              </select>
            </div>
            <div>
              <label class="text-sm font-medium">Nivel educativo</label>
              <select
                v-model="form.education_level"
                class="mt-1.5 w-full rounded-lg border border-input bg-background px-3 py-2.5 text-sm outline-none ring-ring focus:ring-2"
              >
                <option v-for="e in EDUCATION_LEVELS" :key="e" :value="e">{{ e }}</option>
              </select>
            </div>
          </div>

          <div>
            <label class="text-sm font-medium">Tu ruta</label>
            <div class="mt-2 grid gap-2 sm:grid-cols-2">
              <label
                class="flex cursor-pointer items-center gap-2 rounded-lg border border-border p-3 text-sm transition-colors has-[:checked]:border-primary has-[:checked]:bg-primary/5"
              >
                <input v-model="form.route" type="radio" value="autoempleo" class="accent-primary" />
                Autoempleo formal
              </label>
              <label
                class="flex cursor-pointer items-center gap-2 rounded-lg border border-border p-3 text-sm transition-colors has-[:checked]:border-primary has-[:checked]:bg-primary/5"
              >
                <input v-model="form.route" type="radio" value="empleo" class="accent-primary" />
                Empleo formal
              </label>
            </div>
          </div>

          <Button
            type="submit"
            size="lg"
            class="w-full bg-cta text-cta-foreground hover:bg-cta/90"
            :disabled="!chatbotDone || submitting"
          >
            <CheckCircle2 v-if="!submitting" />
            {{ auth.isAuthenticated ? "Confirmar inscripción" : "Continuar con Google" }}
          </Button>
        </form>
      </div>
    </div>
  </div>
</template>

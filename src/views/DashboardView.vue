<script setup lang="ts">
import { computed, onMounted, ref } from "vue";
import { RouterLink } from "vue-router";
import {
  ArrowRight,
  BookOpen,
  CheckCircle2,
  Clock,
  Lock,
  Target,
  Upload,
} from "lucide-vue-next";
import { toast } from "vue-sonner";
import { useAuthStore } from "@/stores/auth";
import { useCoursesStore } from "@/stores/courses";
import { useOnboardingStore } from "@/stores/onboarding";
import type { Deliverable, DeliverableSubmission } from "@/types/database";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { Progress } from "@/components/ui/progress";
import { Skeleton } from "@/components/ui/skeleton";

const auth = useAuthStore();
const store = useCoursesStore();
const onboarding = useOnboardingStore();
const loading = ref(true);
const deliverables = ref<Deliverable[]>([]);
const submissions = ref<DeliverableSubmission[]>([]);
const submitNotes = ref<Record<string, string>>({});

const modules = computed(() => store.programModules);
const routeLabel = computed(() =>
  auth.profile?.route === "empleo" ? "Empleo formal" : "Autoempleo formal",
);

const currentModule = computed(() => {
  for (const m of modules.value) {
    const ids = m.lessonIds ?? [];
    const done = ids.filter((id) => store.completedLessonIds.has(id)).length;
    if (ids.length && done < ids.length) return m;
  }
  return modules.value[modules.value.length - 1] ?? null;
});

const pendingDeliverables = computed(() => {
  const submitted = new Set(submissions.value.map((s) => s.deliverable_id));
  return deliverables.value.filter((d) => !submitted.has(d.id));
});

onMounted(async () => {
  await Promise.all([
    store.courses.length ? Promise.resolve() : store.fetchCatalog(),
    store.fetchUserData(),
    onboarding.fetchDeliverables().then((d) => { deliverables.value = d; }),
    onboarding.fetchMySubmissions().then((s) => { submissions.value = s; }),
  ]);
  loading.value = false;
});

function moduleProgress(mod: (typeof modules.value)[0]) {
  const ids = mod.lessonIds ?? [];
  if (!ids.length) return 0;
  const done = ids.filter((id) => store.completedLessonIds.has(id)).length;
  return Math.round((done / ids.length) * 100);
}

function submissionFor(deliverableId: string) {
  return submissions.value.find((s) => s.deliverable_id === deliverableId);
}

async function submitDeliverable(deliverable: Deliverable) {
  const notes = submitNotes.value[deliverable.id]?.trim();
  if (!notes) {
    toast.error("Escribe una nota o enlace con tu evidencia");
    return;
  }
  try {
    await onboarding.submitDeliverable(deliverable.id, notes);
    submissions.value = await onboarding.fetchMySubmissions();
    toast.success("Entregable enviado para revisión");
  } catch (e) {
    toast.error("No se pudo enviar", { description: (e as Error).message });
  }
}
</script>

<template>
  <div class="container py-14">
    <header class="flex flex-col gap-2">
      <Badge variant="secondary">Tu panel · {{ routeLabel }}</Badge>
      <h1 class="font-display text-4xl font-bold tracking-tight text-primary">
        Hola, {{ auth.displayName.split(" ")[0] }}
      </h1>
      <p class="text-muted-foreground">
        Bienvenido a RUTA FORMAL. Sigue tu progreso de 6 meses.
      </p>
    </header>

    <!-- Módulo actual -->
    <section v-if="currentModule" class="mt-8 rounded-2xl border border-border bg-card p-6 shadow-sm">
      <div class="flex flex-wrap items-start justify-between gap-4">
        <div>
          <p class="text-sm font-medium text-cta">Módulo actual</p>
          <h2 class="mt-1 font-display text-xl font-bold">{{ currentModule.title }}</h2>
          <p v-if="currentModule.milestone" class="mt-1 text-sm text-muted-foreground">
            Hito: {{ currentModule.milestone }}
          </p>
        </div>
        <Button as-child>
          <RouterLink :to="`/cursos/${currentModule.slug}`">
            Continuar <ArrowRight />
          </RouterLink>
        </Button>
      </div>
      <Progress :model-value="moduleProgress(currentModule)" class="mt-4 h-2" />
      <p class="mt-2 text-xs text-muted-foreground">{{ moduleProgress(currentModule) }}% completado</p>
    </section>

    <!-- 6 módulos -->
    <section class="mt-12">
      <h2 class="font-display text-2xl font-bold text-primary">Tus 6 módulos</h2>
      <div v-if="loading" class="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        <Skeleton v-for="i in 6" :key="i" class="h-36 rounded-xl" />
      </div>
      <div v-else class="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        <div
          v-for="mod in modules"
          :key="mod.id"
          class="relative rounded-xl border border-border bg-card p-5 transition-shadow hover:shadow-md"
          :class="{ 'opacity-60': !store.isModuleUnlocked(mod.id) }"
        >
          <div class="flex items-start justify-between gap-2">
            <span class="text-2xl">{{ mod.cover_emoji }}</span>
            <Lock v-if="!store.isModuleUnlocked(mod.id)" class="h-4 w-4 text-muted-foreground" />
            <CheckCircle2
              v-else-if="moduleProgress(mod) === 100"
              class="h-4 w-4 text-success"
            />
          </div>
          <p class="mt-2 text-xs font-medium text-muted-foreground">Mes {{ mod.month_number }}</p>
          <h3 class="mt-1 font-display text-sm font-semibold leading-snug">{{ mod.title }}</h3>
          <Progress :model-value="moduleProgress(mod)" class="mt-3 h-1.5" />
          <Button
            v-if="store.isModuleUnlocked(mod.id)"
            variant="link"
            class="mt-2 h-auto p-0 text-sm"
            as-child
          >
            <RouterLink :to="`/cursos/${mod.slug}`">Abrir módulo</RouterLink>
          </Button>
          <p v-else class="mt-2 text-xs text-muted-foreground">Completa el mes anterior</p>
        </div>
      </div>
    </section>

    <!-- Entregables -->
    <section class="mt-12">
      <div class="flex items-center gap-2">
        <Target class="h-5 w-5 text-cta" />
        <h2 class="font-display text-2xl font-bold text-primary">Entregables</h2>
      </div>
      <div class="mt-6 space-y-4">
        <div
          v-for="del in deliverables"
          :key="del.id"
          class="rounded-xl border border-border bg-card p-5"
        >
          <div class="flex flex-wrap items-start justify-between gap-3">
            <div>
              <h3 class="font-medium">{{ del.title }}</h3>
              <p class="mt-1 text-sm text-muted-foreground">{{ del.description }}</p>
            </div>
            <Badge
              v-if="submissionFor(del.id)"
              :variant="submissionFor(del.id)?.status === 'aprobado' ? 'default' : 'secondary'"
            >
              {{ submissionFor(del.id)?.status }}
            </Badge>
          </div>

          <div v-if="!submissionFor(del.id)" class="mt-4">
            <input
              v-model="submitNotes[del.id]"
              type="text"
              placeholder="Pega un enlace o describe tu evidencia..."
              class="w-full rounded-lg border border-input bg-background px-3 py-2 text-sm outline-none ring-ring focus:ring-2"
            />
            <Button size="sm" class="mt-2" @click="submitDeliverable(del)">
              <Upload class="h-4 w-4" /> Enviar entregable
            </Button>
          </div>
          <p v-else-if="submissionFor(del.id)?.feedback" class="mt-3 text-sm text-muted-foreground">
            Feedback: {{ submissionFor(del.id)?.feedback }}
          </p>
        </div>
      </div>
    </section>

    <!-- Accesos rápidos -->
    <section class="mt-12 grid gap-4 sm:grid-cols-2">
      <RouterLink
        to="/recursos"
        class="flex items-center gap-4 rounded-xl border border-border bg-card p-5 transition-colors hover:border-primary/30"
      >
        <BookOpen class="h-8 w-8 text-primary" />
        <div>
          <h3 class="font-display font-semibold">Biblioteca de recursos</h3>
          <p class="text-sm text-muted-foreground">Plantillas, SUNAT, Verifica tu Chamba...</p>
        </div>
      </RouterLink>
      <div class="flex items-center gap-4 rounded-xl border border-border bg-card p-5">
        <Clock class="h-8 w-8 text-cta" />
        <div>
          <h3 class="font-display font-semibold">Próximo hito</h3>
          <p class="text-sm text-muted-foreground">
            {{ currentModule?.milestone ?? "Completa el Mes 1" }}
          </p>
        </div>
      </div>
    </section>
  </div>
</template>

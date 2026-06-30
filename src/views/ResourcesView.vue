<script setup lang="ts">
import { onMounted } from "vue";
import { ExternalLink } from "lucide-vue-next";
import { useResourcesStore } from "@/stores/resources";
import { RESOURCE_CATEGORY_LABELS, type ResourceCategory } from "@/types/database";
import { Badge } from "@/components/ui/badge";
import { Skeleton } from "@/components/ui/skeleton";

const store = useResourcesStore();

const categories: ResourceCategory[] = [
  "plantillas",
  "formalizacion",
  "estado",
  "marketing",
  "comunidad",
];

onMounted(() => {
  if (!store.resources.length) store.fetchResources();
});
</script>

<template>
  <div class="container py-14">
    <header class="max-w-2xl">
      <Badge variant="secondary" class="mb-4">Herramientas</Badge>
      <h1 class="font-display text-4xl font-bold tracking-tight text-primary">
        Biblioteca de recursos
      </h1>
      <p class="mt-3 text-muted-foreground">
        Plantillas, guías de formalización, herramientas del Estado y recursos de marketing digital.
      </p>
    </header>

    <div v-if="store.loading" class="mt-10 space-y-6">
      <Skeleton v-for="i in 3" :key="i" class="h-32 rounded-xl" />
    </div>

    <div v-else class="mt-10 space-y-12">
      <section v-for="cat in categories" :key="cat">
        <h2 class="font-display text-xl font-semibold text-primary">
          {{ RESOURCE_CATEGORY_LABELS[cat] }}
        </h2>
        <div class="mt-4 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          <a
            v-for="res in store.byCategory(cat)"
            :key="res.id"
            :href="res.url === '#' ? undefined : res.url"
            :target="res.is_external ? '_blank' : undefined"
            :rel="res.is_external ? 'noopener noreferrer' : undefined"
            class="group flex gap-4 rounded-xl border border-border bg-card p-5 transition-colors hover:border-primary/30 hover:shadow-sm"
            @click="res.url === '#' ? $event.preventDefault() : undefined"
          >
            <span class="text-2xl">{{ res.icon }}</span>
            <div class="min-w-0 flex-1">
              <div class="flex items-center gap-2">
                <h3 class="font-medium group-hover:text-primary">{{ res.title }}</h3>
                <ExternalLink v-if="res.is_external" class="h-3.5 w-3.5 shrink-0 text-muted-foreground" />
              </div>
              <p v-if="res.description" class="mt-1 text-sm text-muted-foreground line-clamp-2">
                {{ res.description }}
              </p>
            </div>
          </a>
          <p
            v-if="!store.byCategory(cat).length"
            class="text-sm text-muted-foreground col-span-full"
          >
            Próximamente más recursos en esta categoría.
          </p>
        </div>
      </section>
    </div>
  </div>
</template>

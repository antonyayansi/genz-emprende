<script setup lang="ts">
import { onMounted } from "vue";
import { Download, Users, UserCheck, TrendingUp, MapPin } from "lucide-vue-next";
import { useAdminStore } from "@/stores/admin";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";

const admin = useAdminStore();

onMounted(() => admin.fetchDashboard());

function exportCsv() {
  const rows = [
    ["Nombre", "Ruta", "Distrito", "Edad", "Ocupación", "Inscrito"],
    ...admin.participants
      .filter((p) => p.onboarding_completed)
      .map((p) => [
        p.full_name ?? "",
        p.route ?? "",
        p.district ?? "",
        String(p.age ?? ""),
        p.occupation ?? "",
        p.created_at,
      ]),
  ];
  const csv = rows.map((r) => r.map((c) => `"${c}"`).join(",")).join("\n");
  const blob = new Blob([csv], { type: "text/csv;charset=utf-8;" });
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = `ruta-formal-participantes-${new Date().toISOString().slice(0, 10)}.csv`;
  a.click();
  URL.revokeObjectURL(url);
}

const topDistricts = () => {
  if (!admin.stats?.byDistrict) return [];
  return Object.entries(admin.stats.byDistrict)
    .sort((a, b) => b[1] - a[1])
    .slice(0, 8);
};
</script>

<template>
  <div class="container py-14">
    <header class="flex flex-wrap items-end justify-between gap-4">
      <div>
        <Badge class="mb-3 bg-primary text-primary-foreground">Gestor público</Badge>
        <h1 class="font-display text-4xl font-bold tracking-tight text-primary">
          Panel de administración
        </h1>
        <p class="mt-2 text-muted-foreground">
          Participantes, reportes y herramientas de gestión del programa.
        </p>
      </div>
      <Button variant="outline" @click="exportCsv">
        <Download /> Exportar participantes
      </Button>
    </header>

    <div v-if="admin.loading" class="mt-10 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
      <Skeleton v-for="i in 4" :key="i" class="h-28 rounded-xl" />
    </div>

    <template v-else-if="admin.stats">
      <div class="mt-10 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <div class="rounded-xl border border-border bg-card p-5">
          <Users class="h-5 w-5 text-primary" />
          <p class="mt-3 font-display text-3xl font-bold">{{ admin.stats.totalParticipants }}</p>
          <p class="text-sm text-muted-foreground">Inscritos</p>
        </div>
        <div class="rounded-xl border border-border bg-card p-5">
          <UserCheck class="h-5 w-5 text-success" />
          <p class="mt-3 font-display text-3xl font-bold">{{ admin.stats.activeParticipants }}</p>
          <p class="text-sm text-muted-foreground">Activos en cursos</p>
        </div>
        <div class="rounded-xl border border-border bg-card p-5">
          <TrendingUp class="h-5 w-5 text-cta" />
          <p class="mt-3 font-display text-3xl font-bold">{{ admin.stats.retentionRate }}%</p>
          <p class="text-sm text-muted-foreground">Tasa de retención</p>
        </div>
        <div class="rounded-xl border border-border bg-card p-5">
          <UserCheck class="h-5 w-5 text-primary" />
          <p class="mt-3 font-display text-3xl font-bold">{{ admin.stats.formalizedCount }}</p>
          <p class="text-sm text-muted-foreground">Entregables aprobados</p>
        </div>
      </div>

      <div class="mt-10 grid gap-6 lg:grid-cols-2">
        <section class="rounded-xl border border-border bg-card p-6">
          <h2 class="font-display text-lg font-semibold">Por ruta</h2>
          <div class="mt-4 space-y-3">
            <div class="flex justify-between text-sm">
              <span>Autoempleo formal</span>
              <span class="font-semibold">{{ admin.stats.byRoute.autoempleo }}</span>
            </div>
            <div class="flex justify-between text-sm">
              <span>Empleo formal</span>
              <span class="font-semibold">{{ admin.stats.byRoute.empleo }}</span>
            </div>
          </div>
        </section>

        <section class="rounded-xl border border-border bg-card p-6">
          <h2 class="font-display flex items-center gap-2 text-lg font-semibold">
            <MapPin class="h-4 w-4" /> Por distrito
          </h2>
          <div class="mt-4 space-y-2">
            <div
              v-for="[district, count] in topDistricts()"
              :key="district"
              class="flex justify-between text-sm"
            >
              <span>{{ district }}</span>
              <span class="font-semibold">{{ count }}</span>
            </div>
            <p v-if="!topDistricts().length" class="text-sm text-muted-foreground">
              Sin datos de distrito aún.
            </p>
          </div>
        </section>
      </div>

      <section class="mt-10">
        <h2 class="font-display text-lg font-semibold">Participantes</h2>
        <div class="mt-4 overflow-x-auto rounded-xl border border-border">
          <table class="w-full min-w-[640px] text-left text-sm">
            <thead class="border-b border-border bg-secondary/50">
              <tr>
                <th class="px-4 py-3 font-medium">Nombre</th>
                <th class="px-4 py-3 font-medium">Ruta</th>
                <th class="px-4 py-3 font-medium">Distrito</th>
                <th class="px-4 py-3 font-medium">Edad</th>
                <th class="px-4 py-3 font-medium">Estado</th>
              </tr>
            </thead>
            <tbody>
              <tr
                v-for="p in admin.participants.filter((x) => x.onboarding_completed)"
                :key="p.id"
                class="border-b border-border last:border-0"
              >
                <td class="px-4 py-3">{{ p.full_name ?? "—" }}</td>
                <td class="px-4 py-3 capitalize">{{ p.route ?? "—" }}</td>
                <td class="px-4 py-3">{{ p.district ?? "—" }}</td>
                <td class="px-4 py-3">{{ p.age ?? "—" }}</td>
                <td class="px-4 py-3">
                  <Badge variant="secondary">Inscrito</Badge>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>
    </template>
  </div>
</template>

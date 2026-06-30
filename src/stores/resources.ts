import { defineStore } from "pinia";
import { ref } from "vue";
import { supabase } from "@/lib/supabase";
import type { Resource, ResourceCategory } from "@/types/database";

export const useResourcesStore = defineStore("resources", () => {
  const resources = ref<Resource[]>([]);
  const loading = ref(false);

  async function fetchResources() {
    loading.value = true;
    try {
      const { data, error } = await supabase
        .from("resources")
        .select("*")
        .order("position", { ascending: true });
      if (error) throw error;
      resources.value = (data ?? []).map((r) => ({
        ...r,
        checklist: undefined,
      })) as Resource[];
    } finally {
      loading.value = false;
    }
  }

  function byCategory(category: ResourceCategory) {
    return resources.value.filter((r) => r.category === category);
  }

  return { resources, loading, fetchResources, byCategory };
});

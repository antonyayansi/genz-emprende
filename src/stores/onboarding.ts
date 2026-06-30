import { defineStore } from "pinia";
import { ref } from "vue";
import { supabase } from "@/lib/supabase";
import { useAuthStore } from "@/stores/auth";
import type { Deliverable, DeliverableSubmission } from "@/types/database";

const ONBOARDING_KEY = "ruta-formal-onboarding";

export const useOnboardingStore = defineStore("onboarding", () => {
  const auth = useAuthStore();
  const chatbotAnswers = ref<Record<string, string>>(loadSaved());
  const step = ref<"chatbot" | "form" | "done">("chatbot");

  function loadSaved(): Record<string, string> {
    try {
      const raw = sessionStorage.getItem(ONBOARDING_KEY);
      return raw ? (JSON.parse(raw) as Record<string, string>) : {};
    } catch {
      return {};
    }
  }

  function saveAnswers(answers: Record<string, string>) {
    chatbotAnswers.value = answers;
    sessionStorage.setItem(ONBOARDING_KEY, JSON.stringify(answers));
  }

  function clearSaved() {
    sessionStorage.removeItem(ONBOARDING_KEY);
    chatbotAnswers.value = {};
  }

  async function enrollInProgram() {
    if (!auth.user) return;
    const { data: courses } = await supabase
      .from("courses")
      .select("id")
      .eq("category", "RUTA FORMAL")
      .order("position");

    if (!courses?.length) return;

    const rows = courses.map((c) => ({
      user_id: auth.user!.id,
      course_id: c.id,
    }));

    await supabase.from("enrollments").upsert(rows, {
      onConflict: "user_id,course_id",
      ignoreDuplicates: true,
    });
  }

  async function fetchMySubmissions(): Promise<DeliverableSubmission[]> {
    if (!auth.user) return [];
    const { data } = await supabase
      .from("deliverable_submissions")
      .select("*")
      .eq("user_id", auth.user.id);
    return (data ?? []) as DeliverableSubmission[];
  }

  async function fetchDeliverables(): Promise<Deliverable[]> {
    const { data: courses } = await supabase
      .from("courses")
      .select("id")
      .eq("category", "RUTA FORMAL");
    const ids = courses?.map((c) => c.id) ?? [];
    if (!ids.length) return [];
    const { data } = await supabase.from("deliverables").select("*").in("course_id", ids);
    return ((data ?? []) as Deliverable[]).map((d) => ({
      ...d,
      checklist: Array.isArray(d.checklist) ? d.checklist : [],
    }));
  }

  async function submitDeliverable(
    deliverableId: string,
    notes: string,
    fileUrl?: string,
  ) {
    if (!auth.user) throw new Error("Necesitas iniciar sesión.");
    const { error } = await supabase.from("deliverable_submissions").upsert(
      {
        user_id: auth.user.id,
        deliverable_id: deliverableId,
        notes,
        file_url: fileUrl ?? null,
        status: "en_revision",
        submitted_at: new Date().toISOString(),
      },
      { onConflict: "user_id,deliverable_id" },
    );
    if (error) throw error;
  }

  return {
    chatbotAnswers,
    step,
    saveAnswers,
    clearSaved,
    enrollInProgram,
    fetchMySubmissions,
    fetchDeliverables,
    submitDeliverable,
  };
});

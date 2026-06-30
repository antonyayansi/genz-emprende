import { defineStore } from "pinia";
import { ref } from "vue";
import { supabase } from "@/lib/supabase";
import type { DeliverableSubmission, Profile } from "@/types/database";

export interface AdminStats {
  totalParticipants: number;
  activeParticipants: number;
  formalizedCount: number;
  retentionRate: number;
  byRoute: { autoempleo: number; empleo: number };
  byDistrict: Record<string, number>;
}

export const useAdminStore = defineStore("admin", () => {
  const participants = ref<Profile[]>([]);
  const submissions = ref<DeliverableSubmission[]>([]);
  const stats = ref<AdminStats | null>(null);
  const loading = ref(false);

  async function fetchDashboard() {
    loading.value = true;
    try {
      const [profilesRes, enrollmentsRes, submissionsRes] = await Promise.all([
        supabase.from("profiles").select("*").eq("role", "student"),
        supabase.from("enrollments").select("user_id"),
        supabase.from("deliverable_submissions").select("*"),
      ]);

      participants.value = (profilesRes.data ?? []) as Profile[];
      submissions.value = (submissionsRes.data ?? []) as DeliverableSubmission[];

      const enrolledUsers = new Set((enrollmentsRes.data ?? []).map((e) => e.user_id));
      const onboarded = participants.value.filter((p) => p.onboarding_completed);
      const withRuc = submissions.value.filter((s) => s.status === "aprobado").length;

      const byRoute = { autoempleo: 0, empleo: 0 };
      const byDistrict: Record<string, number> = {};
      for (const p of onboarded) {
        if (p.route === "autoempleo") byRoute.autoempleo++;
        else if (p.route === "empleo") byRoute.empleo++;
        if (p.district) byDistrict[p.district] = (byDistrict[p.district] ?? 0) + 1;
      }

      stats.value = {
        totalParticipants: onboarded.length,
        activeParticipants: enrolledUsers.size,
        formalizedCount: withRuc,
        retentionRate: onboarded.length
          ? Math.round((enrolledUsers.size / onboarded.length) * 100)
          : 0,
        byRoute,
        byDistrict,
      };
    } finally {
      loading.value = false;
    }
  }

  async function updateSubmissionStatus(
    id: string,
    status: DeliverableSubmission["status"],
    feedback?: string,
  ) {
    const { error } = await supabase
      .from("deliverable_submissions")
      .update({
        status,
        feedback: feedback ?? null,
        reviewed_at: new Date().toISOString(),
      })
      .eq("id", id);
    if (error) throw error;
    await fetchDashboard();
  }

  return {
    participants,
    submissions,
    stats,
    loading,
    fetchDashboard,
    updateSubmissionStatus,
  };
});

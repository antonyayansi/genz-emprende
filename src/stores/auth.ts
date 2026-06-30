import { defineStore } from "pinia";
import { computed, ref } from "vue";
import type { Session, User } from "@supabase/supabase-js";
import { supabase } from "@/lib/supabase";
import type { OnboardingData, Profile } from "@/types/database";

export const useAuthStore = defineStore("auth", () => {
  const user = ref<User | null>(null);
  const session = ref<Session | null>(null);
  const profile = ref<Profile | null>(null);
  const initialized = ref(false);
  const loading = ref(false);

  const isAuthenticated = computed(() => !!user.value);
  const isAdmin = computed(() => profile.value?.role === "admin");
  const needsOnboarding = computed(
    () => isAuthenticated.value && !profile.value?.onboarding_completed,
  );

  const displayName = computed(() => {
    return (
      profile.value?.full_name ||
      (user.value?.user_metadata?.full_name as string | undefined) ||
      (user.value?.user_metadata?.name as string | undefined) ||
      user.value?.email?.split("@")[0] ||
      "Emprendedor/a"
    );
  });

  const avatarUrl = computed(() => {
    return (
      profile.value?.avatar_url ||
      (user.value?.user_metadata?.avatar_url as string | undefined) ||
      null
    );
  });

  async function fetchProfile() {
    if (!user.value) {
      profile.value = null;
      return;
    }
    const { data } = await supabase
      .from("profiles")
      .select("*")
      .eq("id", user.value.id)
      .maybeSingle();
    profile.value = data ?? null;
  }

  function setSession(newSession: Session | null) {
    session.value = newSession;
    user.value = newSession?.user ?? null;
  }

  /** Se llama una sola vez al arrancar la app. */
  async function initialize() {
    if (initialized.value) return;
    const { data } = await supabase.auth.getSession();
    setSession(data.session);
    if (user.value) await fetchProfile();

    supabase.auth.onAuthStateChange((_event, newSession) => {
      setSession(newSession);
      if (user.value) {
        void fetchProfile();
      } else {
        profile.value = null;
      }
    });

    initialized.value = true;
  }

  async function signInWithGoogle(redirectPath = "/dashboard") {
    loading.value = true;
    try {
      const redirectTo = `${window.location.origin}/auth/callback?next=${encodeURIComponent(redirectPath)}`;
      const { error } = await supabase.auth.signInWithOAuth({
        provider: "google",
        options: {
          redirectTo,
          queryParams: { access_type: "offline", prompt: "consent" },
        },
      });
      if (error) throw error;
    } finally {
      loading.value = false;
    }
  }

  async function updateProfile(data: Partial<Profile>) {
    if (!user.value) throw new Error("No hay sesión activa.");
    const { error } = await supabase
      .from("profiles")
      .update(data)
      .eq("id", user.value.id);
    if (error) throw error;
    await fetchProfile();
  }

  async function completeOnboarding(data: OnboardingData) {
    if (!user.value) throw new Error("Necesitas iniciar sesión.");
    const { error } = await supabase.from("profiles").update({
      full_name: data.full_name,
      dni: data.dni,
      phone: data.phone,
      age: data.age,
      district: data.district,
      occupation: data.occupation,
      income_range: data.income_range,
      education_level: data.education_level,
      route: data.route,
      chatbot_answers: data.chatbot_answers ?? {},
      onboarding_completed: true,
    }).eq("id", user.value.id);
    if (error) throw error;
    await fetchProfile();
  }

  async function signOut() {
    await supabase.auth.signOut();
    setSession(null);
    profile.value = null;
  }

  return {
    user,
    session,
    profile,
    initialized,
    loading,
    isAuthenticated,
    isAdmin,
    needsOnboarding,
    displayName,
    avatarUrl,
    initialize,
    fetchProfile,
    updateProfile,
    completeOnboarding,
    signInWithGoogle,
    signOut,
  };
});

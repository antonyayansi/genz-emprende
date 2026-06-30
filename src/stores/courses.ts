import { defineStore } from "pinia";
import { computed, ref } from "vue";
import { supabase } from "@/lib/supabase";
import { useAuthStore } from "@/stores/auth";
import type {
  Course,
  CourseDetail,
  CourseWithMeta,
  Lesson,
  Module,
} from "@/types/database";

export const useCoursesStore = defineStore("courses", () => {
  const auth = useAuthStore();

  const courses = ref<CourseWithMeta[]>([]);
  const enrolledCourseIds = ref<Set<string>>(new Set());
  const completedLessonIds = ref<Set<string>>(new Set());
  const loadingCatalog = ref(false);

  const enrolledCourses = computed(() =>
    courses.value.filter((c) => enrolledCourseIds.value.has(c.id)),
  );

  const programModules = computed(() =>
    courses.value
      .filter((c) => c.category === "RUTA FORMAL")
      .sort((a, b) => (a.month_number ?? a.position) - (b.month_number ?? b.position)),
  );

  async function fetchCatalog() {
    loadingCatalog.value = true;
    try {
      const { data, error } = await supabase
        .from("courses")
        .select("*, modules(lessons(id))")
        .eq("is_published", true)
        .order("position", { ascending: true });
      if (error) throw error;

      courses.value = (data ?? []).map((row) => {
        const modules = (row as unknown as { modules?: { lessons: { id: string }[] }[] })
          .modules;
        const lessonIds = modules?.flatMap((m) => m.lessons?.map((l) => l.id) ?? []) ?? [];
        const lessonCount = lessonIds.length;
        const { modules: _omit, ...course } = row as Course & { modules?: unknown };
        return { ...(course as Course), lessonCount, lessonIds } satisfies CourseWithMeta;
      });
    } finally {
      loadingCatalog.value = false;
    }
  }

  async function fetchUserData() {
    if (!auth.user) {
      enrolledCourseIds.value = new Set();
      completedLessonIds.value = new Set();
      return;
    }
    const [{ data: enrollments }, { data: progress }] = await Promise.all([
      supabase.from("enrollments").select("course_id").eq("user_id", auth.user.id),
      supabase
        .from("lesson_progress")
        .select("lesson_id")
        .eq("user_id", auth.user.id)
        .eq("completed", true),
    ]);
    enrolledCourseIds.value = new Set((enrollments ?? []).map((e) => e.course_id));
    completedLessonIds.value = new Set((progress ?? []).map((p) => p.lesson_id));
  }

  async function fetchCourseBySlug(slug: string): Promise<CourseDetail | null> {
    const { data, error } = await supabase
      .from("courses")
      .select("*, modules(*, lessons(*))")
      .eq("slug", slug)
      .maybeSingle();
    if (error || !data) return null;

    const raw = data as unknown as Course & {
      modules: (Module & { lessons: Lesson[] })[];
    };
    const modules = [...(raw.modules ?? [])]
      .sort((a, b) => a.position - b.position)
      .map((m) => ({
        ...m,
        lessons: [...(m.lessons ?? [])].sort((a, b) => a.position - b.position),
      }));
    return { ...raw, modules };
  }

  function isEnrolled(courseId: string) {
    return enrolledCourseIds.value.has(courseId);
  }

  function isLessonCompleted(lessonId: string) {
    return completedLessonIds.value.has(lessonId);
  }

  function courseProgress(detail: CourseDetail) {
    const all = detail.modules.flatMap((m) => m.lessons);
    if (!all.length) return { done: 0, total: 0, pct: 0 };
    const done = all.filter((l) => completedLessonIds.value.has(l.id)).length;
    return { done, total: all.length, pct: Math.round((done / all.length) * 100) };
  }

  async function enroll(courseId: string) {
    if (!auth.user) throw new Error("Necesitas iniciar sesión.");
    const { error } = await supabase
      .from("enrollments")
      .insert({ user_id: auth.user.id, course_id: courseId });
    if (error && error.code !== "23505") throw error;
    enrolledCourseIds.value = new Set(enrolledCourseIds.value).add(courseId);
  }

  function isModuleUnlocked(courseId: string): boolean {
    const modules = programModules.value;
    const idx = modules.findIndex((m) => m.id === courseId);
    if (idx <= 0) return true;
    const prev = modules[idx - 1];
    const prevIds = prev.lessonIds ?? [];
    if (!prevIds.length) return true;
    const done = prevIds.filter((id) => completedLessonIds.value.has(id)).length;
    return done >= Math.ceil(prevIds.length * 0.5);
  }

  async function fetchLessonIdsForCourse(courseId: string): Promise<string[]> {
    const { data } = await supabase
      .from("modules")
      .select("lessons(id)")
      .eq("course_id", courseId);
    return (
      (data as { lessons: { id: string }[] }[] | null)?.flatMap((m) =>
        m.lessons?.map((l) => l.id) ?? [],
      ) ?? []
    );
  }

  async function setLessonCompleted(lessonId: string, completed: boolean) {
    if (!auth.user) throw new Error("Necesitas iniciar sesión.");
    if (completed) {
      const { error } = await supabase
        .from("lesson_progress")
        .upsert(
          { user_id: auth.user.id, lesson_id: lessonId, completed: true, completed_at: new Date().toISOString() },
          { onConflict: "user_id,lesson_id" },
        );
      if (error) throw error;
      const next = new Set(completedLessonIds.value);
      next.add(lessonId);
      completedLessonIds.value = next;
    } else {
      const { error } = await supabase
        .from("lesson_progress")
        .delete()
        .eq("user_id", auth.user.id)
        .eq("lesson_id", lessonId);
      if (error) throw error;
      const next = new Set(completedLessonIds.value);
      next.delete(lessonId);
      completedLessonIds.value = next;
    }
  }

  return {
    courses,
    enrolledCourseIds,
    completedLessonIds,
    loadingCatalog,
    enrolledCourses,
    programModules,
    fetchCatalog,
    fetchUserData,
    fetchCourseBySlug,
    isEnrolled,
    isLessonCompleted,
    courseProgress,
    isModuleUnlocked,
    fetchLessonIdsForCourse,
    enroll,
    setLessonCompleted,
  };
});

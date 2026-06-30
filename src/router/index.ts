import { createRouter, createWebHistory } from "vue-router";
import { useAuthStore } from "@/stores/auth";

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  scrollBehavior(_to, _from, saved) {
    return saved ?? { top: 0, behavior: "smooth" };
  },
  routes: [
    {
      path: "/",
      name: "home",
      component: () => import("@/views/HomeView.vue"),
    },
    {
      path: "/inscripcion",
      name: "inscripcion",
      component: () => import("@/views/InscripcionView.vue"),
    },
    {
      path: "/inscripcion/confirmar",
      name: "inscripcion-confirmar",
      component: () => import("@/views/InscripcionConfirmarView.vue"),
      meta: { requiresAuth: true },
    },
    {
      path: "/cursos",
      name: "courses",
      component: () => import("@/views/CoursesView.vue"),
    },
    {
      path: "/cursos/:slug",
      name: "course-detail",
      component: () => import("@/views/CourseDetailView.vue"),
    },
    {
      path: "/cursos/:slug/leccion/:lessonId",
      name: "lesson",
      component: () => import("@/views/LessonView.vue"),
      meta: { requiresAuth: true },
    },
    {
      path: "/dashboard",
      name: "dashboard",
      component: () => import("@/views/DashboardView.vue"),
      meta: { requiresAuth: true, requiresOnboarding: true },
    },
    {
      path: "/recursos",
      name: "resources",
      component: () => import("@/views/ResourcesView.vue"),
    },
    {
      path: "/admin",
      name: "admin",
      component: () => import("@/views/AdminView.vue"),
      meta: { requiresAuth: true, requiresAdmin: true },
    },
    {
      path: "/login",
      name: "login",
      component: () => import("@/views/LoginView.vue"),
      meta: { guestOnly: true },
    },
    {
      path: "/auth/callback",
      name: "auth-callback",
      component: () => import("@/views/AuthCallbackView.vue"),
    },
    {
      path: "/:pathMatch(.*)*",
      name: "not-found",
      component: () => import("@/views/NotFoundView.vue"),
    },
  ],
});

router.beforeEach(async (to) => {
  const auth = useAuthStore();
  if (!auth.initialized) await auth.initialize();

  if (to.meta.requiresAuth && !auth.isAuthenticated) {
    return { name: "login", query: { next: to.fullPath } };
  }

  if (to.meta.requiresAdmin && !auth.isAdmin) {
    return { name: "dashboard" };
  }

  if (
    to.meta.requiresOnboarding &&
    auth.isAuthenticated &&
    auth.needsOnboarding &&
    to.name !== "inscripcion" &&
    to.name !== "inscripcion-confirmar"
  ) {
    const pending = sessionStorage.getItem("ruta-formal-pending");
    if (pending) return { name: "inscripcion-confirmar" };
    return { name: "inscripcion" };
  }

  if (to.meta.guestOnly && auth.isAuthenticated) {
    const pending = sessionStorage.getItem("ruta-formal-pending");
    if (pending) return { name: "inscripcion-confirmar" };
    if (auth.needsOnboarding) return { name: "inscripcion" };
    return { name: "dashboard" };
  }

  return true;
});

export default router;

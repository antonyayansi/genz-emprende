<script setup lang="ts">
import { ref } from "vue";
import { RouterLink, useRoute, useRouter } from "vue-router";
import { LogOut, LayoutDashboard, Menu, X } from "lucide-vue-next";
import { toast } from "vue-sonner";
import { useAuthStore } from "@/stores/auth";
import { initials } from "@/lib/utils";
import Logo from "@/components/brand/Logo.vue";
import GoogleIcon from "@/components/brand/GoogleIcon.vue";
import { Button } from "@/components/ui/button";
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";

const auth = useAuthStore();
const route = useRoute();
const router = useRouter();
const mobileOpen = ref(false);

const links = [
  { name: "Inicio", to: "/" },
  { name: "Módulos", to: "/cursos" },
  { name: "Recursos", to: "/recursos" },
];

async function handleLogin() {
  try {
    await auth.signInWithGoogle(route.fullPath.startsWith("/login") ? "/dashboard" : route.fullPath);
  } catch (e) {
    toast.error("No se pudo iniciar sesión", { description: (e as Error).message });
  }
}

async function handleLogout() {
  await auth.signOut();
  toast.success("Sesión cerrada");
  router.push("/");
}
</script>

<template>
  <header class="sticky top-0 z-40 border-b border-border/80 bg-background/80 backdrop-blur-md">
    <div class="container flex h-16 items-center justify-between gap-4">
      <RouterLink to="/" class="transition-opacity hover:opacity-80">
        <Logo />
      </RouterLink>

      <nav class="hidden items-center gap-1 md:flex">
        <RouterLink
          v-for="link in links"
          :key="link.to"
          :to="link.to"
          class="rounded-md px-3 py-2 text-sm font-medium text-muted-foreground transition-colors hover:text-foreground"
          active-class="!text-foreground"
        >
          {{ link.name }}
        </RouterLink>
      </nav>

      <div class="hidden items-center gap-2 md:flex">
        <template v-if="auth.isAuthenticated">
          <Button variant="ghost" size="sm" as-child>
            <RouterLink to="/dashboard">
              <LayoutDashboard />
              Mi panel
            </RouterLink>
          </Button>
          <DropdownMenu>
            <DropdownMenuTrigger
              class="rounded-full outline-none ring-ring transition focus-visible:ring-2"
            >
              <Avatar>
                <AvatarImage v-if="auth.avatarUrl" :src="auth.avatarUrl" :alt="auth.displayName" />
                <AvatarFallback>{{ initials(auth.displayName) }}</AvatarFallback>
              </Avatar>
            </DropdownMenuTrigger>
            <DropdownMenuContent>
              <DropdownMenuLabel class="flex flex-col">
                <span class="truncate">{{ auth.displayName }}</span>
                <span class="truncate text-xs font-normal text-muted-foreground">
                  {{ auth.user?.email }}
                </span>
              </DropdownMenuLabel>
              <DropdownMenuSeparator />
              <DropdownMenuItem v-if="auth.isAdmin" @select="router.push('/admin')">
                Panel admin
              </DropdownMenuItem>
              <DropdownMenuItem @select="router.push('/dashboard')">
                <LayoutDashboard /> Mi panel
              </DropdownMenuItem>
              <DropdownMenuItem @select="handleLogout">
                <LogOut /> Cerrar sesión
              </DropdownMenuItem>
            </DropdownMenuContent>
          </DropdownMenu>
        </template>
        <Button v-else size="sm" :disabled="auth.loading" @click="handleLogin">
          <GoogleIcon class="h-4 w-4" />
          Entrar con Google
        </Button>
      </div>

      <button
        class="inline-flex h-10 w-10 items-center justify-center rounded-md md:hidden"
        :aria-label="mobileOpen ? 'Cerrar menú' : 'Abrir menú'"
        @click="mobileOpen = !mobileOpen"
      >
        <X v-if="mobileOpen" class="h-5 w-5" />
        <Menu v-else class="h-5 w-5" />
      </button>
    </div>

    <Transition
      enter-active-class="transition duration-200 ease-out"
      enter-from-class="opacity-0 -translate-y-2"
      leave-active-class="transition duration-150 ease-in"
      leave-to-class="opacity-0 -translate-y-2"
    >
      <div v-if="mobileOpen" class="border-t border-border bg-background md:hidden">
        <nav class="container flex flex-col gap-1 py-4">
          <RouterLink
            v-for="link in links"
            :key="link.to"
            :to="link.to"
            class="rounded-md px-3 py-2.5 text-sm font-medium text-muted-foreground"
            active-class="bg-secondary !text-foreground"
            @click="mobileOpen = false"
          >
            {{ link.name }}
          </RouterLink>

          <template v-if="auth.isAuthenticated">
            <RouterLink
              to="/dashboard"
              class="rounded-md px-3 py-2.5 text-sm font-medium text-muted-foreground"
              @click="mobileOpen = false"
            >
              Mi panel
            </RouterLink>
            <Button variant="outline" class="mt-2" @click="handleLogout">
              <LogOut /> Cerrar sesión
            </Button>
          </template>
          <Button v-else class="mt-2" :disabled="auth.loading" @click="handleLogin">
            <GoogleIcon class="h-4 w-4" />
            Entrar con Google
          </Button>
        </nav>
      </div>
    </Transition>
  </header>
</template>

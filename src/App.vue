<script setup lang="ts">
import { computed } from "vue";
import { RouterView, useRoute } from "vue-router";
import { Toaster } from "vue-sonner";
import "vue-sonner/style.css";
import AppNavbar from "@/components/layout/AppNavbar.vue";
import AppFooter from "@/components/layout/AppFooter.vue";

const route = useRoute();
const bareLayout = computed(() => route.name === "auth-callback");
const showFooter = computed(() => !bareLayout.value && route.name !== "lesson");
</script>

<template>
  <div class="flex min-h-screen flex-col">
    <AppNavbar v-if="!bareLayout" />
    <main class="flex-1">
      <RouterView v-slot="{ Component }">
        <Transition
          mode="out-in"
          enter-active-class="transition-opacity duration-200 ease-out"
          enter-from-class="opacity-0"
          leave-active-class="transition-opacity duration-150 ease-in"
          leave-to-class="opacity-0"
        >
          <component :is="Component" />
        </Transition>
      </RouterView>
    </main>
    <AppFooter v-if="showFooter" />
  </div>

  <Toaster
    position="bottom-right"
    rich-colors
    :toast-options="{
      style: {
        fontFamily: 'Inter, sans-serif',
        borderRadius: '0.7rem',
      },
    }"
  />
</template>

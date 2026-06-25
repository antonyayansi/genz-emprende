<script setup lang="ts">
import { DropdownMenuItem } from "reka-ui";
import { cn } from "@/lib/utils";

const props = defineProps<{ class?: string }>();
</script>

<template>
  <DropdownMenuItem
    :class="cn(
      'relative flex cursor-pointer select-none items-center gap-2 rounded-md px-2.5 py-2 text-sm outline-none transition-colors',
      'focus:bg-secondary focus:text-foreground data-[disabled]:pointer-events-none data-[disabled]:opacity-50 [&_svg]:size-4 [&_svg]:text-muted-foreground',
      props.class,
    )"
  >
    <slot />
  </DropdownMenuItem>
</template>

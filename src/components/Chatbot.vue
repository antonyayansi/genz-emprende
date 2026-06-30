<script setup lang="ts">
import { computed, nextTick, onMounted, ref } from "vue";
import { Bot, Send, Sparkles } from "lucide-vue-next";
import { generateWelcomeMessage, isAiEnabled } from "@/lib/ai";
import { Button } from "@/components/ui/button";

const emit = defineEmits<{
  complete: [answers: Record<string, string>];
}>();

interface Question {
  key: string;
  text: string;
  options: { value: string; label: string }[];
}

const questions: Question[] = [
  {
    key: "actividad",
    text: "¿A qué te dedicas hoy?",
    options: [
      { value: "ventas", label: "Vendo productos o servicios" },
      { value: "servicios", label: "Ofrezco un oficio o servicio" },
      { value: "delivery", label: "Delivery / apps" },
      { value: "buscando", label: "Estoy buscando qué hacer" },
    ],
  },
  {
    key: "formalizado",
    text: "¿Ya tienes RUC o estás en negro?",
    options: [
      { value: "no", label: "No tengo RUC" },
      { value: "tramite", label: "Estoy en trámite" },
      { value: "si", label: "Ya tengo RUC" },
    ],
  },
  {
    key: "ruta",
    text: "¿Qué ruta te interesa más?",
    options: [
      { value: "autoempleo", label: "Autoempleo formal (mi negocio)" },
      { value: "empleo", label: "Empleo formal (trabajar en una empresa)" },
    ],
  },
  {
    key: "meta",
    text: "¿Cuál es tu meta en 6 meses?",
    options: [
      { value: "ventas", label: "Tener más ventas" },
      { value: "ruc", label: "Estar formalizado con RUC" },
      { value: "estable", label: "Tener un negocio estable" },
      { value: "empleo", label: "Conseguir empleo formal" },
    ],
  },
];

interface Message {
  role: "bot" | "user";
  text: string;
}

const messages = ref<Message[]>([]);
const currentQ = ref(0);
const answers = ref<Record<string, string>>({});
const typing = ref(false);
const done = ref(false);
const chatRef = ref<HTMLElement | null>(null);

const aiEnabled = isAiEnabled();

onMounted(() => {
  messages.value.push({
    role: "bot",
    text: "¡Hola! Soy tu guía en RUTA FORMAL 👋 Te haré 4 preguntas rápidas para conocerte mejor. ¿Listo?",
  });
  setTimeout(() => askCurrent(), 600);
});

function askCurrent() {
  if (currentQ.value >= questions.length) return;
  typing.value = true;
  setTimeout(() => {
    messages.value.push({ role: "bot", text: questions[currentQ.value].text });
    typing.value = false;
    scrollDown();
  }, 400);
}

function selectOption(value: string, label: string) {
  const q = questions[currentQ.value];
  answers.value[q.key] = value;
  messages.value.push({ role: "user", text: label });
  currentQ.value++;
  scrollDown();

  if (currentQ.value < questions.length) {
    askCurrent();
  } else {
    finishChat();
  }
}

async function finishChat() {
  typing.value = true;
  const welcome = await generateWelcomeMessage(answers.value);
  messages.value.push({ role: "bot", text: welcome });
  typing.value = false;
  done.value = true;
  scrollDown();
  emit("complete", { ...answers.value });
}

function scrollDown() {
  nextTick(() => {
    chatRef.value?.scrollTo({ top: chatRef.value.scrollHeight, behavior: "smooth" });
  });
}

const showOptions = computed(() => !done.value && !typing.value && currentQ.value < questions.length);
</script>

<template>
  <div class="flex h-full flex-col rounded-2xl border border-border bg-card shadow-sm">
    <div class="flex items-center gap-3 border-b border-border px-5 py-4">
      <div class="flex h-10 w-10 items-center justify-center rounded-full bg-primary/10">
        <Bot class="h-5 w-5 text-primary" />
      </div>
      <div>
        <p class="font-display text-sm font-semibold">Asistente RUTA FORMAL</p>
        <p class="text-xs text-muted-foreground">
          {{ aiEnabled ? "Con IA DeepSeek" : "Modo guiado" }} · 4 preguntas
        </p>
      </div>
      <Sparkles v-if="aiEnabled" class="ml-auto h-4 w-4 text-cta" />
    </div>

    <div ref="chatRef" class="flex-1 space-y-4 overflow-y-auto p-5" style="min-height: 320px; max-height: 420px">
      <div
        v-for="(msg, i) in messages"
        :key="i"
        class="flex"
        :class="msg.role === 'user' ? 'justify-end' : 'justify-start'"
      >
        <div
          class="max-w-[85%] rounded-2xl px-4 py-2.5 text-sm leading-relaxed"
          :class="
            msg.role === 'user'
              ? 'bg-primary text-primary-foreground'
              : 'bg-secondary text-secondary-foreground'
          "
        >
          {{ msg.text }}
        </div>
      </div>
      <div v-if="typing" class="flex justify-start">
        <div class="rounded-2xl bg-secondary px-4 py-3 text-sm text-muted-foreground">
          Escribiendo...
        </div>
      </div>
    </div>

    <div v-if="showOptions" class="border-t border-border p-4">
      <div class="grid gap-2">
        <Button
          v-for="opt in questions[currentQ].options"
          :key="opt.value"
          variant="outline"
          class="h-auto justify-start whitespace-normal py-3 text-left text-sm"
          @click="selectOption(opt.value, opt.label)"
        >
          {{ opt.label }}
        </Button>
      </div>
    </div>

    <div v-else-if="done" class="border-t border-border p-4 text-center text-sm text-muted-foreground">
      <Send class="mx-auto mb-2 h-4 w-4 text-success" />
      Listo. Completa el formulario de abajo para inscribirte.
    </div>
  </div>
</template>

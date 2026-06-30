/// <reference types="vite/client" />

/**
 * Cliente DeepSeek para el chatbot de captación.
 * Si no hay API key, devuelve null y el chatbot usa flujo predefinido.
 */

const API_KEY = import.meta.env.VITE_DEEPSEEK_API_KEY;
const API_URL = import.meta.env.VITE_DEEPSEEK_API_URL ?? "https://api.deepseek.com/v1/chat/completions";
const MODEL = import.meta.env.VITE_DEEPSEEK_MODEL ?? "deepseek-chat";

export function isAiEnabled(): boolean {
  return Boolean(API_KEY?.trim());
}

export async function askDeepSeek(
  systemPrompt: string,
  userMessage: string,
): Promise<string | null> {
  if (!isAiEnabled()) return null;

  try {
    const res = await fetch(API_URL, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${API_KEY}`,
      },
      body: JSON.stringify({
        model: MODEL,
        messages: [
          { role: "system", content: systemPrompt },
          { role: "user", content: userMessage },
        ],
        max_tokens: 300,
        temperature: 0.7,
      }),
    });

    if (!res.ok) return null;
    const data = (await res.json()) as {
      choices?: { message?: { content?: string } }[];
    };
    return data.choices?.[0]?.message?.content?.trim() ?? null;
  } catch {
    return null;
  }
}

export async function generateWelcomeMessage(answers: Record<string, string>): Promise<string> {
  const fallback = buildFallbackWelcome(answers);
  const ai = await askDeepSeek(
    `Eres un asistente amigable del programa "RUTA FORMAL" para jóvenes de 25-29 años en Lima que quieren formalizar su trabajo. Responde en español peruano, máximo 2 oraciones, sin tecnicismos.`,
    `El participante respondió: ${JSON.stringify(answers)}. Dale un mensaje de bienvenida personalizado antes del formulario.`,
  );
  return ai ?? fallback;
}

function buildFallbackWelcome(answers: Record<string, string>): string {
  const route = answers.ruta === "empleo" ? "empleo formal" : "autoempleo formal";
  return `¡Genial! Veo que te interesa la ruta de ${route}. Completa tus datos y empezamos tu camino de 6 meses.`;
}

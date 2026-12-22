const { defineSecret } = require("firebase-functions/params");
const { HttpsError, onCall } = require("firebase-functions/https");

// Save it with "firebase functions:secrets:set OPENAI_API_KEY".
const openAiKey = defineSecret("OPENAI_API_KEY");

// OpenAI has a list of the models that work now:
// https://platform.openai.com/docs/models
const model = "gpt-6-luna";

const instructions =
  "You are a helpful assistant in a mobile app. Keep your answers short.";

// Long conversations cost more, so only the last messages are sent, and only
// the first part of the ones that are very long.
const maxMessages = 20;
const maxLength = 4000;

/**
 * Sends a conversation to OpenAI and returns the answer.
 *
 * Only people who are signed in, and use your own app, can call it.
 */
exports.chat = onCall(
  { secrets: [openAiKey], enforceAppCheck: true, maxInstances: 10 },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in first.");
    }

    const response = await fetch("https://api.openai.com/v1/responses", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${openAiKey.value()}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        model,
        instructions,
        input: readMessages(request.data),
        max_output_tokens: 2000,
        store: false,
      }),
    });
    if (!response.ok) {
      console.error("OpenAI answered", response.status, await response.text());
      throw new HttpsError("internal", "The AI did not answer.");
    }

    const { output } = await response.json();
    return output
      .filter((item) => item.type === "message")
      .flatMap((item) => item.content)
      .filter((part) => part.type === "output_text")
      .map((part) => part.text)
      .join("");
  },
);

/** Checks what the app sent, because anybody can send anything. */
function readMessages(data) {
  const messages = data?.messages;
  const isValid =
    Array.isArray(messages) &&
    messages.length > 0 &&
    messages.every(
      (message) =>
        (message?.role === "user" || message?.role === "assistant") &&
        typeof message.content === "string",
    );
  if (!isValid) {
    throw new HttpsError("invalid-argument", "The messages are not valid.");
  }
  return messages
    .slice(-maxMessages)
    .map(({ role, content }) => ({ role, content: content.slice(0, maxLength) }));
}
